import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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
  showModalBottomSheet(
                          useSafeArea: true,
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
          // Header with model, status, close button
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            margin: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: CustomColor.hubContainerBgColor,
              borderRadius: BorderRadius.circular(12),
              border:
                  Border.all(color: CustomColor.dashboardProfileBorderColor),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    (model?.isNotEmpty ?? false) ? model! : "Device",
                    style: GoogleFonts.inter(
                      color: CustomColor.black,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if ((status?.isNotEmpty ?? false))
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor ?? Colors.grey,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: CustomColor.hubContainerBgColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: CustomColor.dashboardProfileBorderColor),
                  ),
                  child: Column(
                    children: [
                      _specRow("Total Machines", (totalMachine ?? "").trim()),
                      const SizedBox(height: 10),
                      _specRow("Total Hashrate (TH/s)",
                          (totalHashrateThS ?? "").trim()),
                      const SizedBox(height: 10),
                      _specRow("Total Electricity Cost (USD)",
                          (totalElectryCost ?? "").trim()),
                      const SizedBox(height: 10),
                      _specRow("Total Power (kW)", (totalPowerKw ?? "").trim()),
                      const SizedBox(height: 10),
                      _specRow(
                        "Electricity (per kWh)",
                        (electricityCostPerKwh?.isNotEmpty ?? false)
                            ? "${electricityCostPerKwh!.trim()} USD"
                            : "--",
                      ),
                      const SizedBox(height: 10),
                      _specRow(
                        "Next Energy Cost Date",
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
      Text(
        label,
        style: GoogleFonts.inter(
          color: Colors.grey[600],
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
      Flexible(
        child: Text(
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
