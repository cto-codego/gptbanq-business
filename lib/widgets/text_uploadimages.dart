import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../Config/locale_cubit.dart';
import '../translation/dynamic_translator.dart';
import '../translation/dyn_text.dart';
import '../utils/custom_style.dart';
import '../utils/input_fields/custom_color.dart';

class Inputuploadimage extends StatefulWidget {
  final TextEditingController controller;
  final String label, hint;

  bool? isconirmpassword = false;
  String? password = '';
  bool isEmail, ispassword;
  bool? ishide = false;

  final ontap;

  Inputuploadimage({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.isEmail,
    required this.ispassword,
    this.isconirmpassword,
    this.ontap,
    this.ishide,
    this.password,
  });

  @override
  State<Inputuploadimage> createState() => _InputuploadimageState();
}

class _InputuploadimageState extends State<Inputuploadimage> {
  final FocusNode myFocusNode = FocusNode();
  bool bordershoww = false;

  // ---- dynamic translation ----
  String _labelTr = '';
  String _hintTr = '';
  String? _lastLocaleTag;
  bool _loadingTr = false;

  @override
  void initState() {
    super.initState();
    bordershoww = widget.controller.text.isNotEmpty;
    myFocusNode.addListener(() => setState(() {}));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final localeTag = context.watch<LocaleCubit>().state.toLanguageTag();
    if (_lastLocaleTag != localeTag) {
      _lastLocaleTag = localeTag;
      _loadTexts(localeTag);
    }
  }

  Future<void> _loadTexts(String localeTag) async {
    if (_loadingTr) return;
    _loadingTr = true;

    try {
      final translator = context.read<DynamicTranslator>();
      await translator.predownloadTargetModel(localeTag);

      final labelOut = await translator.translateTo(
        widget.label,
        localeTag,
        detectSource: false,
        sourceBcp47: 'en',
      );
      final hintOut = await translator.translateTo(
        widget.hint,
        localeTag,
        detectSource: false,
        sourceBcp47: 'en',
      );

      if (!mounted) return;
      setState(() {
        _labelTr = labelOut;
        _hintTr = hintOut;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _labelTr = widget.label;
        _hintTr = widget.hint;
      });
    } finally {
      _loadingTr = false;
    }
  }

  @override
  void dispose() {
    myFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = _labelTr.isNotEmpty ? _labelTr : widget.label;
    final hint = _hintTr.isNotEmpty ? _hintTr : widget.hint;

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 5),
          child: DynText(
            label,
            style: GoogleFonts.inter(
              color: myFocusNode.hasFocus || bordershoww
                  ? CustomColor.primaryColor
                  : CustomColor.inputFieldTitleTextColor,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        TextFormField(
          controller: widget.controller,
          focusNode: myFocusNode,
          obscureText: widget.ishide ?? false,
          readOnly: true,
          onTap: () => widget.ontap(),
          autovalidateMode: AutovalidateMode.onUserInteraction,
          onChanged: (v) => setState(() => bordershoww = v.isNotEmpty),
          style: CustomStyle.loginInputTextStyle,
          decoration: InputDecoration(
            filled: true,
            fillColor: myFocusNode.hasFocus
                ? CustomColor.whiteColor
                : CustomColor.primaryInputHintColor,
            contentPadding: const EdgeInsets.all(16),
            hintText: hint,
            hintStyle: CustomStyle.loginInputTextHintStyle,
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: bordershoww
                    ? CustomColor.primaryColor
                    : CustomColor.primaryInputHintBorderColor,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(11),
            ),
            errorBorder: OutlineInputBorder(
              borderSide:
                  const BorderSide(color: CustomColor.errorColor, width: 1),
              borderRadius: BorderRadius.circular(11),
            ),
            errorMaxLines: 2,
            focusedErrorBorder: OutlineInputBorder(
              borderSide:
                  const BorderSide(color: CustomColor.errorColor, width: 1),
              borderRadius: BorderRadius.circular(11),
            ),
            errorStyle: GoogleFonts.inter(color: CustomColor.errorColor),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: CustomColor.primaryColor, width: 1),
              borderRadius: BorderRadius.circular(11),
            ),
            border: OutlineInputBorder(
              borderSide: BorderSide(color: CustomColor.primaryColor, width: 1),
              borderRadius: BorderRadius.circular(11),
            ),
            disabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: CustomColor.primaryColor, width: 1),
              borderRadius: BorderRadius.circular(11),
            ),
            enabled: true,
          ),
        ),
        const SizedBox(height: 15),
      ],
    );
  }
}
