// ignore_for_file: camel_case_types, must_be_immutable

import 'package:gptbanqbusiness/Models/beneficiary/swift_add_beneficiary_model.dart';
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

class BeneficiaryCountrySelector extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final List<Country> countries;
  final Function(String?)? onCurrencySelected;

  const BeneficiaryCountrySelector({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.countries,
    required this.onCurrencySelected,
  });

  @override
  State<BeneficiaryCountrySelector> createState() =>
      _BeneficiaryCountrySelectorState();
}

class _BeneficiaryCountrySelectorState
    extends State<BeneficiaryCountrySelector> {
  final FocusNode myFocusNode = FocusNode();
  bool isBorderHighlighted = false;
  String searchQuery = '';
  String? selectedFlag;
  String? countryName;

  // ---- dynamic translations (ML Kit) ----
  String _hintTr = '';
  String _sheetTitleTr = '';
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
      _loadStrings(localeTag);
    }
  }

  Future<void> _loadStrings(String localeTag) async {
    if (_loading) return;
    _loading = true;

    // ✅ if English -> no need to translate
    if (localeTag.toLowerCase().startsWith('en')) {
      if (!mounted) return;
      setState(() {
        _hintTr = widget.hint;
        _sheetTitleTr = 'Select Country';
        _searchHintTr = 'Search Country';
      });
      _loading = false;
      return;
    }

    try {
      final translator = context.read<DynamicTranslator>();

      await translator.predownloadTargetModel(localeTag);

      final results = await translator.translateListTo(
        [
          widget.hint,
          'Select Country',
          'Search Country',
        ],
        localeTag,
        detectSource: false,
        sourceBcp47: 'en',
      );

      if (!mounted) return;
      setState(() {
        _hintTr = results[0];
        _sheetTitleTr = results[1];
        _searchHintTr = results[2];
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _hintTr = widget.hint;
        _sheetTitleTr = 'Select Country';
        _searchHintTr = 'Search Country';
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
    final hint = _hintTr.isNotEmpty ? _hintTr : widget.hint;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
              borderSide: BorderSide(
                color: CustomColor.primaryColor,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(11),
            ),
            prefixIcon: selectedFlag != null
                ? Padding(
              padding: const EdgeInsets.all(8.0),
              child: Image.network(
                selectedFlag!,
                width: 24,
                height: 24,
                errorBuilder: (context, exception, stackTrace) {
                  return const Icon(Icons.flag);
                },
              ),
            )
                : null,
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
    showModalBottomSheet(
      useSafeArea: true,
      context: context,
      isScrollControlled: true,
      backgroundColor: CustomColor.whiteColor,
      barrierColor: Colors.black.withValues(alpha:0.2),
      builder: (context) {
        return StatefulBuilder(
          builder: (buildContext, setState) {
            final filteredCurrencies = widget.countries
                .where((country) => (country.name ?? '')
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
    final title = _sheetTitleTr.isNotEmpty ? _sheetTitleTr : 'Select Country';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CustomIconButtonWidget(
          onTap: () => Navigator.pop(context),
          svgAssetPath: StaticAssets.closeBlack,
        ),
        DynText(
          title,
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
    final hint = _searchHintTr.isNotEmpty ? _searchHintTr : 'Search Country';

    return TextField(
      onChanged: (value) {
        setState(() => searchQuery = value);
      },
      decoration: InputDecoration(
        hintText: hint,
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

  Widget _buildCurrencyItem(Country country) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        widget.controller.text = country.name ?? '';
        selectedFlag = country.flag;
        countryName = country.name;

        debugPrint(country.code);

        setState(() {
          isBorderHighlighted = true;
        });

        if (widget.onCurrencySelected != null) {
          widget.onCurrencySelected!(country.code);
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
            Image.network(
              country.flag ?? '',
              width: 24,
              height: 24,
              errorBuilder: (context, exception, stackTrace) {
                return const Icon(Icons.info, size: 24);
              },
            ),
            const SizedBox(width: 10),
            Expanded(
              child: DynText(
                country.name ?? '',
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
