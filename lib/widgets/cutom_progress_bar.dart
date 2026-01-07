import 'dart:async';
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import '../Config/locale_cubit.dart';
import '../translation/dynamic_translator.dart';
import '../translation/dyn_text.dart';
import '../utils/input_fields/custom_color.dart';

class ProgressHUD extends StatefulWidget {
  final bool? inAsyncCall;
  final double opacity;
  final Color color;
  final Offset? offset;
  final bool dismissible;
  final Widget child;
  final Color? spinningKitColor;

  const ProgressHUD({
    super.key,
    required this.inAsyncCall,
    this.opacity = 0.15,
    this.color = Colors.black,
    this.offset,
    this.dismissible = false,
    this.spinningKitColor,
    required this.child,
  });

  @override
  State<ProgressHUD> createState() => _ProgressHUDState();
}

class _ProgressHUDState extends State<ProgressHUD> {
  final List<String> _messages = [
    "Loading…",
    "Just wait for a while…",
    "Almost there…",
    "Preparing things…",
  ];

  // --- dynamic translations for messages ---
  List<String> _messagesTr = const [];
  String? _lastLocaleTag;
  bool _loadingTr = false;

  int _currentIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startLoop();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final localeTag = context.watch<LocaleCubit>().state.toLanguageTag();
    if (_lastLocaleTag != localeTag) {
      _lastLocaleTag = localeTag;
      _loadMessages(localeTag);
    }
  }

  Future<void> _loadMessages(String localeTag) async {
    if (_loadingTr) return;
    _loadingTr = true;

    try {
      final translator = context.read<DynamicTranslator>();

      await translator.predownloadTargetModel(localeTag);

      final out = await Future.wait<String>(
        _messages
            .map((m) => translator.translateTo(
          m,
          localeTag,
          detectSource: false,
          sourceBcp47: 'en',
        ))
            .toList(),
      );

      if (!mounted) return;
      setState(() => _messagesTr = out);
    } catch (_) {
      if (!mounted) return;
      setState(() => _messagesTr = const []);
    } finally {
      _loadingTr = false;
    }
  }

  void _startLoop() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (mounted) {
        setState(() {
          _currentIndex = (_currentIndex + 1) % _messages.length;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spinnerColor = widget.spinningKitColor ?? CustomColor.primaryColor;

    final displayMessages =
    (_messagesTr.isNotEmpty && _messagesTr.length == _messages.length)
        ? _messagesTr
        : _messages;

    Widget indicator = SpinKitDualRing(
      duration: const Duration(seconds: 1),
      color: spinnerColor,
      size: 36,
      lineWidth: 3,
    );

    Widget indicatorLayout = Builder(
      builder: (_) {
        final card = _GlassCard(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                indicator,
                const SizedBox(height: 12),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  child: DynText(
                    displayMessages[_currentIndex],
                    key: ValueKey(displayMessages[_currentIndex]),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        );
        if (widget.offset == null) {
          return Center(child: card);
        }
        return Transform.translate(offset: widget.offset!, child: card);
      },
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: (widget.inAsyncCall ?? false)
              ? Stack(
            fit: StackFit.expand,
            children: [
              ModalBarrier(
                dismissible: widget.dismissible,
                color: widget.color.withValues(alpha: widget.opacity),
              ),
              BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: const SizedBox.expand(),
              ),
              indicatorLayout,
              IgnorePointer(
                ignoring: widget.dismissible,
                child: const SizedBox.expand(),
              ),
            ],
          )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _GlassCard extends StatelessWidget {
  const _GlassCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface.withValues(alpha: 0.65),
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.12),
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}
