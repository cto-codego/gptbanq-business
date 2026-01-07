import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Config/locale_cubit.dart';
import '../../translation/dynamic_translator.dart';
import '../../translation/dyn_text.dart';

class CustomToast {
  static void showSuccess(BuildContext c, String title, String subTitle) =>
      _show(c, title, subTitle, _specSuccess);

  static void showInfo(BuildContext c, String title, String subTitle) =>
      _show(c, title, subTitle, _specInfo);

  static void showWarning(BuildContext c, String title, String subTitle) =>
      _show(c, title, subTitle, _specWarning);

  static void showError(BuildContext c, String title, String subTitle) =>
      _show(c, title, subTitle, _specDestructive);

  static void _show(
      BuildContext context,
      String title,
      String subtitle,
      _ToastSpec spec, {
        Duration duration = const Duration(seconds: 3),
      }) {
    final overlay = Overlay.of(context);

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _ToastOverlay(
        duration: duration,
        onExpired: () {
          try {
            entry.remove();
          } catch (_) {}
        },
        child: _ToastCard(
          title: title,
          subtitle: subtitle,
          spec: spec,
          onClose: () {
            try {
              entry.remove();
            } catch (_) {}
          },
        ),
      ),
    );

    overlay.insert(entry);
  }

  static final _ToastSpec _specSuccess = _ToastSpec(
    bg: Color(0xFFEFFDF6),
    border: Color(0xFFABEFC6),
    iconBg: Color(0xFFD1FADF),
    iconFg: Color(0xFF12B76A),
    icon: Icons.check_circle,
  );

  static final _ToastSpec _specInfo = _ToastSpec(
    bg: Color(0xFFEBF5FF),
    border: Color(0xFFB2DDFF),
    iconBg: Color(0xFFD1E9FF),
    iconFg: Color(0xFF2E90FA),
    icon: Icons.info,
  );

  static final _ToastSpec _specWarning = _ToastSpec(
    bg: Color(0xFFFFFAEB),
    border: Color(0xFFFEC84B),
    iconBg: Color(0xFFFEF0C7),
    iconFg: Color(0xFFF79009),
    icon: Icons.warning_amber_rounded,
  );

  static final _ToastSpec _specDestructive = _ToastSpec(
    bg: Color(0xFFFFEFEE),
    border: Color(0xFFFDA29B),
    iconBg: Color(0xFFFEE4E2),
    iconFg: Color(0xFFF04438),
    icon: Icons.error_rounded,
  );
}

class _ToastSpec {
  final Color bg, border, iconBg, iconFg;
  final IconData icon;

  const _ToastSpec({
    required this.bg,
    required this.border,
    required this.iconBg,
    required this.iconFg,
    required this.icon,
  });
}

class _ToastOverlay extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final VoidCallback onExpired;

  const _ToastOverlay({
    required this.child,
    required this.duration,
    required this.onExpired,
  });

  @override
  State<_ToastOverlay> createState() => _ToastOverlayState();
}

class _ToastOverlayState extends State<_ToastOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ac = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 320),
    reverseDuration: Duration(milliseconds: 220),
  );

  late final Animation<double> _fadeIn = CurvedAnimation(
    parent: _ac,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  late final Animation<Offset> _slideIn = Tween<Offset>(
    begin: Offset(0, -0.22),
    end: Offset.zero,
  ).animate(
    CurvedAnimation(
      parent: _ac,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeIn,
    ),
  );

  late final Animation<double> _scaleIn =
  Tween<double>(begin: 0.96, end: 1.0).animate(
    CurvedAnimation(
      parent: _ac,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeIn,
    ),
  );

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _ac.forward();
    _timer = Timer(widget.duration, _dismiss);
  }

  Future<void> _dismiss() async {
    if (!mounted) return;
    await _ac.reverse();
    widget.onExpired();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ac.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    return Positioned(
      top: topInset + 12,
      left: 0,
      right: 0,
      child: FadeTransition(
        opacity: _fadeIn,
        child: SlideTransition(
          position: _slideIn,
          child: ScaleTransition(
            scale: _scaleIn,
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 560),
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToastCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final _ToastSpec spec;
  final VoidCallback onClose;

  const _ToastCard({
    required this.title,
    required this.subtitle,
    required this.spec,
    required this.onClose,
  });

  @override
  State<_ToastCard> createState() => _ToastCardState();
}

class _ToastCardState extends State<_ToastCard> {
  String _titleTr = '';
  String _subtitleTr = '';
  String? _lastLocaleTag;
  bool _loading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final localeTag = context.watch<LocaleCubit>().state.toLanguageTag();
    if (_lastLocaleTag != localeTag) {
      _lastLocaleTag = localeTag;
      _translate(localeTag);
    }
  }

  Future<void> _translate(String localeTag) async {
    if (_loading) return;
    _loading = true;

    // ✅ context usage BEFORE async gap
    final translator = context.read<DynamicTranslator>();

    try {
      await translator.predownloadTargetModel(localeTag);

      final out = await Future.wait<String>([
        translator.translateTo(widget.title, localeTag,
            detectSource: false, sourceBcp47: 'en'),
        translator.translateTo(widget.subtitle, localeTag,
            detectSource: false, sourceBcp47: 'en'),
      ]);

      if (!mounted) return;
      setState(() {
        _titleTr = out[0];
        _subtitleTr = out[1];
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _titleTr = widget.title;
        _subtitleTr = widget.subtitle;
      });
    } finally {
      _loading = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _titleTr.isNotEmpty ? _titleTr : widget.title;
    final subtitle = _subtitleTr.isNotEmpty ? _subtitleTr : widget.subtitle;

    return Dismissible(
      key: ValueKey('${widget.title}-${widget.subtitle}'),
      direction: DismissDirection.horizontal,
      onDismissed: (_) => widget.onClose(),
      child: Material(
        color: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: widget.spec.bg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: widget.spec.border),
            boxShadow: [
              BoxShadow(
                blurRadius: 8,
                offset: Offset(0, 2),
                color: Color(0x1A000000),
              ),
            ],
          ),
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                height: 32,
                width: 32,
                decoration: BoxDecoration(
                    color: widget.spec.iconBg, shape: BoxShape.circle),
                child: Icon(widget.spec.icon,
                    size: 20, color: widget.spec.iconFg),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DynText(
                      title,
                      style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF101828)),
                    ),
                    if (subtitle.isNotEmpty)
                      DynText(
                        subtitle,
                        style: GoogleFonts.inter(
                            fontSize: 13,
                            color: Color(0xFF475467)),
                      ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.close, size: 18),
                onPressed: widget.onClose,
              )
            ],
          ),
        ),
      ),
    );
  }
}
