// lib/Screens/dashboard/widgets/sof_banner.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:gptbanqbusiness/widgets/custom_image_widget.dart';
import 'package:gptbanqbusiness/utils/assets.dart';

import '../../../translation/dyn_text.dart';

class SofBanner extends StatelessWidget {
  const SofBanner({super.key, required this.text, this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap ??
          () => Navigator.pushNamedAndRemoveUntil(
              context, 'profileScreen', (route) => false),
      child: Container(
        margin: const EdgeInsets.only(left: 16, right: 16, top: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(52.58),
          color: CustomColor.errorColor.withValues(alpha:0.2),
          border: Border.all(color: CustomColor.whiteColor, width: 2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: CustomColor.errorColor,
              ),
              child: const CustomImageWidget(
                imagePath: StaticAssets.warning,
                imageType: 'svg',
                height: 16,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: DynText(
                  text,
                  textAlign: TextAlign.left,
                  style: GoogleFonts.inter(
                    color: CustomColor.errorColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
