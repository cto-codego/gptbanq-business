import 'package:gptbanqbusiness/Screens/Sign_up_screens/bloc/signup_bloc.dart';
import 'package:gptbanqbusiness/keys/User.dart';
import 'package:gptbanqbusiness/widgets/custom_loading/cutom_progress_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../l10n/app_localizations.dart'; // ← i18n
import '../../translation/dyn_text.dart';
import '../../utils/input_fields/custom_color.dart';
import '../../widgets/buttons/default_back_button_widget.dart';
import '../../widgets/buttons/primary_button_widget.dart';
import '../../widgets/input_fields/password_input_field_with_title_widget.dart';
import '../../widgets/toast/custom_toast.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({
    super.key,
    required this.userId,
    required this.message,
  });

  final String userId;
  final String message;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _forgotPasswordFormKey = GlobalKey<FormState>();
  final SignupBloc _signupBloc = SignupBloc();

  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirmPassword = TextEditingController();

  @override
  void initState() {
    super.initState();
    User.Screen = 'Login';
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      resizeToAvoidBottomInset: true,
      body: BlocListener(
        bloc: _signupBloc,
        listener: (context, SignupState state) {
          if (state.statusModel?.status == 0) {
            CustomToast.showError(
                context, t.sorryTitle, state.statusModel!.message!);
          }
          if (state.statusModel?.status == 1) {
            CustomToast.showSuccess(
                context, t.toastHey, state.statusModel!.message!);
            Navigator.pushNamedAndRemoveUntil(
                context, 'login', (route) => false);
          }
        },
        child: BlocBuilder(
          bloc: _signupBloc,
          builder: (context, SignupState state) {
            return ProgressHUD(
              inAsyncCall: state.isloading,
              child: SafeArea(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.only(left: 16, right: 16, top: 40),
                  child: ListView(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          DefaultBackButtonWidget(onTap: () {
                            Navigator.pushNamedAndRemoveUntil(
                                context, 'login', (route) => false);
                          }),
                          DynText(
                            t.resetPasswordTitle,
                            style: GoogleFonts.inter(
                              color: CustomColor.black,
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 20),
                        ],
                      ),
                      const SizedBox(height: 30),
                      Form(
                        key: _forgotPasswordFormKey,
                        child: Column(
                          children: [
                            PasswordInputFieldWithTitleWidget(
                              controller: _password,
                              hint: t.newPasswordHint,
                              title: t.newPasswordTitle,
                              onChange: () {},
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return t.errorNewPasswordEmpty;
                                }
                                if (value.length < 6) {
                                  return t.errorNewPasswordShort;
                                }
                                return null;
                              },
                            ),
                            PasswordInputFieldWithTitleWidget(
                              controller: _confirmPassword,
                              hint: t.confirmPasswordHint,
                              title: t.confirmPasswordTitle,
                              onChange: () {},
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return t.errorConfirmPasswordEmpty;
                                }
                                if (value != _password.text) {
                                  return t.errorPasswordsMismatch;
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),
                      PrimaryButtonWidget(
                        onPressed: () {
                          if (_forgotPasswordFormKey.currentState!.validate()) {
                            _signupBloc.add(ResetPasswordEvent(
                                userId: widget.userId,
                                password: _password.text,
                                confirmPassword: _confirmPassword.text));
                          }
                        },
                        buttonText: t.updateButton,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
