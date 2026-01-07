// lib/Screens/dashboard/widgets/three_ds_banner.dart
import 'package:flutter/material.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../translation/dyn_text.dart';

class ThreeDSBanner extends StatelessWidget {
  const ThreeDSBanner({super.key, required this.text, this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: MediaQuery.of(context).size.width,
        margin: const EdgeInsets.only(left: 16, right: 16),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xffFFD058),
          borderRadius: BorderRadius.circular(52.58),
          border: Border.all(color: CustomColor.whiteColor, width: 2),
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: DynText(
            text,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              color: Color(0xFFFF6B00),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
