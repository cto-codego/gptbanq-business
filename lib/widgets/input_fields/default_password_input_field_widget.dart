import 'package:gptbanqbusiness/utils/assets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:gptbanqbusiness/Config/locale_cubit.dart';
import '../../translation/dynamic_translator.dart';
import '../../utils/custom_style.dart';
import '../../utils/input_fields/custom_color.dart';

class DefaultPasswordInputFieldWidget extends StatefulWidget {
  final TextEditingController controller;

  /// Base (English) hint
  final String hint;

  final bool readOnly;
  final VoidCallback onChange;

  /// Optional custom validator (if you pass this, dynamic validator messages won’t be used)
  final String? Function(String?)? validator;

  final BorderRadius borderRadius;
  final bool autoFocus;

  const DefaultPasswordInputFieldWidget({
    super.key,
    required this.controller,
    required this.hint,
    this.readOnly = false,
    this.autoFocus = false,
    required this.onChange,
    this.validator,
    this.borderRadius = const BorderRadius.only(
      topLeft: Radius.circular(11),
      topRight: Radius.circular(11),
      bottomLeft: Radius.circular(11),
      bottomRight: Radius.circular(11),
    ),
  });

  @override
  State<DefaultPasswordInputFieldWidget> createState() =>
      _DefaultPasswordInputFieldWidgetState();
}

class _DefaultPasswordInputFieldWidgetState
    extends State<DefaultPasswordInputFieldWidget> {
  final FocusNode myFocusNode = FocusNode();
  bool bordershoww = false;
  bool isHidden = true;

  // translated/cached strings
  String _hintTr = '';

  String _msgRequiredTr = '';
  String _msgMin6Tr = '';
  String _msgUpperTr = '';
  String _msgDigitTr = '';
  String _msgSpecialTr = '';

  String? _lastLocaleTag;
  bool _loading = false;

  // English base messages
  static const String _msgRequired = 'Please enter your password';
  static const String _msgMin6 = 'Password must be at least 6 characters long';
  static const String _msgUpper =
      'Password must contain at least 1 uppercase letter';
  static const String _msgDigit = 'Password must contain at least 1 digit';
  static const String _msgSpecial =
      'Password must contain at least 1 special character';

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
      _loadStrings(localeTag);
    }
  }

  Future<void> _loadStrings(String localeTag) async {
    if (_loading) return;
    _loading = true;

    try {
      final translator = context.read<DynamicTranslator>();

      // optional: reduce first-lag
      await translator.predownloadTargetModel(localeTag);

      final out = await translator.translateListTo(
        <String>[
          widget.hint,
          _msgRequired,
          _msgMin6,
          _msgUpper,
          _msgDigit,
          _msgSpecial,
        ],
        localeTag,
        detectSource: false,
        sourceBcp47: 'en',
      );

      if (!mounted) return;

      setState(() {
        _hintTr = out[0];
        _msgRequiredTr = out[1];
        _msgMin6Tr = out[2];
        _msgUpperTr = out[3];
        _msgDigitTr = out[4];
        _msgSpecialTr = out[5];
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _hintTr = widget.hint;
        _msgRequiredTr = _msgRequired;
        _msgMin6Tr = _msgMin6;
        _msgUpperTr = _msgUpper;
        _msgDigitTr = _msgDigit;
        _msgSpecialTr = _msgSpecial;
      });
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
    final hintText = _hintTr.isNotEmpty ? _hintTr : widget.hint;

    return TextFormField(
      controller: widget.controller,
      focusNode: myFocusNode,
      obscureText: isHidden,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: widget.validator ?? _dynamicPasswordValidator,
      onChanged: (v) {
        setState(() => bordershoww = v.isNotEmpty);
        widget.onChange();
      },
      readOnly: widget.readOnly,
      style: CustomStyle.loginInputTextStyle,
      autofocus: widget.autoFocus,
      decoration: InputDecoration(
        errorStyle: GoogleFonts.inter(color: CustomColor.errorColor),
        contentPadding: const EdgeInsets.all(16),
        hintText: hintText,
        hintStyle: CustomStyle.loginInputTextHintStyle,
        filled: true,
        fillColor: myFocusNode.hasFocus
            ? CustomColor.whiteColor
            : CustomColor.primaryInputHintColor,
        suffixIcon: IconButton(
          icon: SvgPicture.asset(
            isHidden ? StaticAssets.eyeOff : StaticAssets.eyeOn,
            colorFilter: const ColorFilter.mode(
              CustomColor.black,
              BlendMode.srcIn,
            ),
            width: 20,
            height: 20,
          ),
          onPressed: () => setState(() => isHidden = !isHidden),
        ),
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
      ),
    );
  }

  String? _dynamicPasswordValidator(String? value) {
    final requiredMsg = _msgRequiredTr.isNotEmpty ? _msgRequiredTr : _msgRequired;
    final min6Msg = _msgMin6Tr.isNotEmpty ? _msgMin6Tr : _msgMin6;
    final upperMsg = _msgUpperTr.isNotEmpty ? _msgUpperTr : _msgUpper;
    final digitMsg = _msgDigitTr.isNotEmpty ? _msgDigitTr : _msgDigit;
    final specialMsg =
    _msgSpecialTr.isNotEmpty ? _msgSpecialTr : _msgSpecial;

    if (value == null || value.isEmpty) return requiredMsg;
    if (value.length < 6) return min6Msg;
    if (!RegExp(r'[A-Z]').hasMatch(value)) return upperMsg;
    if (!RegExp(r'[0-9]').hasMatch(value)) return digitMsg;
    if (!RegExp(r'[!@#\$&*~]').hasMatch(value)) return specialMsg;
    return null;
  }
}
