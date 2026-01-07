import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:gptbanqbusiness/Config/locale_cubit.dart';
import '../../translation/dynamic_translator.dart';
import '../../utils/input_fields/custom_color.dart';

class ExchangeInputFieldWidget extends StatefulWidget {
  final TextEditingController controller;

  /// Base (English) hint
  final String hint;

  final bool isEmail, isPassword, isSixteenDigits;
  final bool? isConfirmPassword;
  final String? password;
  final bool? isHide;
  final TextInputType? keyboardType;
  final Function(String)? onChanged;
  final Function? onTap;
  final bool? readOnly;
  final BorderRadius borderRadius;
  final bool autofocus;
  final Widget? prefixIcon;

  /// Dynamic suffix (e.g. currency). If you want it translated, pass text here.
  final String? suffixText;

  final FocusNode? focusNode;

  const ExchangeInputFieldWidget({
    super.key,
    required this.controller,
    required this.hint,
    required this.isEmail,
    required this.isPassword,
    this.isSixteenDigits = false,
    this.isConfirmPassword,
    this.onChanged,
    this.onTap,
    this.isHide,
    this.readOnly,
    this.password,
    this.autofocus = false,
    this.borderRadius = const BorderRadius.all(Radius.circular(0)),
    this.keyboardType,
    this.prefixIcon,
    this.suffixText,
    this.focusNode,
  });

  @override
  State<ExchangeInputFieldWidget> createState() =>
      _ExchangeInputFieldWidgetState();
}

class _ExchangeInputFieldWidgetState extends State<ExchangeInputFieldWidget> {
  String _hintTr = '';
  String _suffixTr = '';
  String? _lastLocaleTag;
  bool _loading = false;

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
        if (widget.suffixText != null && widget.suffixText!.trim().isNotEmpty)
          widget.suffixText!.trim(),
      ];

      final out = await translator.translateListTo(
        texts,
        localeTag,
        detectSource: false,
        sourceBcp47: 'en',
      );

      if (!mounted) return;

      setState(() {
        _hintTr = out.isNotEmpty ? out[0] : widget.hint;
        _suffixTr = (texts.length > 1 && out.length > 1) ? out[1] : '';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _hintTr = widget.hint;
        _suffixTr = widget.suffixText ?? '';
      });
    } finally {
      _loading = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final hintText = _hintTr.isNotEmpty ? _hintTr : widget.hint;

    // IMPORTANT: suffixText is optional; don't force unwrap with !
    final suffixText =
    (widget.suffixText == null || widget.suffixText!.trim().isEmpty)
        ? null
        : (_suffixTr.isNotEmpty ? _suffixTr : widget.suffixText);

    return Row(
      children: [
        if (widget.prefixIcon != null) widget.prefixIcon!,
        Expanded(
          child: TextFormField(
            textAlign: TextAlign.right,
            controller: widget.controller,
            focusNode: widget.focusNode,
            keyboardType: widget.keyboardType,
            obscureText: widget.isHide ?? false,
            onChanged: widget.onChanged,
            onTap: widget.onTap == null ? null : () => widget.onTap!(),
            readOnly: widget.readOnly ?? false,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: CustomColor.black,
            ),
            autofocus: widget.autofocus,
            decoration: InputDecoration(
              isDense: true,
              hintText: hintText,
              filled: true,
              fillColor: CustomColor.whiteColor,
              border: InputBorder.none,
              suffixText: suffixText,
              suffixStyle: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: CustomColor.black,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
