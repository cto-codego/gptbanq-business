import 'package:gptbanqbusiness/utils/assets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../Models/base_model.dart';
import '../Models/country_info_model.dart';
import 'package:gptbanqbusiness/keys//User.dart';
import '../Config/locale_cubit.dart';
import '../translation/dynamic_translator.dart';
import '../translation/dyn_text.dart';
import '../utils/custom_style.dart';
import '../utils/input_fields/custom_color.dart';
import '../widgets/buttons/custom_icon_button_widget.dart';
import '../widgets/custom_image_widget.dart';

class CustomPhoneInputFieldWidget extends StatefulWidget {
  final TextEditingController controller;

  /// Base (English) label text
  final String label;

  /// Base (English) hint text
  final String hint;

  final Function(String)? onChange;
  final Function()? onTap;
  final bool readOnly;
  final Function(CountryInfoModel) onCountrySelected;
  final appRepo;

  const CustomPhoneInputFieldWidget({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    this.onChange,
    this.onTap,
    this.readOnly = false,
    required this.onCountrySelected,
    required this.appRepo,
  });

  @override
  State<CustomPhoneInputFieldWidget> createState() =>
      _CustomPhoneInputFieldWidgetState();
}

class _CustomPhoneInputFieldWidgetState
    extends State<CustomPhoneInputFieldWidget> {
  late CountryInfoModel _selectedCountry;
  final FocusNode _focusNode = FocusNode();

  bool _isCountryListLoaded = false;
  List<CountryInfoModel> _countryList = [];
  List<CountryInfoModel> filteredItems = [];
  final TextEditingController searchController = TextEditingController();

  // --- dynamic translations ---
  String _labelTr = '';
  String _hintTr = '';
  String _selectTitleTr = '';
  String _searchHintTr = '';
  String? _lastLocaleTag;
  bool _loadingTr = false;

  @override
  void initState() {
    super.initState();

    _selectedCountry = CountryInfoModel(
      countryCode: "+1",
      countryName: "United States",
      image: "path_to_default_image",
    );

    _loadCountries();

    _focusNode.addListener(() {
      setState(() {});
    });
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
        'Select Country',
        localeTag,
        detectSource: false,
        sourceBcp47: 'en',
      );

      final searchHintOut = await translator.translateTo(
        'Search Country',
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
        _selectTitleTr = 'Select Country';
        _searchHintTr = 'Search Country';
      });
    } finally {
      _loadingTr = false;
    }
  }

  Future<void> _loadCountries() async {
    await widget.appRepo.GetCountries();
    if (!mounted) return;

    setState(() {
      _countryList = BaseModel.availableCountriesList;
      filteredItems = _countryList;
      _isCountryListLoaded = true;

      if (_countryList.isNotEmpty) {
        _selectedCountry = _countryList.first;
        widget.onCountrySelected(_selectedCountry);
      }
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _showCountrySelector(BuildContext context) {
    final selectTitle =
    _selectTitleTr.isNotEmpty ? _selectTitleTr : 'Select Country';
    final searchHint =
    _searchHintTr.isNotEmpty ? _searchHintTr : 'Search Country';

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
          builder: (context, StateSetter setStater) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.9,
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
                        selectTitle,
                        style: GoogleFonts.inter(
                          color: CustomColor.primaryColor,
                          fontSize: 17,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                  ),
                  const SizedBox(height: 20),

                  TextField(
                    controller: searchController,
                    onChanged: (value) {
                      setStater(() {
                        filteredItems = value.isEmpty
                            ? _countryList
                            : _countryList
                            .where((item) => (item.countryName ?? '')
                            .toLowerCase()
                            .contains(value.toLowerCase()))
                            .toList();
                      });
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
                      border: OutlineInputBorder(
                        borderSide: BorderSide(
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
                  ),

                  const SizedBox(height: 10),

                  Expanded(
                    child: ListView.builder(
                      itemCount: filteredItems.length,
                      itemBuilder: (context, index) {
                        final country = filteredItems[index];
                        return InkWell(
                          onTap: () {
                            User.Phonecode = country.countryId!;
                            setState(() => _selectedCountry = country);
                            widget.onCountrySelected(_selectedCountry);
                            Navigator.pop(context);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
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
                            child: Row(
                              children: [
                                Image.network(
                                  country.image ?? '',
                                  height: 24,
                                  width: 32,
                                  errorBuilder: (_, __, ___) => const SizedBox(
                                    height: 24,
                                    width: 32,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: DynText(
                                    country.countryName ?? '',
                                    style: GoogleFonts.inter(
                                      color: CustomColor.black,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                DynText(
                                  "+${country.countryCode ?? ''}",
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

  @override
  Widget build(BuildContext context) {
    final label = _labelTr.isNotEmpty ? _labelTr : widget.label;
    final hint = _hintTr.isNotEmpty ? _hintTr : widget.hint;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DynText(
          label,
          style: CustomStyle.touchIdSubTitleTextStyle,
        ),
        const SizedBox(height: 8),

        TextFormField(
          controller: widget.controller,
          readOnly: widget.readOnly,
          onTap: widget.onTap,
          keyboardType: TextInputType.number,
          onChanged: widget.onChange,
          focusNode: _focusNode,
          decoration: InputDecoration(
            hintText: hint,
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
            border: OutlineInputBorder(
              borderSide: BorderSide(
                color: CustomColor.primaryInputHintBorderColor,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            prefixIcon: Container(
              padding: const EdgeInsets.only(left: 8),
              child: InkWell(
                onTap: () => _showCountrySelector(context),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.network(
                      _selectedCountry.image ?? '',
                      height: 23,
                      width: 28,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const SizedBox(
                          height: 23,
                          width: 28,
                          child: Center(
                            child: SizedBox(
                              height: 14,
                              width: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        );
                      },
                      errorBuilder: (_, __, ___) => Container(
                        height: 23,
                        width: 28,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Icon(Icons.flag, size: 16),
                      ),
                    ),
                    const SizedBox(width: 6),
                    DynText(
                      "+${_selectedCountry.countryCode ?? ''}",
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: CustomColor.black,
                      ),
                    ),
                    const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
                    Container(
                      width: 1.5,
                      margin: const EdgeInsets.only(right: 5),
                      color: CustomColor.primaryInputHintBorderColor,
                      height: 30,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
