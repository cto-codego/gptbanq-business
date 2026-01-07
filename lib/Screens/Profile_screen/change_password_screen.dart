import 'package:gptbanqbusiness/Screens/Profile_screen/bloc/profile_bloc.dart';
import 'package:gptbanqbusiness/Screens/Profile_screen/change_password_otp_screen.dart';
import 'package:gptbanqbusiness/keys/User.dart';
import 'package:gptbanqbusiness/widgets/custom_loading/cutom_progress_bar.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:page_transition/page_transition.dart';

import '../../l10n/app_localizations.dart';
import '../../translation/dyn_text.dart';
import '../../utils/assets.dart';
import '../../widgets/buttons/primary_button_widget.dart';
import '../../widgets/custom_image_widget.dart';
import '../../widgets/input_fields/password_input_field_with_title_widget.dart';
import '../../widgets/toast/custom_toast.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _changePasswordFormKey = GlobalKey<FormState>();
  final ProfileBloc _profileBloc = ProfileBloc();
  final TextEditingController _oldPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  FocusNode myFocusNode = FocusNode();
  FocusNode passwordFocusNode = FocusNode();

  @override
  void initState() {
    _changePasswordFormKey.currentState?.validate();
    super.initState();
    myFocusNode.addListener(() => setState(() {}));
    User.Screen = 'Login';
    passwordFocusNode.addListener(() => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: CustomColor.notificationBgColor,
      resizeToAvoidBottomInset: false,
      body: BlocListener<ProfileBloc, ProfileState>(
        bloc: _profileBloc,
        listener: (context, state) {
          if (state.changePasswordModel?.status == 1) {
            final requestId = state.changePasswordModel!.requestId!;
            final message = state.changePasswordModel!.message!;
            Navigator.push(
              context,
              PageTransition(
                child: ChangePasswordOtpScreen(
                  requestId: requestId,
                  message: message,
                ),
                type: PageTransitionType.fade,
                alignment: Alignment.center,
                duration: const Duration(milliseconds: 300),
                reverseDuration: const Duration(milliseconds: 200),
              ),
            );
          } else if (state.changePasswordModel?.status == 0) {
            CustomToast.showError(
              context,
              t.sorryTitle, // localized "Sorry!"
              state.changePasswordModel!.message!,
            );
          }
        },
        child: BlocBuilder<ProfileBloc, ProfileState>(
          bloc: _profileBloc,
          builder: (context, state) {
            return ProgressHUD(
              inAsyncCall: state.isloading,
              child: SafeArea(
                child: Container(
                  width: double.maxFinite,
                  height: double.maxFinite,
                  padding: const EdgeInsets.only(left: 16, right: 16, top: 30),
                  child: ListView(
                    children: [
                      // Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: const CustomImageWidget(
                              imagePath: StaticAssets.arrowNarrowLeft,
                              imageType: 'svg',
                              height: 20,
                            ),
                          ),
                          DynText(
                            t.changePasswordTitle,
                            style: GoogleFonts.inter(
                              color: CustomColor.black,
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 20),
                        ],
                      ),

                      const SizedBox(height: 15),
                      const SizedBox(height: 22),

                      // Form
                      Form(
                        key: _changePasswordFormKey,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            PasswordInputFieldWithTitleWidget(
                              controller: _oldPasswordController,
                              hint: t.oldPasswordHint,
                              title: t.oldPasswordTitle,
                              onChange: () {},
                            ),
                            PasswordInputFieldWithTitleWidget(
                              controller: _newPasswordController,
                              hint: t.newPasswordHint,
                              title: t.newPasswordTitle,
                              onChange: () {},
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return t.newPasswordEmptyError;
                                } else if (value.length < 6) {
                                  return t.newPasswordMinError;
                                }
                                return null;
                              },
                            ),
                            PasswordInputFieldWithTitleWidget(
                              controller: _confirmPasswordController,
                              hint: t.confirmPasswordHint,
                              title: t.confirmPasswordTitle,
                              onChange: () {},
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Submit
                      PrimaryButtonWidget(
                        onPressed: () {
                          if (_changePasswordFormKey.currentState!.validate()) {
                            _profileBloc.add(
                              ChangePasswordEvent(
                                oldPassword: _oldPasswordController.text,
                                newPassword: _newPasswordController.text,
                                confirmPassword:
                                    _confirmPasswordController.text,
                              ),
                            );
                          }
                        },
                        buttonText: t.submitButton,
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
