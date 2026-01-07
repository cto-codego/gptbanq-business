import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../l10n/app_localizations.dart'; // <-- added
import '../../../translation/dyn_text.dart';
import '../../../utils/input_fields/custom_color.dart';

void showOrderDetailsBottomSheet(
    BuildContext context, {
      required String? model,
      required String? status,
      required String? totalMachine,
      required String? totalHashrateThS,
      required String? totalElectryCost,
      required String? totalPowerKw,
      required String? electricityCostPerKwh,
      required DateTime? nextEnergyCostDate,
      Color? statusColor,
    }) {
  final t = AppLocalizations.of(context)!; // <-- added

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => Container(
      height: MediaQuery.of(context).size.height * 0.5,
      decoration: BoxDecoration(
        color: CustomColor.scaffoldBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          // Header with model + status
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: CustomColor.hubContainerBgColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: CustomColor.dashboardProfileBorderColor),
            ),
            child: Row(
              children: [
                Expanded(
                  child: DynText(
                    (model?.isNotEmpty ?? false) ? model! : t.sheetDevice, // <-- localized
                    style: GoogleFonts.inter(
                      color: CustomColor.black,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if ((status?.isNotEmpty ?? false))
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor ?? Colors.grey,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: DynText(
                      status!,
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                // Specs Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: CustomColor.hubContainerBgColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: CustomColor.dashboardProfileBorderColor),
                  ),
                  child: Column(
                    children: [
                      _specRow(t.specTotalMachines, (totalMachine ?? "").trim()),
                      const SizedBox(height: 10),
                      _specRow(t.specTotalHashrateThs, (totalHashrateThS ?? "").trim()),
                      const SizedBox(height: 10),
                      _specRow(t.specTotalElectricityCostUsd, (totalElectryCost ?? "").trim()),
                      const SizedBox(height: 10),
                      _specRow(t.specTotalPowerKw, (totalPowerKw ?? "").trim()),
                      const SizedBox(height: 10),
                      _specRow(
                        t.specElectricityPerKwh,
                        (electricityCostPerKwh?.isNotEmpty ?? false)
                            ? "${electricityCostPerKwh!.trim()} USD"
                            : "--",
                      ),
                      const SizedBox(height: 10),
                      _specRow(
                        t.specNextEnergyCostDate,
                        nextEnergyCostDate != null
                            ? "${nextEnergyCostDate.year}-${nextEnergyCostDate.month.toString().padLeft(2, '0')}-${nextEnergyCostDate.day.toString().padLeft(2, '0')}"
                            : "--",
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
        ],
      ),
    ),
  );
}

Widget _specRow(String label, String value) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      DynText(
        label,
        style: GoogleFonts.inter(
          color: Colors.grey[600],
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
      Flexible(
        child: DynText(
          value.isEmpty ? "--" : value,
          textAlign: TextAlign.right,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.inter(
            color: CustomColor.black,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
  );
}
