// ignore_for_file: camel_case_types, must_be_immutable

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:gptbanqbusiness/utils/assets.dart';

import '../../Config/locale_cubit.dart';
import '../../Models/beneficiary/swift_send_money_user_model.dart';
import '../../translation/dynamic_translator.dart';
import '../../translation/dyn_text.dart';
import '../../utils/custom_style.dart';
import '../../utils/input_fields/custom_color.dart';
import '../buttons/custom_icon_button_widget.dart';
import '../custom_image_widget.dart';

class PurposeDropdownWidget extends StatefulWidget {
  final TextEditingController controller;
  final String label;

  /// Base (English) hint text
  final String hint;

  final List<Pc> dataLList;
  final Function(String?)? onChanged;

  const PurposeDropdownWidget({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.dataLList,
    required this.onChanged,
  });

  @override
  State<PurposeDropdownWidget> createState() => _PurposeDropdownWidgetState();
}

class _PurposeDropdownWidgetState extends State<PurposeDropdownWidget> {
  final FocusNode myFocusNode = FocusNode();
  bool isBorderHighlighted = false;
  String searchQuery = '';
  String? selectCode;
  String? itemDescription;

  // ---- translated strings for String-only widgets ----
  String _hintTr = '';
  String _sheetTitleTr = 'Purpose of Payment';
  String _searchHintTr = 'Search';
  String? _lastLocaleTag;
  bool _loadingTr = false;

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
      _loadTranslations(localeTag);
    }
  }

  Future<void> _loadTranslations(String localeTag) async {
    if (_loadingTr) return;
    _loadingTr = true;

    try {
      final translator = context.read<DynamicTranslator>();

      // optional: reduce first-time lag
      await translator.predownloadTargetModel(localeTag);

      final results = await Future.wait<String>([
        translator.translateTo(
          widget.hint,
          localeTag,
          detectSource: false,
          sourceBcp47: 'en',
        ),
        translator.translateTo(
          'Purpose of Payment',
          localeTag,
          detectSource: false,
          sourceBcp47: 'en',
        ),
        translator.translateTo(
          'Search',
          localeTag,
          detectSource: false,
          sourceBcp47: 'en',
        ),
      ]);

      if (!mounted) return;
      setState(() {
        _hintTr = results[0];
        _sheetTitleTr = results[1];
        _searchHintTr = results[2];
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _hintTr = widget.hint; // fallback
      });
    } finally {
      _loadingTr = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final hint = _hintTr.isNotEmpty ? _hintTr : widget.hint;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label for the input field (DynText already handles dynamic translation)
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
            hintText: hint,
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
              borderSide:  BorderSide(
                color: CustomColor.primaryColor,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(11),
            ),
            suffixIcon: Padding(
              padding: const EdgeInsets.all(15.0),
              child: SvgPicture.asset(
                StaticAssets.chevronDown,
                colorFilter:
                const ColorFilter.mode(CustomColor.black, BlendMode.srcIn),
              ),
            ),
          ),
        ),

        const SizedBox(height: 10),
      ],
    );
  }

  void _showCurrencySelectionSheet(BuildContext context) {
    showModalBottomSheet(
      useSafeArea: true,
      context: context,
      isScrollControlled: true,
      backgroundColor: CustomColor.whiteColor,
      barrierColor: Colors.black.withValues(alpha:0.2),
      builder: (context) {
        return StatefulBuilder(
          builder: (buildContext, setState) {
            final filteredCurrencies = widget.dataLList
                .where((p) =>
                (p.paymentDescription ?? '')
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
                  _buildSearchField(setState),
                  const SizedBox(height: 10),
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

  Row _buildSheetHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CustomIconButtonWidget(
          onTap: () => Navigator.pop(context),
          svgAssetPath: StaticAssets.closeBlack,
        ),
        DynText(
          _sheetTitleTr,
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

  TextField _buildSearchField(StateSetter setState) {
    return TextField(
      onChanged: (value) {
        setState(() => searchQuery = value);
      },
      decoration: InputDecoration(
        hintText: _searchHintTr,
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

  Widget _buildCurrencyItem(Pc dataList) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        widget.controller.text = dataList.paymentDescription ?? '';
        itemDescription = dataList.paymentDescription;
        selectCode = dataList.paymentCode;

        debugPrint(dataList.paymentCode);
        setState(() => isBorderHighlighted = true);

        if (widget.onChanged != null) {
          widget.onChanged!(dataList.paymentCode);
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
            Expanded(
              child: DynText(
                dataList.paymentDescription ?? '',
                style: GoogleFonts.inter(
                  color: CustomColor.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
