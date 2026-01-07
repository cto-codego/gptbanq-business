// ignore_for_file: camel_case_types, must_be_immutable

import 'package:gptbanqbusiness/keys//User.dart';
import 'package:gptbanqbusiness/utils/assets.dart';
import 'package:gptbanqbusiness/utils/validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

import '../Config/locale_cubit.dart';
import '../Models/base_model.dart';
import '../Models/country_info_model.dart';
import '../translation/dynamic_translator.dart';
import '../translation/dyn_text.dart';
import '../utils/custom_style.dart';
import '../utils/input_fields/custom_color.dart';
import '../widgets/buttons/custom_icon_button_widget.dart';
import '../widgets/custom_image_widget.dart';

class InputSelect extends StatefulWidget {
  final TextEditingController controller;
  final String label, hint, selectString;
  bool? nationality = true;
  final String? variable;
  final String? countryNameValue;
  final List listitems;
  final Function(String)? onChange;
  final bool readOnly;
  final Function(CountryInfoModel) onCountrySelected;
  final appRepo;

  InputSelect({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.listitems,
    required this.selectString,
    this.nationality,
    this.variable,
    this.readOnly = false,
    required this.onCountrySelected,
    required this.appRepo,
    this.onChange,
    this.countryNameValue,
  });

  @override
  State<InputSelect> createState() => _InputSelectState();
}

class _InputSelectState extends State<InputSelect> {
  late CountryInfoModel _selectedCountry;
  FocusNode myFocusNode = FocusNode();
  bool bordershoww = false;
  bool _isCountryListLoaded = false;
  TextEditingController searchController = TextEditingController();
  List<CountryInfoModel> _countryList = [];
  List<CountryInfoModel> filteredItems = [];

  // --- dynamic translations ---
  String _labelTr = '';
  String _hintTr = '';
  String _selectTitleTr = ''; // for "Select Country" header
  String _searchHintTr = ''; // for "Search Country"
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
    myFocusNode.addListener(() {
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

      // fixed strings inside this widget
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
    setState(() {
      _countryList = BaseModel.availableCountriesList;
      filteredItems = _countryList;
      _isCountryListLoaded = true;
      if (_countryList.isNotEmpty && widget.controller.text.isEmpty) {
        _selectedCountry = _countryList.first;
        widget.controller.text = _selectedCountry.countryName!;
        widget.onCountrySelected(_selectedCountry);
      }

    });
  }

  @override
  void dispose() {
    searchController.dispose();
    myFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = _labelTr.isNotEmpty ? _labelTr : widget.label;
    final hint = _hintTr.isNotEmpty ? _hintTr : widget.hint;
    final selectTitle =
        _selectTitleTr.isNotEmpty ? _selectTitleTr : 'Select Country';
    final searchHint =
        _searchHintTr.isNotEmpty ? _searchHintTr : 'Search Country';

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
          onTap: () {
            showModalBottomSheet(
              useSafeArea: true,
              context: context,
              isDismissible: true,
              enableDrag: true,
              isScrollControlled: true,
              backgroundColor: CustomColor.whiteColor,
              barrierColor: Colors.black.withValues(alpha: 0.2),
              useRootNavigator: true,
              builder: (context) {
                return StatefulBuilder(
                  builder: (buildContext, StateSetter setStater) {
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
                                onTap: () {
                                  Navigator.pop(context);
                                },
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
                                        .where((item) => item.countryName!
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
                                  color:
                                      CustomColor.primaryInputHintBorderColor,
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              errorBorder: OutlineInputBorder(
                                borderSide: const BorderSide(
                                  color: CustomColor.errorColor,
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              focusedErrorBorder: OutlineInputBorder(
                                borderSide: const BorderSide(
                                  color: CustomColor.errorColor,
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: const BorderSide(
                                  color:
                                      CustomColor.primaryInputHintBorderColor,
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              border: OutlineInputBorder(
                                borderSide: const BorderSide(
                                  color:
                                      CustomColor.primaryInputHintBorderColor,
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              disabledBorder: OutlineInputBorder(
                                borderSide: const BorderSide(
                                  color:
                                      CustomColor.primaryInputHintBorderColor,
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
                              itemBuilder: (BuildContext context, int index) {
                                CountryInfoModel country = filteredItems[index];
                                return InkWell(
                                  onTap: () {
                                    Navigator.pop(context);
                                    widget.controller.text =
                                        country.countryName!;

                                    widget.nationality == true
                                        ? User.Nationality = country.countryId
                                        : User.Country = country.countryId;

                                    // assign to User static fields as before
                                    if (widget.nationality == true) {
                                      User.Nationality = country.countryId;
                                    } else {
                                      User.Country = country.countryId;
                                    }
                                    User.CountryNameValue =
                                        country.phoneNameCode;
                                    User.Reciving_country = country.countryId;

                                    widget.onCountrySelected(country); // ✅ IMPORTANT


                                    print(User.Country);
                                    print(User.Nationality);
                                    print(User.CountryNameValue);
                                    print(User.Reciving_country);

                                    setState(() {
                                      bordershoww = true;
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 20,
                                    ),
                                    decoration: const BoxDecoration(
                                      border: Border(
                                        bottom: BorderSide(
                                          color: CustomColor
                                              .primaryInputHintBorderColor,
                                          width: 1,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(right: 8),
                                          child: Image.network(
                                            filteredItems[index].image!,
                                            height: 24,
                                            width: 36,
                                          ),
                                        ),
                                        DynText(
                                          filteredItems[index].countryName!,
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
          },
          maxLines: 2,
          minLines: 1,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: (value) {
            return Validator.validateValues(
              context: context,
              value: value,
            );
          },
          onChanged: (v) {
            setState(() {
              v.isNotEmpty ? bordershoww = true : bordershoww = false;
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
                color: bordershoww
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
            enabled: true,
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
}
