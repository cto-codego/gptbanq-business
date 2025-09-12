import 'package:flutter/material.dart';

enum SnackType { success, error, warning }

class CustomSnackBar {
  static void show(
    BuildContext context,
    String title,
    String message,
    SnackType type, {
    Duration duration = const Duration(seconds: 3),
  }) {
    final spec = _spec(type);
    final bottom = MediaQuery.of(context).padding.bottom;

    final bar = SnackBar(
      duration: duration,
      behavior: SnackBarBehavior.floating,
      dismissDirection: DismissDirection.horizontal,
      elevation: 0,
      backgroundColor: Colors.transparent,
      // custom card handles background
      padding: EdgeInsets.zero,
      margin: EdgeInsets.fromLTRB(12, 0, 12, bottom + 12),
      content: _SnackCard(title: title, message: message, spec: spec),
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(bar);
  }

  static _SnackSpec _spec(SnackType t) {
    switch (t) {
      case SnackType.success:
        return const _SnackSpec(
          bg: Color(0xFFEFFDF6),
          border: Color(0xFFABEFC6),
          iconBg: Color(0xFFD1FADF),
          iconFg: Color(0xFF12B76A),
          icon: Icons.check_circle,
        );
      case SnackType.error:
        return const _SnackSpec(
          bg: Color(0xFFFFEFEE),
          border: Color(0xFFFDA29B),
          iconBg: Color(0xFFFEE4E2),
          iconFg: Color(0xFFF04438),
          icon: Icons.error_rounded,
        );
      case SnackType.warning:
        return const _SnackSpec(
          bg: Color(0xFFFFFAEB),
          border: Color(0xFFFEC84B),
          iconBg: Color(0xFFFEF0C7),
          iconFg: Color(0xFFF79009),
          icon: Icons.warning_amber_rounded,
        );
    }
  }
}

class _SnackSpec {
  final Color bg, border, iconBg, iconFg;
  final IconData icon;

  const _SnackSpec({
    required this.bg,
    required this.border,
    required this.iconBg,
    required this.iconFg,
    required this.icon,
  });
}

class _SnackCard extends StatelessWidget {
  final String title;
  final String message;
  final _SnackSpec spec;

  const _SnackCard(
      {required this.title, required this.message, required this.spec});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: spec.bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: spec.border, width: 1),
          boxShadow: const [
            BoxShadow(
                blurRadius: 8, offset: Offset(0, 2), color: Color(0x1A000000)),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 28,
              width: 28,
              decoration:
                  BoxDecoration(color: spec.iconBg, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: Icon(spec.icon, size: 18, color: spec.iconFg),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF101828),
                      )),
                  if (message.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(message,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF475467),
                        )),
                  ],
                ],
              ),
            ),
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: const Icon(Icons.close, size: 18, color: Color(0xFF475467)),
              onPressed: () =>
                  ScaffoldMessenger.of(context).hideCurrentSnackBar(),
              tooltip: 'Close',
            ),
          ],
        ),
      ),
    );
  }
}
