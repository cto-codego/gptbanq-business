import 'package:gptbanqbusiness/utils/assets.dart';
import 'package:gptbanqbusiness/widgets/custom_image_widget.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../translation/dyn_text.dart';
import '../../utils/input_fields/custom_color.dart';

class BeneficiaryWidget extends StatelessWidget {
  final String uniqueId;
  final String? image;
  final String beneficiaryName;
  final String reasonPayment;
  final String created;
  final String amount;

  /// ⚠️ RAW backend status (DO NOT TRANSLATE FOR LOGIC)
  final String status;

  final String type;
  final VoidCallback onTap;

  const BeneficiaryWidget({
    super.key,
    required this.uniqueId,
    this.image,
    required this.beneficiaryName,
    required this.reasonPayment,
    required this.created,
    required this.amount,
    required this.status,
    required this.type,
    required this.onTap,
  });

  bool get _isCompleted => status.toLowerCase() == 'completed';

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        margin: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: CustomColor.whiteColor,
          boxShadow: const [
            BoxShadow(
              color: Color(0x1F000000),
              offset: Offset(0, 2),
              blurRadius: 8,
              spreadRadius: -4,
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Container(
                    height: 49,
                    width: 49,
                    decoration: const BoxDecoration(
                      color: Color(0x1A10245D),
                      shape: BoxShape.circle,
                    ),
                    child: image == null || image!.isEmpty
                        ? CustomImageWidget(
                      imagePath: StaticAssets.transactionIcon,
                      imageType: 'svg',
                      height: 24,
                    )
                        : CircleAvatar(
                      backgroundImage: NetworkImage(image!),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (beneficiaryName.isNotEmpty)
                          DynText(
                            beneficiaryName,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: CustomColor.black,
                            ),
                          ),
                        if (reasonPayment.isNotEmpty)
                          DynText(
                            reasonPayment,
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.w400,
                              color: CustomColor.black,
                            ),
                          ),
                        DynText(
                          created,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xff7F7373),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                DynText(
                  amount,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: type == 'debit'
                        ? CustomColor.errorColor
                        : CustomColor.primaryColor,
                  ),
                ),
                /// ✅ Translated for UI
                /// ✅ Raw value used for logic
                DynText(
                  status,
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    color: _isCompleted
                        ? CustomColor.green
                        : CustomColor.warning,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
