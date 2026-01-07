import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:gptbanqbusiness/Config/locale_cubit.dart';
import '../../translation/dynamic_translator.dart';
import '../../translation/dyn_text.dart';
import '../../utils/input_fields/custom_color.dart';
import '../../utils/validator.dart';

class AmountInputField extends StatefulWidget {
  final TextEditingController controller;

  /// Base (English) strings
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? suffixSymbol;
  final String hintText;
  final String label;

  final double minAmount;

  /// If you pass a currency code/name like "EUR" it can be translated.
  /// If you pass a symbol like "€", translation is not needed (we keep it).
  final String currencySymbol;

  final bool autofocus;
  final bool readOnly;
  final void Function(String)? onChanged;

  const AmountInputField({
    super.key,
    required this.controller,
    this.hintText = 'Amount',
    this.minAmount = 10.0,
    this.label = 'Transfer Amount',
    this.currencySymbol = '€',
    this.autofocus = false,
    this.readOnly = false,
    this.onChanged,
    this.suffixSymbol = "",
    this.suffixIcon,
    this.prefixIcon,
  });

  @override
  State<AmountInputField> createState() => _AmountInputFieldState();
}

class _AmountInputFieldState extends State<AmountInputField> {
  // translated/cached strings
  String _hintTr = '';
  final Map<String, String> _errCache = {}; // locale|msg -> translated
  String? _lastLocaleTag;
  bool _loading = false;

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
    if (_loading) return;
    _loading = true;

    try {
      final translator = context.read<DynamicTranslator>();

      // optional: reduce first-lag
      await translator.predownloadTargetModel(localeTag);

      final out = await translator.translateTo(
        widget.hintText,
        localeTag,
        detectSource: false,
        sourceBcp47: 'en',
      );

      if (!mounted) return;
      setState(() => _hintTr = out);
    } catch (_) {
      if (!mounted) return;
      setState(() => _hintTr = widget.hintText);
    } finally {
      _loading = false;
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
  Widget build(BuildContext context) {
    final localeTag = context.watch<LocaleCubit>().state.toLanguageTag();
    final hintText = _hintTr.isNotEmpty ? _hintTr : widget.hintText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 5),
          child: DynText(
            widget.label,
            style: GoogleFonts.inter(
              color: CustomColor.black,
              fontWeight: FontWeight.w600,
              fontSize: 23,
            ),
          ),
        ),

        // ✅ Async validator wrapper to translate Validator output
        _TranslatedValidatorField(
          controller: widget.controller,
          readOnly: widget.readOnly,
          autofocus: widget.autofocus,
          onChanged: widget.onChanged,
          style: GoogleFonts.inter(
            fontSize: 40,
            fontWeight: FontWeight.w500,
            color: CustomColor.black,
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decorationBuilder: (errorText) {
            return InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 1),
              prefixIcon: widget.prefixIcon,
              suffix: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  widget.suffixSymbol!,
                  style: GoogleFonts.inter(
                    fontSize: 32,
                    fontWeight: FontWeight.w500,
                    color: CustomColor.black,
                  ),
                ),
              ),
              suffixIcon: widget.suffixIcon,
              prefix: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  widget.currencySymbol,
                  style: GoogleFonts.inter(
                    fontSize: 32,
                    fontWeight: FontWeight.w500,
                    color: CustomColor.black,
                  ),
                ),
              ),
              errorText: errorText,
              errorStyle: GoogleFonts.inter(color: CustomColor.errorColor),
              hintText: hintText,
              hintStyle: GoogleFonts.inter(
                fontSize: 32,
                fontWeight: FontWeight.w500,
                color: CustomColor.primaryTextHintColor,
              ),
              enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide(
                  color: CustomColor.primaryInputHintBorderColor,
                  width: 1,
                ),
              ),
              errorBorder: const UnderlineInputBorder(
                borderSide: BorderSide(
                  color: CustomColor.errorColor,
                  width: 1,
                ),
              ),
              focusedErrorBorder: const UnderlineInputBorder(
                borderSide: BorderSide(
                  color: CustomColor.errorColor,
                  width: 1,
                ),
              ),
              focusedBorder:  UnderlineInputBorder(
                borderSide: BorderSide(
                  color: CustomColor.primaryColor,
                  width: 1,
                ),
              ),
              border: const UnderlineInputBorder(
                borderSide: BorderSide(
                  color: CustomColor.primaryInputHintBorderColor,
                  width: 1,
                ),
              ),
              disabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide(
                  color: CustomColor.primaryInputHintBorderColor,
                  width: 1,
                ),
              ),
              enabled: true,
            );
          },
          validatorAsync: (value) async {
            final baseMsg = Validator.validateValues(
              context: context,
              value: value,
              isAmount: true,
              minAmount: widget.minAmount,
            );

            if (baseMsg == null || baseMsg.isEmpty) return null;
            return await _translateError(baseMsg, localeTag);
          },
        ),
      ],
    );
  }
}

/// Async validator helper (so we can translate validator messages with MLKit)
class _TranslatedValidatorField extends StatefulWidget {
  final TextEditingController controller;
  final bool readOnly;
  final bool autofocus;
  final void Function(String)? onChanged;
  final TextStyle style;
  final TextInputType keyboardType;

  final InputDecoration Function(String? errorText) decorationBuilder;
  final Future<String?> Function(String? value) validatorAsync;

  const _TranslatedValidatorField({
    required this.controller,
    required this.readOnly,
    required this.autofocus,
    required this.onChanged,
    required this.style,
    required this.keyboardType,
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
    if (current != _seq) return; // ignore stale results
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
      readOnly: widget.readOnly,
      obscureText: false,
      autofocus: widget.autofocus,
      keyboardType: widget.keyboardType,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: widget.decorationBuilder(_errorText),
      style: widget.style,
      onChanged: (v) {
        widget.onChanged?.call(v);
        _runValidation();
      },
      validator: (_) => null, // handled by async validator
    );
  }
}
