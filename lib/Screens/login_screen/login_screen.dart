import 'dart:io';

import 'package:gptbanqbusiness/Screens/Sign_up_screens/bloc/signup_bloc.dart';
import 'package:gptbanqbusiness/Screens/login_screen/login_verify.dart';
import 'package:gptbanqbusiness/keys/User.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:gptbanqbusiness/utils/user_data_manager.dart';
import 'package:gptbanqbusiness/widgets/buttons/default_back_button_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:page_transition/page_transition.dart';
import 'package:seon_sdk_flutter_plugin/seon_sdk_flutter_plugin.dart';
import 'package:uuid/uuid.dart' show Uuid;

import '../../translation/dyn_text.dart';
import '../../utils/custom_style.dart';
import '../../utils/permissions/permission_manager.dart';
import '../../widgets/buttons/primary_button_widget.dart';
import '../../widgets/custom_loading/cutom_progress_bar.dart';
import '../../widgets/input_fields/default_input_field_widget.dart';
import '../../widgets/input_fields/default_password_input_field_widget.dart';
import '../../widgets/toast/custom_toast.dart';

// 🔹 localization
import '../../l10n/app_localizations.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final String seonSessionId = const Uuid().v4();
  String _seonSession = 'Unknown';
  bool _isLoading = false;

  final _loginFormKey = GlobalKey<FormState>();
  final _seonSdkFlutterPlugin = SeonSdkFlutterPlugin();
  final SignupBloc _signupBloc = SignupBloc();

  bool? show = false;

  final TextEditingController _email = TextEditingController(
    text: kDebugMode ? 'italycode89@gmail.com' : '',
  );

  final TextEditingController _password = TextEditingController(
    text: kDebugMode ? 'salRan.2041!!!' : '',
  );

  FocusNode myFocusNode = FocusNode();
  FocusNode passwordFocusNode = FocusNode();

  bool isButtonEnabled = false;

  @override
  void initState() {
    UserDataManager().clearUserIbanData();
    try {
      _seonSdkFlutterPlugin.setGeolocationEnabled(true);
      _seonSdkFlutterPlugin.setGeolocationTimeout(500);
      getFingerprint();
    } catch (e) {
      debugPrint('$e');
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      PermissionManager.checkAndRequestPermissions(
        context,
        onDataCollected: (jsonData) {
          debugPrint('Collected JSON data: $jsonData');
          UserDataManager().userDeviceInfoSave(jsonData.toString());
        },
      );
    });

    _loginFormKey.currentState?.validate();
    super.initState();

    myFocusNode.addListener(() => setState(() {}));
    passwordFocusNode.addListener(() => setState(() {}));

    User.Screen = 'Login';

    _email.addListener(_checkFormValidity);
    _password.addListener(_checkFormValidity);
  }

  Future<void> getFingerprint() async {
    setState(() => _isLoading = true);

    String fingerprint;
    try {
      fingerprint = await _seonSdkFlutterPlugin
              .getFingerprint("CodeGoPay-$seonSessionId") ??
          'Error getting fingerprint';
    } catch (e) {
      fingerprint = 'Failed to get fingerprint $e';
    }

    if (!mounted) return;

    setState(() {
      _seonSession = fingerprint;
      _isLoading = false;
    });
  }

  void _checkFormValidity() {
    setState(() {
      isButtonEnabled = _email.text.isNotEmpty && _password.text.isNotEmpty;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: CustomColor.scaffoldBg,
      body: BlocListener(
        bloc: _signupBloc,
        listener: (context, SignupState state) {
          if (state.loginResponse?.status == 1) {
            UserDataManager()
                .statusMessageSave(state.loginResponse!.message.toString());
            Navigator.push(
              context,
              PageTransition(
                child: LoginVerifyScreen(
                  loginCode: state.loginResponse!.loginCode!,
                  token: state.loginResponse!.token,
                  userId: state.loginResponse!.userId,
                ),
                type: PageTransitionType.fade,
                alignment: Alignment.center,
                duration: const Duration(milliseconds: 300),
                reverseDuration: const Duration(milliseconds: 200),
              ),
            );
          } else if (state.loginResponse?.status == 0) {
            CustomToast.showError(
              context,
              t.sorryTitle,
              state.loginResponse!.message!,
            );
          } else if (state.loginResponse?.status == 2) {
            UserDataManager()
                .statusMessageSave(state.loginResponse!.message.toString());
            Navigator.pushNamedAndRemoveUntil(
                context, 'signUpUserInfoPage1Screen', (route) => false);
          } else if (state.loginResponse?.status == 3) {
            UserDataManager()
                .statusMessageSave(state.loginResponse!.message.toString());
            Navigator.pushNamedAndRemoveUntil(
                context, 'kycWelcomeScreen', (route) => false);
          }
        },
        child: BlocBuilder(
          bloc: _signupBloc,
          builder: (context, SignupState state) {
            return ProgressHUD(
              inAsyncCall: state.isloading! || _isLoading,
              child: SafeArea(
                child: Container(
                  width: double.maxFinite,
                  height: double.maxFinite,
                  padding: const EdgeInsets.only(left: 16, right: 16, top: 40),
                  child: Column(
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
                      const SizedBox(height: 15),
                      Align(
                        alignment: Alignment.topLeft,
                        child: DynText(
                          t.loginTitle,
                          style: CustomStyle.loginTitleStyle,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: DynText(
                          t.loginSubTitle,
                          style: CustomStyle.loginSubTitleStyle,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Expanded(
                        child: Form(
                          key: _loginFormKey,
                          child: Column(
                            children: [
                              DefaultInputFieldWidget(
                                controller: _email,
                                hint: t.emailHint,
                                isEmail: true,
                                keyboardType: TextInputType.emailAddress,
                                autofocus: true,
                                isPassword: false,
                                onChanged: _checkFormValidity,
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(11),
                                  topRight: Radius.circular(11),
                                  bottomLeft: Radius.zero,
                                  bottomRight: Radius.zero,
                                ),
                              ),
                              DefaultPasswordInputFieldWidget(
                                controller: _password,
                                hint: t.passwordHint,
                                onChange: _checkFormValidity,
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.zero,
                                  topRight: Radius.zero,
                                  bottomLeft: Radius.circular(11),
                                  bottomRight: Radius.circular(11),
                                ),
                              ),
                              Container(
                                alignment: Alignment.topLeft,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 7),
                                child: InkWell(
                                  onTap: () {
                                    Navigator.pushNamedAndRemoveUntil(
                                        context,
                                        'forgotPasswordScreen',
                                        (route) => true);
                                  },
                                  child: DynText(
                                    t.forgotPassword,
                                    style: CustomStyle.loginForgotPassTextStyle,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      PrimaryButtonWidget(
                        onPressed: isButtonEnabled
                            ? () {
                                if (_loginFormKey.currentState!.validate()) {
                                  UserDataManager()
                                      .setUserEmailSave(_email.text);
                                  _signupBloc.add(
                                    siginInEvent(
                                      email: _email.text,
                                      password: _password.text,
                                      devictype: Platform.isAndroid
                                          ? 'android'
                                          : 'ios',
                                      seonSession: _seonSession,
                                    ),
                                  );
                                }
                              }
                            : null,
                        buttonText: t.loginButton,
                      ),
                      const SizedBox(height: 30),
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
