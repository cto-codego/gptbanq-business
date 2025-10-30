import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Models/application.dart';

/// CustomServerToast – fixed to work globally (no Overlay crash)
/// Use for showing API/server messages, even when called from NetworkManager.
class CustomServerToast {
  // ✅ Public API
  static void showSuccess(BuildContext c, String title, String subTitle) =>
      _show(context: c, title: title, subtitle: subTitle, spec: _specSuccess);

  static void showInfo(BuildContext c, String title, String subTitle) =>
      _show(context: c, title: title, subtitle: subTitle, spec: _specInfo);

  static void showWarning(BuildContext c, String title, String subTitle) =>
      _show(context: c, title: title, subtitle: subTitle, spec: _specWarning);

  static void showError(BuildContext c, String title, String subTitle) =>
      _show(context: c, title: title, subtitle: subTitle, spec: _specDestructive);

  // ✅ FIXED: safe overlay handling
  static void _show({
    required BuildContext context,
    required String title,
    required String subtitle,
    required _ToastSpec spec,
    Duration duration = const Duration(seconds: 3),
  }) {
    OverlayState? overlay;

    try {
      // 1️⃣ Try the root overlay of the provided context
      overlay = Overlay.of(context, rootOverlay: true);
    } catch (_) {
      overlay = null;
    }

    // 2️⃣ Fallback to global Application overlay
    overlay ??= Application.navKey.currentState?.overlay;

    // 3️⃣ If still null, skip gracefully
    if (overlay == null) {
      debugPrint("⚠️ CustomServerToast: No Overlay available — skipping toast.");
      return;
    }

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


  // ✅ Visual specs
  static final _ToastSpec _specSuccess = _ToastSpec(
    bg: const Color(0xFFEFFDF6),
    border: const Color(0xFFABEFC6),
    iconBg: const Color(0xFFD1FADF),
    iconFg: const Color(0xFF12B76A),
    icon: Icons.check_circle,
  );

  static final _ToastSpec _specInfo = _ToastSpec(
    bg: const Color(0xFFEBF5FF),
    border: const Color(0xFFB2DDFF),
    iconBg: const Color(0xFFD1E9FF),
    iconFg: const Color(0xFF2E90FA),
    icon: Icons.info,
  );

  static final _ToastSpec _specWarning = _ToastSpec(
    bg: const Color(0xFFFFFAEB),
    border: const Color(0xFFFEC84B),
    iconBg: const Color(0xFFFEF0C7),
    iconFg: const Color(0xFFF79009),
    icon: Icons.warning_amber_rounded,
  );

  static final _ToastSpec _specDestructive = _ToastSpec(
    bg: const Color(0xFFFFEFEE),
    border: const Color(0xFFFDA29B),
    iconBg: const Color(0xFFFEE4E2),
    iconFg: const Color(0xFFF04438),
    icon: Icons.error_rounded,
  );
}

/// Toast visual properties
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
    duration: const Duration(milliseconds: 320),
    reverseDuration: const Duration(milliseconds: 220),
  );

  late final Animation<double> _fadeIn = CurvedAnimation(
    parent: _ac,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  late final Animation<Offset> _slideIn = Tween<Offset>(
    begin: const Offset(0, -0.22),
    end: Offset.zero,
  ).animate(
    CurvedAnimation(
      parent: _ac,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeIn,
    ),
  );

  late final Animation<double> _scaleIn = Tween<double>(
    begin: 0.96,
    end: 1.0,
  ).animate(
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
      child: IgnorePointer(
        ignoring: false,
        child: FadeTransition(
          opacity: _fadeIn,
          child: SlideTransition(
            position: _slideIn,
            child: ScaleTransition(
              scale: _scaleIn,
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: widget.child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToastCard extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final key = ValueKey<int>(DateTime.now().microsecondsSinceEpoch);

    return Dismissible(
      key: key,
      direction: DismissDirection.horizontal,
      resizeDuration: const Duration(milliseconds: 120),
      movementDuration: const Duration(milliseconds: 180),
      onDismissed: (_) => onClose(),
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: spec.bg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: spec.border, width: 1),
            boxShadow: const [
              BoxShadow(
                blurRadius: 8,
                offset: Offset(0, 2),
                color: Color(0x1A000000),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                height: 32,
                width: 32,
                decoration:
                BoxDecoration(color: spec.iconBg, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Icon(spec.icon, size: 20, color: spec.iconFg),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF101828),
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF475467),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(Icons.close, size: 18, color: Color(0xFF475467)),
                onPressed: onClose,
                tooltip: 'Close',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
