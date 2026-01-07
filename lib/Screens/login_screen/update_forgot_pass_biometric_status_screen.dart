
import 'package:gptbanqbusiness/Screens/login_screen/reset_password_screen.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:page_transition/page_transition.dart';

import '../../translation/dyn_text.dart';
import '../../utils/custom_style.dart';
import '../../utils/user_data_manager.dart';
import '../../widgets/main_logo_widget.dart';
import '../../widgets/toast/custom_toast.dart';
import '../Sign_up_screens/bloc/signup_bloc.dart';

// 🔹 localization
import '../../l10n/app_localizations.dart';

class UpdateForgotPasswordBiometricStatusScreen extends StatefulWidget {
  final String status;
  final String userId;
  final String message;

  const UpdateForgotPasswordBiometricStatusScreen({
    super.key,
    required this.status,
    required this.userId,
    required this.message,
  });

  @override
  State<UpdateForgotPasswordBiometricStatusScreen> createState() =>
      _UpdateForgotPasswordBiometricStatusScreenState();
}

class _UpdateForgotPasswordBiometricStatusScreenState
    extends State<UpdateForgotPasswordBiometricStatusScreen> {
  final SignupBloc _signupBloc = SignupBloc();

  @override
  void initState() {
    super.initState();

    _signupBloc.add(
      ForgotPasswordBiometricEvent(
        status: widget.status,
        userId: widget.userId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return BlocListener<SignupBloc, SignupState>(
      bloc: _signupBloc,
      listener: (context, state) {
        if (state.statusModel?.status == 0) {
          CustomToast.showError(
            context,
            t.sorryTitle,
            state.statusModel!.message!,
          );
          UserDataManager().clearUserSessionData();

          Navigator.pushNamedAndRemoveUntil(
              context, 'forgotPasswordScreen', (route) => false);
        } else if (state.statusModel?.status == 1) {
          Navigator.push(
            context,
            PageTransition(
              child: ResetPasswordScreen(
                userId: widget.userId,
                message: state.statusModel!.message!,
              ),
              type: PageTransitionType.fade,
              alignment: Alignment.center,
              duration: const Duration(milliseconds: 300),
              reverseDuration: const Duration(milliseconds: 200),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: CustomColor.scaffoldBg,
        body: SafeArea(
          child: BlocBuilder<SignupBloc, SignupState>(
            bloc: _signupBloc,
            builder: (context, state) {
              return Container(
                width: double.infinity,
                height: double.infinity,
                padding: const EdgeInsets.only(left: 16, right: 16, top: 40),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      MainLogoWidget(
                        width: MediaQuery.of(context).size.width * 0.7,
                        height: 80,
                      ),
                      const SizedBox(height: 40),

                      // Loading indicator
                      SpinKitDualRing(
                        size: 50,
                        lineWidth: 3,
                        color: CustomColor.primaryColor,
                      ),
                      const SizedBox(height: 24),

                      // Main waiting text
                      DynText(
                        t.processingRequest,
                        textAlign: TextAlign.center,
                        style: CustomStyle.loginTitleStyle,
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
