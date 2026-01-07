import 'package:gptbanqbusiness/utils/validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';

import '../Config/locale_cubit.dart';
import '../translation/dynamic_translator.dart';
import '../translation/dyn_text.dart';
import '../utils/assets.dart';
import '../utils/custom_style.dart';
import '../utils/input_fields/custom_color.dart';
import '../widgets/buttons/custom_icon_button_widget.dart';

class InputSelectFunds extends StatefulWidget {
  final TextEditingController controller;

  /// Base (English) label text
  final String label;

  /// Base (English) hint text
  final String hint;

  /// Base (English) title text for modal header
  final String selectString;

  final List<String> listItems;
  final String? variable;

  const InputSelectFunds({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.listItems,
    required this.selectString,
    this.variable,
  });

  @override
  State<InputSelectFunds> createState() => _InputSelectFundsState();
}

class _InputSelectFundsState extends State<InputSelectFunds> {
  final FocusNode myFocusNode = FocusNode();
  bool showBorder = false;

  // --- dynamic translations ---
  String _labelTr = '';
  String _hintTr = '';
  String _selectTitleTr = '';
  String _searchHintTr = '';
  String? _lastLocaleTag;
  bool _loadingTr = false;

  // search
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    myFocusNode.addListener(() => setState(() {}));

    // keep border in sync with initial controller value
    showBorder = widget.controller.text.isNotEmpty;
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

      final selectTitleOut = await translator.translateTo(
        widget.selectString,
        localeTag,
        detectSource: false,
        sourceBcp47: 'en',
      );

      final searchHintOut = await translator.translateTo(
        'Search',
        localeTag,
        detectSource: false,
        sourceBcp47: 'en',
      );

      if (!mounted) return;
      setState(() {
        _labelTr = labelOut;
        _hintTr = hintOut;
        _selectTitleTr = selectTitleOut;
        _searchHintTr = searchHintOut;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _labelTr = widget.label;
        _hintTr = widget.hint;
        _selectTitleTr = widget.selectString;
        _searchHintTr = 'Search';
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
              color: myFocusNode.hasFocus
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
          readOnly: true,
          onTap: () => _openSheet(context),
          maxLines: 2,
          minLines: 1,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: (value) =>
              Validator.validateValues(value: value, context: context),
          onChanged: (v) {
            setState(() {
              showBorder = v.isNotEmpty;
            });
          },
          style: CustomStyle.loginInputTextStyle,
          decoration: InputDecoration(
            errorStyle: GoogleFonts.inter(color: CustomColor.errorColor),
            contentPadding: const EdgeInsets.all(16),
            hintText: hint,
            hintStyle: CustomStyle.loginInputTextHintStyle,
            filled: true,
            fillColor: myFocusNode.hasFocus
                ? CustomColor.whiteColor
                : CustomColor.primaryInputHintColor,
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: showBorder
                    ? CustomColor.primaryColor
                    : CustomColor.primaryInputHintBorderColor,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(11),
            ),
            errorBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                color: CustomColor.errorColor,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(11),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                color: CustomColor.errorColor,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(11),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: CustomColor.primaryColor,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(11),
            ),
            border: OutlineInputBorder(
              borderSide: BorderSide(
                color: CustomColor.primaryColor,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(11),
            ),
            disabledBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: CustomColor.primaryColor,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(11),
            ),
            suffixIcon: Padding(
              padding: const EdgeInsets.all(15.0),
              child: SvgPicture.asset(
                StaticAssets.chevronDown,
                colorFilter: ColorFilter.mode(
                  CustomColor.black,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  void _openSheet(BuildContext context) {
    _searchQuery = '';

    showModalBottomSheet(
      useSafeArea: true,
      context: context,
      isDismissible: true,
      enableDrag: true,
      isScrollControlled: true,
      backgroundColor: CustomColor.whiteColor,
      barrierColor: Colors.black.withValues(alpha:0.2),
      useRootNavigator: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setStateSheet) {
            final title = _selectTitleTr.isNotEmpty
                ? _selectTitleTr
                : widget.selectString;
            final searchHint =
                _searchHintTr.isNotEmpty ? _searchHintTr : 'Search';

            final filtered = _searchQuery.isEmpty
                ? widget.listItems
                : widget.listItems
                    .where((x) => x.toLowerCase().contains(_searchQuery))
                    .toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.7,
              padding: EdgeInsets.only(
                top: 20,
                right: 16,
                left: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomIconButtonWidget(
                        onTap: () => Navigator.pop(context),
                        svgAssetPath: StaticAssets.xClose,
                      ),
                      DynText(
                        title,
                        style: GoogleFonts.inter(
                          color: CustomColor.primaryColor,
                          fontSize: 17,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 25),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    onChanged: (v) {
                      setStateSheet(() => _searchQuery = v.toLowerCase());
                    },
                    decoration: InputDecoration(
                      hintText: searchHint,
                      hintStyle: CustomStyle.loginInputTextHintStyle,
                      filled: true,
                      fillColor: CustomColor.primaryInputHintColor,
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: CustomColor.primaryInputHintBorderColor,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: CustomColor.primaryInputHintBorderColor,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      suffixIcon: Padding(
                        padding: const EdgeInsets.all(14.0),
                        child: Icon(
                          Icons.search_rounded,
                          size: 18,
                          color: CustomColor.black.withValues(alpha:0.7),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (BuildContext context, int index) {
                        return InkWell(
                          onTap: () {
                            Navigator.pop(context);
                            widget.controller.text = filtered[index];
                            setState(() {
                              showBorder = true;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 20,
                            ),
                            decoration: const BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color:
                                      CustomColor.primaryInputHintBorderColor,
                                  width: 1,
                                ),
                              ),
                            ),
                            child: DynText(
                              filtered[index],
                              style: GoogleFonts.inter(
                                color: CustomColor.black,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
