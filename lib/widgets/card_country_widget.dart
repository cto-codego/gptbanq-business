import 'package:gptbanqbusiness/utils/user_data_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';

import '../Config/locale_cubit.dart';
import '../keys/User.dart';
import '../translation/dynamic_translator.dart';
import '../translation/dyn_text.dart';
import '../utils/assets.dart';
import '../utils/custom_style.dart';
import '../utils/input_fields/custom_color.dart';
import '../utils/validator.dart';
import '../widgets/buttons/custom_icon_button_widget.dart';
import '../widgets/custom_image_widget.dart';

class CardCountryWidget extends StatefulWidget {
  final TextEditingController controller;
  final String label, hint, selectString;
  final bool? nationality;
  final String? variable;
  final List listitems;

  const CardCountryWidget({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.listitems,
    required this.selectString,
    this.nationality,
    this.variable,
  });

  @override
  State<CardCountryWidget> createState() => _CardCountryWidgetState();
}

class _CardCountryWidgetState extends State<CardCountryWidget> {
  FocusNode myFocusNode = FocusNode();
  bool bordershoww = false;
  TextEditingController searchController = TextEditingController();
  List<dynamic> filteredItems = [];

  // --- dynamic text ---
  String _labelTr = '';
  String _hintTr = '';
  String _selectTr = '';
  String _searchCountryTr = '';
  String? _lastLocaleTag;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    filteredItems = widget.listitems; // Initialize with the full list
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
    if (_loading) return;
    _loading = true;

    try {
      final translator = context.read<DynamicTranslator>();
      await translator.predownloadTargetModel(localeTag);

      final out = await Future.wait<String>([
        translator.translateTo(
          widget.label,
          localeTag,
          detectSource: false,
          sourceBcp47: 'en',
        ),
        translator.translateTo(
          widget.hint,
          localeTag,
          detectSource: false,
          sourceBcp47: 'en',
        ),
        translator.translateTo(
          widget.selectString,
          localeTag,
          detectSource: false,
          sourceBcp47: 'en',
        ),
        translator.translateTo(
          "Search Country",
          localeTag,
          detectSource: false,
          sourceBcp47: 'en',
        ),
      ]);

      if (!mounted) return;
      setState(() {
        _labelTr = out[0];
        _hintTr = out[1];
        _selectTr = out[2];
        _searchCountryTr = out[3];
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _labelTr = widget.label;
        _hintTr = widget.hint;
        _selectTr = widget.selectString;
        _searchCountryTr = "Search Country";
      });
    } finally {
      _loading = false;
    }
  }

  void _filterList() {
    String query = searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        filteredItems = widget.listitems;
      } else {
        filteredItems = widget.listitems.where((item) {
          return item.itemDescription.toLowerCase().contains(query) ||
              item.countryCode.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  @override
  void dispose() {
    myFocusNode.dispose();
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = _labelTr.isNotEmpty ? _labelTr : widget.label;
    final hint = _hintTr.isNotEmpty ? _hintTr : widget.hint;
    final selectTitle = _selectTr.isNotEmpty ? _selectTr : widget.selectString;
    final searchHint =
    _searchCountryTr.isNotEmpty ? _searchCountryTr : "Search Country";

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
            setState(() {
              filteredItems = widget.listitems;
            });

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
                  builder: (buildContext, StateSetter setStater) {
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
                              const SizedBox(width: 20),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Search Input Field
                          TextField(
                            controller: searchController,
                            onChanged: (value) {
                              setStater(() {
                                if (value.isEmpty) {
                                  filteredItems = widget.listitems;
                                } else {
                                  filteredItems = widget.listitems
                                      .where((item) => item.itemDescription
                                      .toLowerCase()
                                      .contains(value.toLowerCase()))
                                      .toList();
                                }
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
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(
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
                                return InkWell(
                                  onTap: () {
                                    debugPrint(
                                        'Selected Country: ${filteredItems[index].itemDescription}');
                                    debugPrint(
                                        'Selected Country code: ${filteredItems[index].countryCode}');

                                    UserDataManager().userCountySave(
                                        filteredItems[index]
                                            .countryCode
                                            .toString());
                                    Navigator.pop(context);

                                    widget.controller.text =
                                        filteredItems[index].itemDescription;

                                    widget.nationality == true
                                        ? User.Country =
                                        filteredItems[index].countryCode
                                        : User.Reciving_country =
                                        filteredItems[index].countryCode;

                                    setState(() {
                                      bordershoww = true;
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
                                          color: CustomColor
                                              .primaryInputHintBorderColor,
                                          width: 1,
                                        ),
                                      ),
                                    ),
                                    child: DynText(
                                      filteredItems[index].itemDescription,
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
                          )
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
              v == '' ? bordershoww = false : bordershoww = true;
            });
            debugPrint('New Value: $v');
          },
          style: GoogleFonts.inter(
            fontSize: 12,
            height: 2,
            fontWeight: FontWeight.w500,
            color: const Color(0xff10245C),
          ),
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
                colorFilter: ColorFilter.mode(
                  CustomColor.black,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 15),
      ],
    );
  }
}
