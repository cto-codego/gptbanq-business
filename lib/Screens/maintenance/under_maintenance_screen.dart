import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:gptbanqbusiness/utils/user_data_manager.dart';

class UnderMaintenanceScreen extends StatelessWidget {
  const UnderMaintenanceScreen({super.key});

  Future<Map<String, String>> _load() async {
    final title = await UserDataManager().getStatusTitle();
    final msg = await UserDataManager().getStatusMessage();
    return {
      'title': title.isNotEmpty ? title : 'App is under maintenance',
      'msg': msg.isNotEmpty
          ? msg
          : "We're working hard to improve the user experience. Stay tuned!"
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColor.dashboardBgColor,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FutureBuilder<Map<String, String>>(
              future: _load(),
              builder: (context, snap) {
                final title = snap.data?['title'] ?? 'App is under maintenance';
                final desc = snap.data?['msg'] ??
                    "We're working hard to improve the user experience. Stay tuned!";

                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.build_circle,
                        size: 90, color: Colors.amber.shade600),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: CustomColor.black,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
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
