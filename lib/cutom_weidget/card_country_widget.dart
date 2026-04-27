import 'package:gptbanqbusiness/utils/user_data_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constant_string/User.dart';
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

  @override
  void initState() {
    super.initState();
    // myFocusNode.addListener(() {
    //   setState(() {});
    // });
    filteredItems = widget.listitems; // Initialize with the full list
    // searchController.addListener(_filterList); // Listen to changes in the search field
  }

  void _filterList() {
    String query = searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        filteredItems = widget.listitems; // Show all items when search is empty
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
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 5),
          child: Text(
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
          onTap: () {
            setState(() {
              filteredItems = widget.listitems; // Reset the list when modal opens
            });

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
                              Text(
                                widget.selectString,
                                style: GoogleFonts.inter(
                                  color: CustomColor.primaryColor,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(
                                width: 20,
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          // Search Input Field
                          TextField(
                            controller: searchController,
                            onChanged: (value) {
                              // Dynamically filter the list
                              setStater(() {
                                if (value.isEmpty) {
                                  filteredItems = widget.listitems; // Reset list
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
                              hintText: "Search Country",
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

                                    UserDataManager().userCountySave(filteredItems[index].countryCode.toString());
                                    Navigator.pop(context);

                                    widget.controller.text =
                                        filteredItems[index].itemDescription;

                                    widget.nationality == true
                                        ? User.Country = filteredItems[index].countryCode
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
                                    child: Text(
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
              value: value,
            );
          },
          onChanged: (v) {
            setState(() {
              v == '' ? bordershoww = false : bordershoww = true;
            });
            debugPrint('New Value: $v');
          },
          style: const TextStyle(
            fontFamily: 'pop',
            fontSize: 12,
            height: 2,
            fontWeight: FontWeight.w500,
            color: Color(0xff10245C),
          ),
          decoration: InputDecoration(
            errorStyle: TextStyle(color: CustomColor.errorColor),
            contentPadding: const EdgeInsets.all(16),
            hintText: widget.hint,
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
        const SizedBox(
          height: 15,
        ),
      ],
    );
  }
}


