import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../translation/dyn_text.dart';
import 'custom_color.dart';

class OptionSelectorWidget extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final List<String> listItems; // fixed internal values
  final Map<String, String>? localizedLabels;
  // key = value from listItems, value = localized text

  final Color selectedColor;
  final Color unselectedColor;

  OptionSelectorWidget({
    super.key,
    required this.controller,
    required this.label,
    required this.listItems,
    this.localizedLabels, // pass translations
    Color? selectedColor,
    this.unselectedColor = const Color(0xffF4F6F8),
  }) : selectedColor = selectedColor ?? CustomColor.primaryColor;

  @override
  State<OptionSelectorWidget> createState() => _OptionSelectorWidgetState();
}

class _OptionSelectorWidgetState extends State<OptionSelectorWidget> {
  String? selectedValue;

  @override
  void initState() {
    super.initState();
    if (widget.listItems.isNotEmpty) {
      selectedValue = widget.listItems.first;
      widget.controller.text = selectedValue!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Localized label for title
        Padding(
          padding: const EdgeInsets.only(top: 15, bottom: 5),
          child: DynText(
            widget.label, // already dynamic if passed from l10n
            style: GoogleFonts.inter(
              fontSize: 14,
              color: CustomColor.primaryColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),

        Row(
          children: widget.listItems.map((String value) {
            // Show localized text if available, otherwise raw value
            final displayText =
                widget.localizedLabels?[value] ?? value;

            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    selectedValue = value;
                    widget.controller.text = selectedValue!;
                  });
                },
                child: Container(
                  alignment: Alignment.center,
                  padding:
                  const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                  margin: const EdgeInsets.only(right: 5),
                  decoration: BoxDecoration(
                    color: selectedValue == value
                        ? widget.selectedColor
                        : widget.unselectedColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: selectedValue == value
                          ? widget.selectedColor
                          : const Color(0xffE3E3E3),
                      width: 1,
                    ),
                  ),
                  child: DynText(
                    displayText, // localized label
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: selectedValue == value
                          ? Colors.white
                          : CustomColor.inputFieldTitleTextColor,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}
