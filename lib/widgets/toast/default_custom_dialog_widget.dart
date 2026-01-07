import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Config/locale_cubit.dart';
import '../../translation/dynamic_translator.dart';
import '../../translation/dyn_text.dart';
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

  static String _langFromTag(String localeTag) {
    return localeTag.split(RegExp(r'[_-]')).first.toLowerCase();
  }

  /// ✅ ONLY CHANGE: translate button texts dynamically (same MLKit flow)
  static Future<List<String>> _trButtons(
    BuildContext context,
    List<String> texts,
  ) async {
    final localeTag = context.read<LocaleCubit>().state.toLanguageTag();
    final lang = _langFromTag(localeTag);

    // English => no translation
    if (lang == 'en') return texts;

    try {
      final translator = context.read<DynamicTranslator>();
      await translator.predownloadTargetModel(lang);

      return await translator.translateListTo(
        texts,
        lang,
        detectSource: false,
        sourceBcp47: 'en',
      );
    } catch (_) {
      return texts; // fallback
    }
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
      () async {
        final ok = btnOkText ?? 'Great!';
        final tr = await _trButtons(ctx, [ok]);

        AwesomeDialog(
          context: ctx,
          dialogType: DialogType.noHeader,
          animType: AnimType.rightSlide,
          dismissOnTouchOutside: dismissOnTouchOutside,
          dialogBackgroundColor: CustomColor.whiteColor,
          body: _DynamicDialogBody(
            isSuccess: true,
            imagePath: StaticAssets.successDialog,
            title: title,
            subTitle: subTitle,
          ),
          btnOkText: tr[0],
          // ✅ translated
          btnOkOnPress: btnOkOnPress ?? () {},
          btnOkColor: CustomColor.primaryColor,
        ).show();
      }();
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
      () async {
        final ok = btnOkText ?? 'Retry';
        final tr = await _trButtons(ctx, [ok]);

        AwesomeDialog(
          context: ctx,
          dialogType: DialogType.noHeader,
          animType: AnimType.rightSlide,
          dismissOnTouchOutside: dismissOnTouchOutside,
          dialogBackgroundColor: CustomColor.whiteColor,
          body: _DynamicDialogBody(
            isSuccess: false,
            imagePath: StaticAssets.errorDialog,
            title: title,
            subTitle: subTitle,
          ),
          btnOkText: tr[0],
          // ✅ translated
          btnOkOnPress: btnOkOnPress ?? () {},
          btnOkColor: CustomColor.primaryColor,
        ).show();
      }();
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
      () async {
        final ok = btnOkText ?? 'Close';
        final tr = await _trButtons(ctx, [ok]);

        AwesomeDialog(
          context: ctx,
          dialogType: DialogType.noHeader,
          animType: AnimType.topSlide,
          dismissOnTouchOutside: dismissOnTouchOutside,
          dialogBackgroundColor: CustomColor.whiteColor,
          body: _DynamicDialogBody(
            isSuccess: false,
            imagePath: StaticAssets.warningDialog,
            title: title,
            subTitle: subTitle,
          ),
          btnOkText: tr[0],
          // ✅ translated
          btnOkOnPress: btnOkOnPress ?? () {},
          btnOkColor: CustomColor.primaryColor,
        ).show();
      }();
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
      () async {
        final ok = btnOkText ?? 'Understood';
        final cancel = btnCancelText ?? 'Cancel';
        final tr = await _trButtons(ctx, [ok, cancel]);

        AwesomeDialog(
          context: ctx,
          dialogType: DialogType.noHeader,
          animType: AnimType.bottomSlide,
          dismissOnTouchOutside: dismissOnTouchOutside,
          dialogBackgroundColor: CustomColor.whiteColor,
          body: _DynamicDialogBody(
            isSuccess: false,
            imagePath: StaticAssets.warningDialog,
            title: title,
            subTitle: subTitle,
          ),
          btnOkText: tr[0],
          // ✅ translated
          btnCancelText: tr[1],
          // ✅ translated
          btnOkOnPress: btnOkOnPress ?? () {},
          btnCancelOnPress: btnCancelOnPress,
          btnOkColor: CustomColor.primaryColor,
        ).show();
      }();
    });
  }
}

/// ONLY text becomes dynamic (ML Kit), UI layout unchanged.
class _DynamicDialogBody extends StatefulWidget {
  final bool isSuccess;
  final String imagePath;
  final String title;
  final String subTitle;

  const _DynamicDialogBody({
    required this.isSuccess,
    required this.imagePath,
    required this.title,
    required this.subTitle,
  });

  @override
  State<_DynamicDialogBody> createState() => _DynamicDialogBodyState();
}

class _DynamicDialogBodyState extends State<_DynamicDialogBody> {
  String _titleTr = '';
  String _subTr = '';
  String? _lastLocaleTag;
  bool _loading = false;

  String _langFromTag(String localeTag) {
    return localeTag.split(RegExp(r'[_-]')).first.toLowerCase();
  }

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

    final lang = _langFromTag(localeTag);

    // English => no translation
    if (lang == 'en') {
      if (!mounted) return;
      setState(() {
        _titleTr = widget.title;
        _subTr = widget.subTitle;
      });
      _loading = false;
      return;
    }

    try {
      final translator = context.read<DynamicTranslator>();

      await translator.predownloadTargetModel(lang);

      final out = await Future.wait<String>([
        translator.translateTo(
          widget.title,
          lang,
          detectSource: false,
          sourceBcp47: 'en',
        ),
        translator.translateTo(
          widget.subTitle,
          lang,
          detectSource: false,
          sourceBcp47: 'en',
        ),
      ]);

      if (!mounted) return;
      setState(() {
        _titleTr = out[0];
        _subTr = out[1];
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _titleTr = widget.title;
        _subTr = widget.subTitle;
      });
    } finally {
      _loading = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _titleTr.isNotEmpty ? _titleTr : widget.title;
    final subTitle = _subTr.isNotEmpty ? _subTr : widget.subTitle;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (widget.isSuccess)
            Image.asset(widget.imagePath, height: 95, width: 95)
          else
            CustomImageWidget(
              imagePath: widget.imagePath,
              imageType: 'svg',
              height: 56,
              width: 56,
            ),
          const SizedBox(height: 8),
          DynText(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              color: CustomColor.black,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          DynText(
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
