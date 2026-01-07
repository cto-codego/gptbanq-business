// ignore_for_file: camel_case_types, must_be_immutable

import 'package:gptbanqbusiness/utils/assets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Config/locale_cubit.dart';
import '../../translation/dynamic_translator.dart';
import '../../translation/dyn_text.dart';
import '../../utils/custom_style.dart';
import '../../utils/input_fields/custom_color.dart';
import '../buttons/custom_icon_button_widget.dart';
import '../custom_image_widget.dart';

class ConvertCurrencySelector extends StatefulWidget {
  final TextEditingController controller;
  final String label;

  /// Base (English) hint
  final String hint;

  final List currencies;
  final Function(String?)? onChanged;

  const ConvertCurrencySelector({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.currencies,
    required this.onChanged,
  });

  @override
  State<ConvertCurrencySelector> createState() => _ConvertCurrencySelectorState();
}

class _ConvertCurrencySelectorState extends State<ConvertCurrencySelector> {
  final FocusNode myFocusNode = FocusNode();

  bool isBorderHighlighted = false;
  String searchQuery = '';

  // ---- translated strings (for hintText) ----
  String _hintTr = '';
  String _searchHintTr = '';
  String? _lastLocaleTag;
  bool _loading = false;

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
      _loadHints(localeTag);
    }
  }

  Future<void> _loadHints(String localeTag) async {
    if (_loading) return;
    _loading = true;

    try {
      final translator = context.read<DynamicTranslator>();

      // optional: reduce first-time lag
      await translator.predownloadTargetModel(localeTag);

      final hintOut = await translator.translateTo(
        widget.hint,
        localeTag,
        detectSource: false,
        sourceBcp47: 'en',
      );

      final searchOut = await translator.translateTo(
        'Search Currency',
        localeTag,
        detectSource: false,
        sourceBcp47: 'en',
      );

      if (!mounted) return;
      setState(() {
        _hintTr = hintOut;
        _searchHintTr = searchOut;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _hintTr = widget.hint;
        _searchHintTr = 'Search Currency';
      });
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
        // Label for the input field
        Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 5),
          child: DynText(
            widget.label,
            style: GoogleFonts.inter(
              color: myFocusNode.hasFocus
                  ? CustomColor.primaryColor
                  : CustomColor.inputFieldTitleTextColor,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),

        // Main TextFormField that triggers the bottom sheet
        TextFormField(
          controller: widget.controller,
          focusNode: myFocusNode,
          readOnly: true,
          onTap: () => _showCurrencySelectionSheet(context),
          maxLines: 1,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          style: CustomStyle.loginInputTextStyle,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.all(16),
            hintText: hint, // ✅ dynamic
            hintStyle: CustomStyle.loginInputTextHintStyle,
            filled: true,
            fillColor: myFocusNode.hasFocus
                ? CustomColor.whiteColor
                : CustomColor.primaryInputHintColor,
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: isBorderHighlighted
                    ? CustomColor.primaryColor
                    : CustomColor.primaryInputHintBorderColor,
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
            suffixIcon: Padding(
              padding: const EdgeInsets.all(15.0),
              child: SvgPicture.asset(
                StaticAssets.chevronDown,
                colorFilter: const ColorFilter.mode(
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

  void _showCurrencySelectionSheet(BuildContext context) {
    final searchHint = _searchHintTr.isNotEmpty ? _searchHintTr : 'Search Currency';

    showModalBottomSheet(
      useSafeArea: true,
      context: context,
      isScrollControlled: true,
      backgroundColor: CustomColor.whiteColor,
      barrierColor: Colors.black.withValues(alpha:0.2),
      builder: (context) {
        return StatefulBuilder(
          builder: (buildContext, setState) {
            // Filtered currency list based on search query
            final filteredCurrencies = widget.currencies
                .where((currency) => currency.convertCurrencyList
                .toLowerCase()
                .contains(searchQuery.toLowerCase()))
                .toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.8,
              padding: EdgeInsets.only(
                top: 20,
                right: 16,
                left: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                children: [
                  _buildSheetHeader(context),
                  const SizedBox(height: 20),

                  // Search bar
                  _buildSearchField(setState, searchHint),
                  const SizedBox(height: 10),

                  // Currency list view
                  Expanded(
                    child: ListView.builder(
                      itemCount: filteredCurrencies.length,
                      itemBuilder: (context, index) {
                        return _buildCurrencyItem(filteredCurrencies[index]);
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

  // Header
  Row _buildSheetHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CustomIconButtonWidget(
          onTap: () => Navigator.pop(context),
          svgAssetPath: StaticAssets.closeBlack,
        ),
        DynText(
          'Select Currency',
          style: GoogleFonts.inter(
            color: CustomColor.primaryColor,
            fontSize: 17,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 20),
      ],
    );
  }

  // Search field
  TextField _buildSearchField(StateSetter setState, String hint) {
    return TextField(
      onChanged: (value) {
        setState(() => searchQuery = value);
      },
      decoration: InputDecoration(
        hintText: hint, // ✅ dynamic
        hintStyle: CustomStyle.loginInputTextHintStyle,
        filled: true,
        fillColor: CustomColor.primaryInputHintColor,
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(
            color: CustomColor.primaryInputHintBorderColor,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(
            color: CustomColor.primaryInputHintBorderColor,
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

  // Currency item
  Widget _buildCurrencyItem(currency) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        widget.controller.text = currency.convertCurrencyList;

        setState(() => isBorderHighlighted = true);

        if (widget.onChanged != null) {
          widget.onChanged!(currency.convertCurrencyList);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: CustomColor.primaryInputHintBorderColor,
              width: 1,
            ),
          ),
        ),
        child: Row(
          children: [
            Image.network(currency.flag ?? '', width: 24, height: 24),
            const SizedBox(width: 10),
            DynText(
              currency.convertCurrencyList,
              style: GoogleFonts.inter(
                color: CustomColor.black,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
