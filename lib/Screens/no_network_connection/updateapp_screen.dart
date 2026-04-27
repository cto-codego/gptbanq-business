import 'package:gptbanqbusiness/widgets/buttons/primary_button_widget.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:upgrader/upgrader.dart';

import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:gptbanqbusiness/utils/assets.dart';

class UpdateAppScreen extends StatefulWidget {
  const UpdateAppScreen({super.key});

  @override
  State<UpdateAppScreen> createState() => _UpdateAppScreenState();
}

class _UpdateAppScreenState extends State<UpdateAppScreen> {
  final Upgrader _upgrader = Upgrader(debugLogging: false);
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _initUpgrader();
  }

  Future<void> _initUpgrader() async {
    try {
      await _upgrader.initialize();
    } catch (_) {}
    if (!mounted) return;
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColor.dashboardBgColor,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _loading
                ? const SizedBox(
                    height: 56, width: 56, child: CircularProgressIndicator())
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Top illustration / logo area
                      Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                          image: DecorationImage(
                            image: AssetImage(StaticAssets.appIcon),
                            // put your app icon here
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Title
                      Text(
                        'Update required',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: CustomColor.black,
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Subtitle
                      Text(
                        'A newer version of the app is available. Please update to continue.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: CustomColor.inputFieldTitleTextColor,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Versions row (installed -> store)
                      if (_upgrader.currentInstalledVersion != null ||
                          _upgrader.currentAppStoreVersion != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE3E3E3)),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0x1A000000),
                                blurRadius: 6,
                                offset: const Offset(0, 2.5),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Installed',
                                        style: GoogleFonts.inter(
                                          fontSize: 12,
                                          color: CustomColor
                                              .inputFieldTitleTextColor,
                                        )),
                                    const SizedBox(height: 2),
                                    Text(
                                      _upgrader.currentInstalledVersion ?? '-',
                                      style: GoogleFonts.inter(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: CustomColor.black,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.arrow_forward_ios,
                                  size: 16, color: Color(0xFF9AA0A6)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text('Available',
                                        style: GoogleFonts.inter(
                                          fontSize: 12,
                                          color: CustomColor
                                              .inputFieldTitleTextColor,
                                        )),
                                    const SizedBox(height: 2),
                                    Text(
                                      _upgrader.currentAppStoreVersion ?? '-',
                                      style: GoogleFonts.inter(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: CustomColor.black,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 16),

                      // Release notes (optional)
                      if ((_upgrader.releaseNotes ?? '').isNotEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF6F9FC),
                            border: Border.all(color: const Color(0xFFE3E3E3)),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('What’s new',
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: CustomColor.black,
                                  )),
                              const SizedBox(height: 8),
                              Text(
                                _upgrader.releaseNotes!,
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: CustomColor.inputFieldTitleTextColor,
                                ),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 28),

                      // Update button
                      PrimaryButtonWidget(
                          onPressed: () async {
                            await _upgrader.sendUserToAppStore();
                          },
                          buttonText: "Update now"),

                      // const SizedBox(height: 8),

                      // // Store link fallback (visible if Upgrader couldn't resolve)
                      // if ((_upgrader.currentAppStoreListingURL ?? '').isEmpty)
                      //   TextButton(
                      //     onPressed: () {},
                      //     child: Text(
                      //       'Can’t open the store?',
                      //       style: GoogleFonts.inter(
                      //         fontSize: 13,
                      //         color: const Color(0xFF5C5C5C),
                      //         decoration: TextDecoration.underline,
                      //       ),
                      //     ),
                      //   ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
