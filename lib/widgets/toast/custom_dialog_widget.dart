import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:gptbanqbusiness/utils/assets.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:gptbanqbusiness/widgets/custom_image_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Config/locale_cubit.dart';
import '../../translation/dynamic_translator.dart';
import '../../translation/dyn_text.dart';

class CustomDialogWidget {
  /// ✅ ONLY CHANGE: make button texts dynamic (translated)
  static Future<List<String>> _trButtons(
    BuildContext context,
    List<String> texts,
  ) async {
    final localeTag = context.read<LocaleCubit>().state.toLanguageTag();
    final lang = localeTag.split(RegExp(r'[_-]')).first.toLowerCase();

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

  // Success Dialog
  static Future<void> showSuccessDialog({
    required BuildContext context,
    required String title,
    required String subTitle,
    String? btnOkText,
    VoidCallback? btnOkOnPress,
    bool dismissOnTouchOutside = true,
  }) async {
    final ok = btnOkText ?? 'Great!';
    final tr = await _trButtons(context, [ok]);

    AwesomeDialog(
      context: context,
      dialogType: DialogType.noHeader,
      animType: AnimType.rightSlide,
      dismissOnTouchOutside: dismissOnTouchOutside,
      body: _customBodySuccessWidget(
        context: context,
        image: StaticAssets.successDialog,
        title: title,
        subTitle: subTitle,
        color: CustomColor.green.withValues(alpha: 0.2),
      ),
      btnOkText: tr[0],
      // ✅ translated
      btnOkOnPress: btnOkOnPress ?? () {},
      btnOkColor: CustomColor.primaryColor,
    ).show();
  }

  // Error Dialog
  static Future<void> showErrorDialog({
    required BuildContext context,
    required String title,
    required String subTitle,
    String? btnOkText,
    VoidCallback? btnOkOnPress,
    bool dismissOnTouchOutside = true,
  }) async {
    final ok = btnOkText ?? 'Retry';
    final tr = await _trButtons(context, [ok]);

    AwesomeDialog(
      context: context,
      dialogType: DialogType.noHeader,
      dialogBackgroundColor: CustomColor.whiteColor,
      animType: AnimType.rightSlide,
      dismissOnTouchOutside: dismissOnTouchOutside,
      body: _customBodyWidget(
        context: context,
        image: StaticAssets.errorDialog,
        title: title,
        subTitle: subTitle,
        color: CustomColor.errorColor.withValues(alpha: 0.2),
      ),
      btnOkText: tr[0],
      // ✅ translated
      btnOkOnPress: btnOkOnPress ?? () {},
    ).show();
  }

  // Not Found Dialog
  static Future<void> showNotFoundDialog({
    required BuildContext context,
    required String title,
    required String subTitle,
    String? btnOkText,
    VoidCallback? btnOkOnPress,
    bool dismissOnTouchOutside = true,
  }) async {
    final ok = btnOkText ?? 'Close';
    final tr = await _trButtons(context, [ok]);

    AwesomeDialog(
      context: context,
      dialogType: DialogType.noHeader,
      animType: AnimType.topSlide,
      dismissOnTouchOutside: dismissOnTouchOutside,
      body: _customBodyWidget(
        context: context,
        image: StaticAssets.warningDialog,
        title: title,
        subTitle: subTitle,
        color: CustomColor.green.withValues(alpha: 0.2),
      ),
      btnOkText: tr[0],
      // ✅ translated
      dialogBackgroundColor: CustomColor.whiteColor,
      btnOkOnPress: btnOkOnPress ?? () {},
      btnOkColor: CustomColor.primaryColor,
    ).show();
  }

  // Warning Dialog
  static Future<void> showWarningDialog({
    required BuildContext context,
    required String title,
    required String subTitle,
    String? btnOkText,
    String? btnCancelText,
    VoidCallback? btnOkOnPress,
    VoidCallback? btnCancelOnPress,
    bool dismissOnTouchOutside = true,
  }) async {
    final ok = btnOkText ?? 'Understood';
    final cancel = btnCancelText ?? 'Cancel';

    // ✅ translate only button texts
    final tr = await _trButtons(context, [ok, cancel]);

    AwesomeDialog(
      context: context,
      dialogType: DialogType.noHeader,
      animType: AnimType.bottomSlide,
      dismissOnTouchOutside: dismissOnTouchOutside,
      body: _customBodyWidget(
        context: context,
        image: StaticAssets.warningDialog,
        title: title,
        subTitle: subTitle,
        color: CustomColor.green.withValues(alpha: 0.2),
      ),
      btnOkText: tr[0],
      // ✅ translated
      btnCancelText: tr[1],
      // ✅ translated
      btnOkOnPress: btnOkOnPress ?? () {},
      btnCancelOnPress: btnCancelOnPress,
      btnOkColor: CustomColor.primaryColor,
    ).show();
  }

  static Widget _customBodyWidget({
    required BuildContext context,
    required String image,
    required String title,
    required Color color,
    required String subTitle,
  }) {
    return _DialogTranslatedBody(
      image: image,
      isAssetImage: false,
      title: title,
      subTitle: subTitle,
    );
  }

  static Widget _customBodySuccessWidget({
    required BuildContext context,
    required String image,
    required String title,
    required Color color,
    required String subTitle,
  }) {
    return _DialogTranslatedBody(
      image: image,
      isAssetImage: true,
      title: title,
      subTitle: subTitle,
    );
  }
}

/// Small stateful widget to translate plain String titles/subtitles
/// using your DynamicTranslator + LocaleCubit (same pattern as SearchInputWidget)
class _DialogTranslatedBody extends StatefulWidget {
  final String image;
  final bool isAssetImage;
  final String title;
  final String subTitle;

  const _DialogTranslatedBody({
    required this.image,
    required this.isAssetImage,
    required this.title,
    required this.subTitle,
  });

  @override
  State<_DialogTranslatedBody> createState() => _DialogTranslatedBodyState();
}

class _DialogTranslatedBodyState extends State<_DialogTranslatedBody> {
  String _titleTr = '';
  String _subTitleTr = '';
  String? _lastLocaleTag;
  bool _loading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final localeTag = context.watch<LocaleCubit>().state.toLanguageTag();
    if (_lastLocaleTag != localeTag) {
      _lastLocaleTag = localeTag;
      _load(localeTag);
    }
  }

  Future<void> _load(String localeTag) async {
    if (_loading) return;
    _loading = true;

    try {
      final translator = context.read<DynamicTranslator>();

      await translator.predownloadTargetModel(localeTag);

      final out = await Future.wait<String>([
        translator.translateTo(
          widget.title,
          localeTag,
          detectSource: false,
          sourceBcp47: 'en',
        ),
        translator.translateTo(
          widget.subTitle,
          localeTag,
          detectSource: false,
          sourceBcp47: 'en',
        ),
      ]);

      if (!mounted) return;
      setState(() {
        _titleTr = out[0];
        _subTitleTr = out[1];
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _titleTr = widget.title;
        _subTitleTr = widget.subTitle;
      });
    } finally {
      _loading = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _titleTr.isNotEmpty ? _titleTr : widget.title;
    final subTitle = _subTitleTr.isNotEmpty ? _subTitleTr : widget.subTitle;

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          widget.isAssetImage
              ? Image.asset(
                  widget.image,
                  height: 95,
                  width: 95,
                )
              : CustomImageWidget(
                  imagePath: widget.image,
                  imageType: 'svg',
                  height: 56,
                  width: 56,
                ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: DynText(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: CustomColor.black,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: DynText(
              subTitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: CustomColor.black,
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
