import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../translation/dyn_text.dart';
import '../../utils/input_fields/custom_color.dart';
import '../buttons/default_back_button_widget.dart';

class DefaultAppBarWidget extends StatelessWidget
    implements PreferredSizeWidget {
  final String title;
  final VoidCallback? onBack;
  final Widget? rightWidget;
  final Color backgroundColor; // new

  const DefaultAppBarWidget({
    super.key,
    required this.title,
    this.onBack,
    this.rightWidget,
    this.backgroundColor = CustomColor
        .dashboardBgColor, // default background color if not passed
  });

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        color: backgroundColor,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            DefaultBackButtonWidget(
              onTap: onBack ?? () => Navigator.pop(context),
            ),
            DynText(
              title,
              style: GoogleFonts.inter(
                color: CustomColor.black,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            rightWidget ?? const SizedBox(width: 20),
          ],
        ),
      ),
    );
  }
}
