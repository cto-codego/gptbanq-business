import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:gptbanqbusiness/Config/locale_cubit.dart';
import '../../translation/dynamic_translator.dart';
import '../../translation/dyn_text.dart';
import '../../utils/custom_style.dart';
import '../../utils/input_fields/custom_color.dart';

class DynamicInputFieldWithTitleWidget extends StatefulWidget {
  final TextEditingController controller;
  final String title;
  final String hint;

  final bool isRequired;
  final TextInputType? keyboardType;
  final Function? onChanged;

  /// Regex pattern to validate input (optional)
  final String? pattern;

  final Function? onTap;
  final bool? readOnly;
  final BorderRadius borderRadius;
  final bool autofocus;

  final Widget? suffix;
  final Widget? suffixIcon;
  final Widget? prefix;
  final Widget? prefixIcon;

  const DynamicInputFieldWithTitleWidget({
    super.key,
    required this.controller,
    required this.hint,
    required this.title,
    this.isRequired = false,
    this.pattern,
    this.onChanged,
    this.onTap,
    this.readOnly,
    this.autofocus = false,
    this.borderRadius = const BorderRadius.only(
      topLeft: Radius.circular(11),
      topRight: Radius.circular(11),
      bottomLeft: Radius.circular(11),
      bottomRight: Radius.circular(11),
    ),
    this.keyboardType,
    this.suffix,
    this.suffixIcon,
    this.prefixIcon,
    this.prefix,
  });

  @override
  State<DynamicInputFieldWithTitleWidget> createState() =>
      _DynamicInputFieldWithTitleWidgetState();
}

class _DynamicInputFieldWithTitleWidgetState
    extends State<DynamicInputFieldWithTitleWidget> {
  final FocusNode myFocusNode = FocusNode();

  late final ValueNotifier<Color> titleColorNotifier =
      ValueNotifier<Color>(CustomColor.inputFieldTitleTextColor);

  // translated/cached strings
  String _hintTr = '';
  String _requiredTr = '';
  String _invalidTr = '';

  String? _lastLocaleTag;
  bool _loading = false;

  static const String _requiredEn = 'This field is required';
  static const String _invalidEn = 'Invalid format';

  @override
  void initState() {
    super.initState();
    myFocusNode.addListener(() {
      titleColorNotifier.value = myFocusNode.hasFocus
          ? CustomColor.primaryColor
          : CustomColor.inputFieldTitleTextColor;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final localeTag = context.watch<LocaleCubit>().state.toLanguageTag();
    if (_lastLocaleTag != localeTag) {
      _lastLocaleTag = localeTag;
      _loadStrings(localeTag);
    }
  }

  Future<void> _loadStrings(String localeTag) async {
    if (_loading) return;
    _loading = true;

    try {
      final translator = context.read<DynamicTranslator>();

      // optional: reduces first-lag
      await translator.predownloadTargetModel(localeTag);

      final texts = <String>[
        widget.hint,
        _requiredEn,
        _invalidEn,
      ];

      final out = await translator.translateListTo(
        texts,
        localeTag,
        detectSource: false,
        sourceBcp47: 'en',
      );

      if (!mounted) return;
      setState(() {
        _hintTr = out[0];
        _requiredTr = out[1];
        _invalidTr = out[2];
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _hintTr = widget.hint;
        _requiredTr = _requiredEn;
        _invalidTr = _invalidEn;
      });
    } finally {
      _loading = false;
    }
  }

  @override
  void dispose() {
    myFocusNode.dispose();
    titleColorNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hintText = _hintTr.isNotEmpty ? _hintTr : widget.hint;

    final requiredMsg = _requiredTr.isNotEmpty ? _requiredTr : _requiredEn;
    final invalidMsg = _invalidTr.isNotEmpty ? _invalidTr : _invalidEn;

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 5),
          child: ValueListenableBuilder<Color>(
            valueListenable: titleColorNotifier,
            builder: (context, titleColor, child) {
              return DynText(
                widget.title, // widget text => DynText OK here
                style: GoogleFonts.inter(
                  color: titleColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              );
            },
          ),
        ),
        TextFormField(
          controller: widget.controller,
          focusNode: myFocusNode,
          keyboardType: widget.keyboardType,
          validator: (value) {
            if (widget.isRequired && (value == null || value.isEmpty)) {
              return requiredMsg;
            }
            if (widget.pattern != null &&
                value != null &&
                value.isNotEmpty &&
                !RegExp(widget.pattern!).hasMatch(value)) {
              return invalidMsg;
            }
            return null;
          },
          onChanged: (v) => widget.onChanged?.call(),
          onTap: widget.onTap == null ? null : () => widget.onTap!.call(),
          readOnly: widget.readOnly ?? false,
          style: CustomStyle.loginInputTextStyle,
          autofocus: widget.autofocus,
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
                color: CustomColor.primaryColor,
                width: 1,
              ),
              borderRadius: widget.borderRadius,
            ),
            errorBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                color: CustomColor.errorColor,
                width: 1,
              ),
              borderRadius: widget.borderRadius,
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                color: CustomColor.errorColor,
                width: 1,
              ),
              borderRadius: widget.borderRadius,
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: CustomColor.primaryColor,
                width: 1,
              ),
              borderRadius: widget.borderRadius,
            ),
            border: OutlineInputBorder(
              borderSide: BorderSide(
                color: CustomColor.primaryColor,
                width: 1,
              ),
              borderRadius: widget.borderRadius,
            ),
            disabledBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: CustomColor.primaryColor,
                width: 1,
              ),
              borderRadius: widget.borderRadius,
            ),
            suffix: widget.suffix,
            suffixIcon: widget.suffixIcon,
            prefix: widget.prefix,
            prefixIcon: widget.prefixIcon,
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}
