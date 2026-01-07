import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gptbanqbusiness/widgets/custom_image_widget.dart';
import 'package:gptbanqbusiness/utils/assets.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';

import '../../../l10n/app_localizations.dart';
import '../../../translation/dyn_text.dart';

class CdgBanner extends StatelessWidget {
  const CdgBanner({
    super.key,
    required this.text,
  });

  final String text;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!; // ✅ get localized strings

    return InkWell(
      onTap: () => Navigator.pushNamedAndRemoveUntil(
          context, 'cdgInvestmentDashboardScreen', (r) => false),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(52.58),
          color: CustomColor.green.withValues(alpha:0.2),
          border: Border.all(color: CustomColor.whiteColor, width: 2),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: CustomColor.green.withValues(alpha:0.2),
              ),
              child: const CustomImageWidget(
                imagePath: StaticAssets.cdgDevice,
                imageType: 'png',
                height: 40,
                width: 40,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: DynText(
                  t.cdgBannerText(text),  // ✅ localized text
                  textAlign: TextAlign.left,
                  style: GoogleFonts.inter(
                    color: CustomColor.black,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 10),
              child: Icon(
                Icons.arrow_forward_ios_sharp,
                color: Colors.black,
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
