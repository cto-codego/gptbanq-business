import 'package:gptbanqbusiness/utils/validator.dart';
import 'package:dropdown_textfield/dropdown_textfield.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Config/locale_cubit.dart';
import '../../translation/dynamic_translator.dart';
import '../../translation/dyn_text.dart';
import '../../utils/custom_style.dart';
import '../../utils/input_fields/custom_color.dart';

class DefaultDropDownFieldWithTitleWidget extends StatefulWidget {
  final SingleValueDropDownController controller;
  final String title;

  /// Base (English) hint
  final String hint;

  final Function(DropDownValueModel?)? onChanged;
  final List<DropDownValueModel> dropDownList;
  final int dropDownItemCount;
  final bool showBorder;
  final BorderRadius borderRadius;

  const DefaultDropDownFieldWithTitleWidget({
    super.key,
    required this.controller,
    required this.title,
    required this.hint,
    required this.dropDownList,
    required this.dropDownItemCount,
    this.onChanged,
    this.showBorder = false,
    this.borderRadius = const BorderRadius.all(Radius.circular(11)),
  });

  @override
  State<DefaultDropDownFieldWithTitleWidget> createState() =>
      _DefaultDropDownFieldWithTitleWidgetState();
}

class _DefaultDropDownFieldWithTitleWidgetState
    extends State<DefaultDropDownFieldWithTitleWidget> {
  final ValueNotifier<Color> titleColorNotifier =
      ValueNotifier<Color>(CustomColor.inputFieldTitleTextColor);

  // ---- translated hint ----
  String _hintTr = '';
  String? _lastLocaleTag;
  bool _loading = false;

  @override
  void initState() {
    super.initState();

    widget.controller.addListener(() {
      setState(() {
        widget.controller.dropDownValue != null
            ? titleColorNotifier.value = CustomColor.primaryColor
            : titleColorNotifier.value = CustomColor.inputFieldTitleTextColor;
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

      // optional: reduce first-time lag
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
      _loading = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final hint = _hintTr.isNotEmpty ? _hintTr : widget.hint;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 5),
          child: ValueListenableBuilder(
            valueListenable: titleColorNotifier,
            builder: (context, Color titleColor, child) {
              return DynText(
                widget.title,
                style: GoogleFonts.inter(
                  color: titleColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              );
            },
          ),
        ),
        DropDownTextField(
          controller: widget.controller,
          readOnly: true,
          clearOption: false,
          validator: (value) {
            return Validator.validateValues(
              value: value,
              context: context,
            );
          },
          dropDownIconProperty: IconProperty(
            icon: Icons.keyboard_arrow_down_outlined,
            color: CustomColor.black,
          ),
          textFieldDecoration: InputDecoration(
            contentPadding: const EdgeInsets.all(16),
            hintText: hint,
            // ✅ dynamic
            hintStyle: CustomStyle.loginInputTextHintStyle,
            filled: true,
            fillColor: CustomColor.whiteColor,
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: widget.showBorder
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
          ),
          textStyle: CustomStyle.loginInputTextStyle,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          dropDownList: widget.dropDownList,
          dropDownItemCount: widget.dropDownItemCount,
          onChanged: (val) {
            if (widget.onChanged != null) {
              widget.onChanged!(val);
            }
          },
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}
