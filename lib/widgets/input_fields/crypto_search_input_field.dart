import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:gptbanqbusiness/utils/assets.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:gptbanqbusiness/widgets/custom_image_widget.dart';

import 'package:gptbanqbusiness/Config/locale_cubit.dart';
import '../../translation/dynamic_translator.dart';
import '../../utils/custom_style.dart';

class CryptoSearchInputWidget extends StatefulWidget {
  final TextEditingController controller;
  final Function(String) onChanged;

  const CryptoSearchInputWidget({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  @override
  State<CryptoSearchInputWidget> createState() =>
      _CryptoSearchInputWidgetState();
}

class _CryptoSearchInputWidgetState extends State<CryptoSearchInputWidget> {
  final FocusNode myFocusNode = FocusNode();
  bool bordershoww = false;

  // translated hint
  String _hintTr = '';
  String? _lastLocaleTag;
  bool _loading = false;

  @override
  void initState() {
    super.initState();

    myFocusNode.addListener(() {
      setState(() {
        bordershoww = myFocusNode.hasFocus || widget.controller.text.isNotEmpty;
      });
    });

    widget.controller.addListener(() {
      if (!mounted) return;
      setState(() {
        bordershoww = myFocusNode.hasFocus || widget.controller.text.isNotEmpty;
      });
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final localeTag = context.watch<LocaleCubit>().state.toLanguageTag();
    if (_lastLocaleTag != localeTag) {
      _lastLocaleTag = localeTag;
      _loadHint(localeTag);
    }
  }

  Future<void> _loadHint(String localeTag) async {
    if (_loading) return;
    _loading = true;

    try {
      final translator = context.read<DynamicTranslator>();

      // optional: reduce first-lag
      await translator.predownloadTargetModel(localeTag);

      final out = await translator.translateTo(
        'Search',
        localeTag,
        detectSource: false,
        sourceBcp47: 'en',
      );

      if (!mounted) return;
      setState(() => _hintTr = out);
    } catch (_) {
      if (!mounted) return;
      setState(() => _hintTr = 'Search');
    } finally {
      _loading = false;
    }
  }

  @override
  void dispose() {
    myFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hintText = _hintTr.isNotEmpty ? _hintTr : 'Search';

    return TextField(
      controller: widget.controller,
      focusNode: myFocusNode,
      onChanged: widget.onChanged,
      decoration: InputDecoration(
        errorStyle: GoogleFonts.inter(color: CustomColor.errorColor),
        contentPadding: const EdgeInsets.all(16),
        hintText: hintText,
        hintStyle: CustomStyle.loginInputTextHintStyle,
        filled: true,
        fillColor: myFocusNode.hasFocus
            ? CustomColor.whiteColor
            : CustomColor.primaryInputHintColor,
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: bordershoww
                ? CustomColor.primaryColor
                : CustomColor.primaryInputHintBorderColor,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        errorBorder: OutlineInputBorder(
          borderSide: const BorderSide(
            color: CustomColor.errorColor,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: const BorderSide(
            color: CustomColor.errorColor,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: CustomColor.primaryColor,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        border: OutlineInputBorder(
          borderSide: BorderSide(
            color: CustomColor.primaryColor,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        disabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: CustomColor.primaryColor,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        suffixIcon: Padding(
          padding: const EdgeInsets.all(14.0),
          child: CustomImageWidget(
            imagePath: StaticAssets.searchMd,
            imageType: 'svg',
            height: 18,
          ),
        ),
      ),
    );
  }
}
