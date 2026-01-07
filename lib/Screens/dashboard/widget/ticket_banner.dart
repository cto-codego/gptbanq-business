import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../l10n/app_localizations.dart';
import '../../../translation/dyn_text.dart'; // ✅ Add this import

class TicketBanner extends StatelessWidget {
  const TicketBanner({super.key, this.label, this.onTap});

  final String? label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!; // ✅ Localization reference

    return GestureDetector(
      onTap: onTap ??
          () => Navigator.pushNamedAndRemoveUntil(
              context, 'supportTicketDashboardScreen', (route) => true),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red.shade300, width: 1),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red),
            const SizedBox(width: 8),
            Expanded(
              child: DynText(
                label ?? t.openSupportTicketMessage, // ✅ Localized label
                style: GoogleFonts.inter(
                  color: Colors.red.shade800,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.red.shade400),
          ],
        ),
      ),
    );
  }
}
