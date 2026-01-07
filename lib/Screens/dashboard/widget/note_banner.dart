import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../l10n/app_localizations.dart';
import '../../../translation/dyn_text.dart'; // ✅ Add this import

class NoteBanner extends StatelessWidget {
  const NoteBanner({super.key, this.label, this.onTap});

  final String? label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!; // ✅ Add localization reference

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.orange.shade300, width: 1),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, color: Colors.orange.shade700, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: DynText(
                label ?? t.noteBannerDefaultMessage, // ✅ Use localized string
                style: GoogleFonts.inter(
                  color: Colors.orange.shade800,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  height: 1.5, // 👈 Better line spacing for readability
                ),
                overflow: TextOverflow.visible, // 👈 prevents clipping
              ),
            ),
          ],
        ),
      ),
    );
  }
}
