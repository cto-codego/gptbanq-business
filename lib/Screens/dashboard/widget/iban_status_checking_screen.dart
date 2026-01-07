import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../l10n/app_localizations.dart';
import '../../../translation/dyn_text.dart';
import '../../../utils/input_fields/custom_color.dart';
import '../../../widgets/buttons/primary_button_widget.dart';
import '../../../widgets/main_logo_widget.dart';
import '../../Profile_screen/bloc/profile_bloc.dart';

class IbanStatusCheckingScreen extends StatelessWidget {
  IbanStatusCheckingScreen({super.key});

  final ProfileBloc _profileBloc = ProfileBloc();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!; // ✅ add localization reference

    return Scaffold(
      backgroundColor: CustomColor.dashboardBgColor,
      body: BlocListener<ProfileBloc, ProfileState>(
        bloc: _profileBloc,
        listener: (context, state) {
          if (state.logoutModel?.status == 1) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/',
                  (route) => false,
            );
          }
        },
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  MainLogoWidget(
                    width: double.maxFinite,
                  ),
                  const SizedBox(
                    height: 42,
                  ),
                  Container(
                      alignment: Alignment.center,
                      child: Image.asset('images/kyc_welcome.png')),
                  DynText(
                    t.ibanStatusMessage, // ✅ localize this string
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: CustomColor.black),
                  ),
                  const SizedBox(
                    height: 30,
                  ),
                  PrimaryButtonWidget(
                    onPressed: () {
                      _profileBloc.add(LogoutEvent());
                    },
                    buttonText: t.logoutButtonText, // ✅ localize this button text
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
