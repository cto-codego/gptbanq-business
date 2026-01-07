import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:gptbanqbusiness/utils/validator.dart';

import 'package:gptbanqbusiness/Config/locale_cubit.dart';
import '../../translation/dynamic_translator.dart';
import '../../utils/custom_style.dart';
import '../../utils/input_fields/custom_color.dart';

class DefaultInputFieldWidget extends StatefulWidget {
  final TextEditingController controller;

  /// Base (English) hint
  final String hint;

  final bool isEmail, isPassword, isSixteenDigits;
  final bool? isConfirmPassword;
  final String? password;
  final bool? isHide;
  final TextInputType? keyboardType;
  final Function? onChanged;
  final Function? onTap;
  final bool? readOnly;
  final BorderRadius borderRadius;
  final bool autofocus;

  const DefaultInputFieldWidget({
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
    this.borderRadius = const BorderRadius.only(
      topLeft: Radius.circular(11),
      topRight: Radius.circular(11),
      bottomLeft: Radius.circular(11),
      bottomRight: Radius.circular(11),
    ),
    this.keyboardType,
  });

  @override
  State<DefaultInputFieldWidget> createState() =>
      _DefaultInputFieldWidgetState();
}

class _DefaultInputFieldWidgetState extends State<DefaultInputFieldWidget> {
  final FocusNode myFocusNode = FocusNode();
  bool bordershoww = false;

  // translated strings
  String _hintTr = '';
  final Map<String, String> _errCache = {}; // locale|msg -> translated
  String? _lastLocaleTag;
  bool _loadingHint = false;

  @override
  void initState() {
    super.initState();
    myFocusNode.addListener(() => setState(() {}));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final localeTag = context.watch<LocaleCubit>().state.toLanguageTag();
    if (_lastLocaleTag != localeTag) {
      _lastLocaleTag = localeTag;
      _errCache.clear();
      _loadHint(localeTag);
    }
  }

  Future<void> _loadHint(String localeTag) async {
    if (_loadingHint) return;
    _loadingHint = true;

    try {
      final translator = context.read<DynamicTranslator>();

      // optional: reduce first-lag
      await translator.predownloadTargetModel(localeTag);

      final out = await translator.translateTo(
        widget.hint,
        localeTag,
        detectSource: false,
        sourceBcp47: 'en',
      );

      if (!mounted) return;
      setState(() => _hintTr = out);
    } catch (_) {
      if (!mounted) return;
      setState(() => _hintTr = widget.hint);
    } finally {
      _loadingHint = false;
    }
  }

  Future<String> _translateError(String msg, String localeTag) async {
    final key = '$localeTag|$msg';
    final cached = _errCache[key];
    if (cached != null) return cached;

    try {
      final translator = context.read<DynamicTranslator>();
      final out = await translator.translateTo(
        msg,
        localeTag,
        detectSource: false,
        sourceBcp47: 'en',
      );
      _errCache[key] = out;
      return out;
    } catch (_) {
      _errCache[key] = msg;
      return msg;
    }
  }

  @override
  void dispose() {
    myFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hintText = _hintTr.isNotEmpty ? _hintTr : widget.hint;
    final localeTag = context.watch<LocaleCubit>().state.toLanguageTag();

    return _TranslatedValidatorField(
      controller: widget.controller,
      focusNode: myFocusNode,
      keyboardType: widget.keyboardType,
      obscureText: widget.isHide ?? false,
      readOnly: widget.readOnly ?? false,
      autofocus: widget.autofocus,
      style: CustomStyle.loginInputTextStyle,
      onTap: widget.onTap,
      onChanged: (v) {
        setState(() => bordershoww = v.isNotEmpty);
        widget.onChanged?.call();
      },
      decorationBuilder: (errorText) {
        return InputDecoration(
          errorText: errorText,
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
            borderSide:  BorderSide(
              color: CustomColor.primaryColor,
              width: 1,
            ),
            borderRadius: widget.borderRadius,
          ),
          border: OutlineInputBorder(
            borderSide:  BorderSide(
              color: CustomColor.primaryColor,
              width: 1,
            ),
            borderRadius: widget.borderRadius,
          ),
          disabledBorder: OutlineInputBorder(
            borderSide:  BorderSide(
              color: CustomColor.primaryColor,
              width: 1,
            ),
            borderRadius: widget.borderRadius,
          ),
        );
      },
      validatorAsync: (value) async {
        final baseMsg = Validator.validateValues(
          context: context,
          value: value,
          isEmail: widget.isEmail,
          isChangePassword: widget.isPassword,
          isConfirmPassword: widget.isConfirmPassword ?? false,
          password: widget.password ?? '',
          isSixteenDigits: widget.isSixteenDigits,
        );

        if (baseMsg == null || baseMsg.isEmpty) return null;
        return await _translateError(baseMsg, localeTag);
      },
    );
  }
}

/// Async validator helper (same idea as before)
class _TranslatedValidatorField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final TextInputType? keyboardType;
  final bool obscureText;
  final bool readOnly;
  final bool autofocus;
  final TextStyle style;
  final Function? onTap;
  final void Function(String v) onChanged;

  final InputDecoration Function(String? errorText) decorationBuilder;
  final Future<String?> Function(String? value) validatorAsync;

  const _TranslatedValidatorField({
    required this.controller,
    required this.focusNode,
    required this.keyboardType,
    required this.obscureText,
    required this.readOnly,
    required this.autofocus,
    required this.style,
    required this.onTap,
    required this.onChanged,
    required this.decorationBuilder,
    required this.validatorAsync,
  });

  @override
  State<_TranslatedValidatorField> createState() =>
      _TranslatedValidatorFieldState();
}

class _TranslatedValidatorFieldState extends State<_TranslatedValidatorField> {
  String? _errorText;
  int _seq = 0;

  Future<void> _runValidation() async {
    final current = ++_seq;
    final msg = await widget.validatorAsync(widget.controller.text);
    if (!mounted) return;
    if (current != _seq) return;
    setState(() => _errorText = msg);
  }

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_runValidation);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_runValidation);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      keyboardType: widget.keyboardType,
      obscureText: widget.obscureText,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      style: widget.style,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: widget.decorationBuilder(_errorText),
      onChanged: (v) {
        widget.onChanged(v);
        _runValidation();
      },
      onTap: widget.onTap == null ? null : () => widget.onTap!.call(),
    );
  }
}
