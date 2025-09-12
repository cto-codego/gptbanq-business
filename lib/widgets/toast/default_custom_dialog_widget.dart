import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../utils/assets.dart';
import '../../utils/input_fields/custom_color.dart';
import '../custom_image_widget.dart';

class DefaultCustomDialogWidget {
  // Always-alive context from root navigator; falls back to given context.
  static BuildContext _safeContext(BuildContext context) {
    final root = Navigator.of(context, rootNavigator: true).overlay?.context;
    return root ?? context;
  }

  // Defer UI to next frame to avoid "deactivated ancestor" errors.
  static void _showDeferred(VoidCallback showFn) {
    WidgetsBinding.instance.addPostFrameCallback((_) => showFn());
  }

  // ---------- Public API (same shape as your old one) ----------

  static void showSuccessDialog({
    required BuildContext context,
    required String title,
    required String subTitle,
    String? btnOkText,
    VoidCallback? btnOkOnPress,
    bool dismissOnTouchOutside = true,
  }) {
    final ctx = _safeContext(context);
    _showDeferred(() {
      AwesomeDialog(
        context: ctx,
        dialogType: DialogType.noHeader,
        animType: AnimType.rightSlide,
        dismissOnTouchOutside: dismissOnTouchOutside,
        dialogBackgroundColor: CustomColor.whiteColor,
        body: _bodySuccess(
          image: StaticAssets.successDialog,
          title: title,
          subTitle: subTitle,
        ),
        btnOkText: btnOkText ?? 'Great!',
        btnOkOnPress: btnOkOnPress ?? () {},
        btnOkColor: CustomColor.primaryColor,
      ).show();
    });
  }

  static void showErrorDialog({
    required BuildContext context,
    required String title,
    required String subTitle,
    String? btnOkText,
    VoidCallback? btnOkOnPress,
    bool dismissOnTouchOutside = true,
  }) {
    final ctx = _safeContext(context);
    _showDeferred(() {
      AwesomeDialog(
        context: ctx,
        dialogType: DialogType.noHeader,
        animType: AnimType.rightSlide,
        dismissOnTouchOutside: dismissOnTouchOutside,
        dialogBackgroundColor: CustomColor.whiteColor,
        body: _bodyGeneric(
          image: StaticAssets.errorDialog,
          title: title,
          subTitle: subTitle,
        ),
        btnOkText: btnOkText ?? 'Retry',
        btnOkOnPress: btnOkOnPress ?? () {},
        btnOkColor: CustomColor.primaryColor,
      ).show();
    });
  }

  static void showNotFoundDialog({
    required BuildContext context,
    required String title,
    required String subTitle,
    String? btnOkText,
    VoidCallback? btnOkOnPress,
    bool dismissOnTouchOutside = true,
  }) {
    final ctx = _safeContext(context);
    _showDeferred(() {
      AwesomeDialog(
        context: ctx,
        dialogType: DialogType.noHeader,
        animType: AnimType.topSlide,
        dismissOnTouchOutside: dismissOnTouchOutside,
        dialogBackgroundColor: CustomColor.whiteColor,
        body: _bodyGeneric(
          image: StaticAssets.warningDialog,
          title: title,
          subTitle: subTitle,
        ),
        btnOkText: btnOkText ?? 'Close',
        btnOkOnPress: btnOkOnPress ?? () {},
        btnOkColor: CustomColor.primaryColor,
      ).show();
    });
  }

  static void showWarningDialog({
    required BuildContext context,
    required String title,
    required String subTitle,
    String? btnOkText,
    String? btnCancelText,
    VoidCallback? btnOkOnPress,
    VoidCallback? btnCancelOnPress,
    bool dismissOnTouchOutside = true,
  }) {
    final ctx = _safeContext(context);
    _showDeferred(() {
      AwesomeDialog(
        context: ctx,
        dialogType: DialogType.noHeader,
        animType: AnimType.bottomSlide,
        dismissOnTouchOutside: dismissOnTouchOutside,
        dialogBackgroundColor: CustomColor.whiteColor,
        body: _bodyGeneric(
          image: StaticAssets.warningDialog,
          title: title,
          subTitle: subTitle,
        ),
        btnOkText: btnOkText ?? 'Understood',
        btnCancelText: btnCancelText ?? 'Cancel',
        btnOkOnPress: btnOkOnPress ?? () {},
        btnCancelOnPress: btnCancelOnPress,
        btnOkColor: CustomColor.primaryColor,
      ).show();
    });
  }

  // ---------- Bodies (shrink-wrapped) ----------

  static Widget _bodyGeneric({
    required String image,
    required String title,
    required String subTitle,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CustomImageWidget(
              imagePath: image, imageType: 'svg', height: 56, width: 56),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              color: CustomColor.black,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subTitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              color: CustomColor.black,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  static Widget _bodySuccess({
    required String image,
    required String title,
    required String subTitle,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(image, height: 95, width: 95),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              color: CustomColor.black,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subTitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              color: CustomColor.black,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
