import 'dart:async';
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:gptbanqbusiness/l10n/app_localizations.dart';
import '../../translation/dyn_text.dart';
import '../../utils/input_fields/custom_color.dart';

class ProgressHUD extends StatefulWidget {
  final bool? inAsyncCall;
  final double opacity; // overlay darkness
  final Color color; // overlay base color
  final Offset? offset; // move the card if needed
  final bool dismissible; // tap overlay to dismiss
  final VoidCallback? onDismiss; // optional dismissal callback
  final Widget child;
  final Color? spinningKitColor;
  final List<String>? messages; // optional rotating messages
  final double blurSigmaX;
  final double blurSigmaY;

  const ProgressHUD({
    super.key,
    required this.inAsyncCall,
    this.opacity = 0.15,
    this.color = Colors.black,
    this.offset,
    this.dismissible = false,
    this.onDismiss,
    this.spinningKitColor,
    this.messages,
    this.blurSigmaX = 8,
    this.blurSigmaY = 8,
    required this.child,
  });

  @override
  State<ProgressHUD> createState() => _ProgressHUDState();
}

class _ProgressHUDState extends State<ProgressHUD> {
  late List<String> _messages;
  int _currentIndex = 0;
  Timer? _timer;

  // Track locale to refresh localized defaults when it changes.
  Locale? _lastLocale;

  @override
  void initState() {
    super.initState();
    // Initialize with a safe, non-localized fallback so build() can run.
    _messages = _fallbackMessages();
    if (widget.inAsyncCall == true) _startLoop();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // If caller provided custom messages, prefer them always.
    if (widget.messages != null && widget.messages!.isNotEmpty) {
      _setMessages(widget.messages!);
      return;
    }

    // Recompute localized defaults when locale changes (or first run).
    final locale = Localizations.maybeLocaleOf(context);
    if (locale != _lastLocale) {
      _lastLocale = locale;
      final t = AppLocalizations.of(context);
      final localized = <String>[
        t?.loadingPrimary ?? "Loading…",
        t?.loadingHoldOn ?? "Just wait for a while…",
        t?.loadingAlmostThere ?? "Almost there…",
        t?.loadingPreparing ?? "Preparing things…",
      ];
      _setMessages(localized);
    }
  }

  @override
  void didUpdateWidget(covariant ProgressHUD oldWidget) {
    super.didUpdateWidget(oldWidget);

    // If the provided messages list changes, update immediately.
    final oldMsgs = oldWidget.messages;
    final newMsgs = widget.messages;
    final msgsChanged = (oldMsgs != newMsgs);

    if (msgsChanged) {
      if (newMsgs != null && newMsgs.isNotEmpty) {
        _setMessages(newMsgs);
      } else {
        // Switch back to localized (handled in didChangeDependencies).
        // Force a refresh now to avoid a frame with empty messages.
        didChangeDependencies();
      }
    }

    // Start/stop ticker based on visibility changes.
    final wasVisible = oldWidget.inAsyncCall == true;
    final isVisible = widget.inAsyncCall == true;
    if (!wasVisible && isVisible) {
      _startLoop();
    } else if (wasVisible && !isVisible) {
      _stopLoop();
    }
  }

  @override
  void dispose() {
    _stopLoop();
    super.dispose();
  }

  // ---------- Helpers ----------

  List<String> _fallbackMessages() => const <String>[
    "Loading…",
    "Just wait for a while…",
    "Almost there…",
    "Preparing things…",
  ];

  void _setMessages(List<String> msgs) {
    // Ensure we never end up with an empty list.
    final next = msgs.isNotEmpty ? msgs : _fallbackMessages();

    // If the content really changed, reset index to keep UX sensible.
    if (_messages.length != next.length ||
        !_messages.asMap().entries.every((e) => e.value == next[e.key])) {
      setState(() {
        _messages = next;
        _currentIndex = 0;
      });
    }
  }

  void _startLoop() {
    _timer?.cancel();
    if (_messages.length <= 1) return; // nothing to rotate
    _timer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!mounted) return;
      setState(() => _currentIndex = (_currentIndex + 1) % _messages.length);
    });
  }

  void _stopLoop() {
    _timer?.cancel();
    _timer = null;
  }

  // ---------- Build ----------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spinnerColor = widget.spinningKitColor ?? CustomColor.primaryColor;

    final indicator = SpinKitDualRing(
      duration: const Duration(seconds: 1),
      color: spinnerColor,
      size: 36,
      lineWidth: 3,
    );

    final glassCard = _GlassCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            indicator,
            const SizedBox(height: 12),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: DynText(
                _messages[_currentIndex],
                key: ValueKey('${_messages[_currentIndex]}-$_currentIndex'),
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

    final indicatorLayout = (widget.offset == null)
        ? Center(child: glassCard)
        : Transform.translate(offset: widget.offset!, child: glassCard);

    final overlayVisible = widget.inAsyncCall ?? false;

    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 150),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: overlayVisible
              ? Semantics(
            label: 'Loading',
            liveRegion: true,
            focused: true,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Dark overlay
                ModalBarrier(
                  dismissible: widget.dismissible,
                  color: widget.color.withValues(alpha:widget.opacity),
                  onDismiss: widget.onDismiss,
                ),
                // Extra handler for dismiss taps on the blurred area
                if (widget.dismissible)
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: widget.onDismiss,
                    ),
                  ),
                // Blur background
                BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: widget.blurSigmaX,
                    sigmaY: widget.blurSigmaY,
                  ),
                  child: const SizedBox.expand(),
                ),
                // Centered card
                indicatorLayout,
                // Block interactions under overlay when not dismissible
                if (!widget.dismissible)
                  const IgnorePointer(child: SizedBox.expand()),
              ],
            ),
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
          color: theme.colorScheme.surface.withValues(alpha:0.65),
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha:0.12),
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha:0.05),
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
