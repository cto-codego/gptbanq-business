import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:gptbanqbusiness/utils/user_data_manager.dart';

import '../../l10n/app_localizations.dart';
import '../../translation/dyn_text.dart';

class UnderMaintenanceScreen extends StatelessWidget {
  const UnderMaintenanceScreen({super.key});

  Future<Map<String, String>> _load(BuildContext context) async {
    final t = AppLocalizations.of(context)!;
    final title = await UserDataManager().getStatusTitle();
    final msg = await UserDataManager().getStatusMessage();
    return {
      'title': title.isNotEmpty ? title : t.maintenanceTitle,
      'msg': msg.isNotEmpty ? msg : t.maintenanceMessage,
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: CustomColor.dashboardBgColor,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FutureBuilder<Map<String, String>>(
              future: _load(context),
              builder: (context, snap) {
                final title =
                    snap.data?['title'] ?? t.maintenanceTitle; // localized
                final desc =
                    snap.data?['msg'] ?? t.maintenanceMessage; // localized

                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.build_circle,
                        size: 90, color: Colors.amber.shade600),
                    const SizedBox(height: 12),
                    DynText(
                      title,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: CustomColor.black,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DynText(
                      desc,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: CustomColor.inputFieldTitleTextColor,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
