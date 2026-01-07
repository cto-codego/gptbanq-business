import 'dart:io';

import 'package:gptbanqbusiness/Screens/Sign_up_screens/bloc/signup_bloc.dart';
import 'package:gptbanqbusiness/Screens/Sign_up_screens/signup_section/signup_verify_email.dart';
import 'package:gptbanqbusiness/keys/User.dart';
import 'package:gptbanqbusiness/widgets/custom_loading/cutom_progress_bar.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:seon_sdk_flutter_plugin/seon_sdk_flutter_plugin.dart';
import 'package:uuid/uuid.dart';

import '../../../l10n/app_localizations.dart';
import '../../../translation/dyn_text.dart';
import '../../../utils/custom_style.dart';
import '../../../utils/permissions/permission_manager.dart';
import '../../../utils/strings.dart';
import '../../../utils/user_data_manager.dart';
import '../../../widgets/buttons/default_back_button_widget.dart';
import '../../../widgets/buttons/primary_button_widget.dart';
import '../../../widgets/input_fields/defult_input_field_with_title_widget.dart';
import '../../../widgets/input_fields/password_input_field_with_title_widget.dart';
import '../../../widgets/toast/custom_toast.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final String seonSessionId = const Uuid().v4();
  String _seonSession = 'Unknown';
  bool _isLoading = false; // Add this state variable

  final _seonSdkFlutterPlugin = SeonSdkFlutterPlugin();

  final _formKey = GlobalKey<FormState>();
  bool _isButtonEnabled = false;
  final SignupBloc _signupBloc = SignupBloc();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  void _validateForm() {
    final valid = _formKey.currentState?.validate() == true;
    setState(() {
      _isButtonEnabled = _firstNameController.text.isNotEmpty &&
          _lastNameController.text.isNotEmpty &&
          _emailController.text.isNotEmpty &&
          _passwordController.text.isNotEmpty &&
          valid;
    });
  }

  @override
  void initState() {
    super.initState();
    _formKey.currentState?.validate();
    UserDataManager().clearUserIbanData();

    try {
      _seonSdkFlutterPlugin.setGeolocationEnabled(true);
      _seonSdkFlutterPlugin.setGeolocationTimeout(500);
      getFingerprint();
    } catch (e) {
      debugPrint('$e');
    }

    PermissionManager.checkAndRequestPermissions(
      context,
      onDataCollected: (jsonData) {
        UserDataManager().userDeviceInfoSave(jsonData.toString());
      },
    );
  }

  Future<void> getFingerprint() async {
    setState(() {
      _isLoading = true;
    });

    String fingerprint;
    try {
      fingerprint = await _seonSdkFlutterPlugin
              .getFingerprint("${Strings.appName}-$seonSessionId") ??
          'Error getting fingerprint';
    } catch (e) {
      fingerprint = 'Failed to get fingerprint $e';
    }

    if (!mounted) return;

    setState(() {
      _seonSession = fingerprint;
      debugPrint(
          "Seon session ID ---------- ${Strings.appName}-$seonSessionId");
      debugPrint("Seon fingerprint ---------- $_seonSession");
      _isLoading = false;
    });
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
          if (state.userSignupAccountModel?.status == 1) {
            final email = state.userSignupAccountModel!.email ?? '';
            final message = state.userSignupAccountModel!.message ?? '';

            if (email.isNotEmpty) {
              UserDataManager().setUserEmailSave(email);
            }

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SignupEmailVerifyScreen(
                  email: email,
                  message: message,
                  deviceType: Platform.isAndroid ? "Android" : "iOS",
                ),
              ),
            );
          } else if (state.userSignupAccountModel?.status == 0) {
            CustomToast.showError(
                context, t.commonSorry, state.userSignupAccountModel!.message!);
          }
        },
        child: BlocBuilder(
          bloc: _signupBloc,
          builder: (context, SignupState state) {
            return SafeArea(
              child: ProgressHUD(
                inAsyncCall: state.isloading,
                child: Stack(
                  children: [
                    ListView(
                      padding:
                          const EdgeInsets.only(left: 16, right: 16, top: 30),
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            DefaultBackButtonWidget(onTap: () {
                              Navigator.pushNamedAndRemoveUntil(
                                  context, 'welcomeScreen', (route) => false);
                            }),
                            const SizedBox.shrink(),
                          ],
                        ),
                        const SizedBox(height: 10),
                        DynText(t.signUpTitle,
                            style: CustomStyle.loginTitleStyle),
                        DynText(t.signUpSubTitle,
                            style: CustomStyle.loginSubTitleStyle),
                        const SizedBox(height: 22),
                        Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              DefaultInputFieldWithTitleWidget(
                                controller: _firstNameController,
                                title: t.firstNameTitle,
                                hint: t.firstNameHint,
                                isEmail: false,
                                keyboardType: TextInputType.name,
                                autofocus: true,
                                isPassword: false,
                                onChanged: (_) => _validateForm(),
                              ),
                              DefaultInputFieldWithTitleWidget(
                                controller: _lastNameController,
                                title: t.lastNameTitle,
                                hint: t.lastNameHint,
                                isEmail: false,
                                keyboardType: TextInputType.name,
                                isPassword: false,
                                onChanged: (_) => _validateForm(),
                              ),
                              DefaultInputFieldWithTitleWidget(
                                controller: _emailController,
                                title: t.emailAccountTitle,
                                hint: t.emailHint,
                                isEmail: true,
                                keyboardType: TextInputType.emailAddress,
                                isPassword: false,
                                onChanged: (_) => _validateForm(),
                              ),
                              PasswordInputFieldWithTitleWidget(
                                controller: _passwordController,
                                title: t.passwordTitle,
                                hint: t.passwordHint,
                                onChange: _validateForm,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),
                        PrimaryButtonWidget(
                          onPressed: _isButtonEnabled
                              ? () {
                                  if (_formKey.currentState!.validate()) {
                                    setState(() => _isButtonEnabled = false);

                                    User.email = _emailController.text;
                                    User.password = _passwordController.text;
                                    User.deviceType =
                                        Platform.isAndroid ? 'android' : 'ios';

                                    _signupBloc.add(
                                      UserSignupEvent(
                                        name: _firstNameController.text,
                                        surname: _lastNameController.text,
                                        email: _emailController.text,
                                        password: _passwordController.text,
                                        devictype: User.deviceType!,
                                        seonSession: _seonSession,
                                      ),
                                    );
                                  }
                                }
                              : null,
                          buttonText: t.commonContinue,
                        ),
                      ],
                    ),
                    if (_isLoading)
                      const ModalBarrier(
                          dismissible: false, color: Colors.transparent),
                    if (_isLoading)
                      const Center(
                        child: SpinKitDualRing(color: Color(0xff10245C)),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
