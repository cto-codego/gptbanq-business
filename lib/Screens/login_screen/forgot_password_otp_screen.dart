// ignore_for_file: unused_local_variable, unnecessary_null_comparison

import 'dart:io';

import 'package:gptbanqbusiness/Screens/Sign_up_screens/bloc/signup_bloc.dart';
import 'package:gptbanqbusiness/Screens/login_screen/reset_password_screen.dart';
import 'package:gptbanqbusiness/keys/User.dart';
import 'package:gptbanqbusiness/widgets/custom_loading/cutom_progress_bar.dart';
import 'package:gptbanqbusiness/utils/location_serveci.dart';
import 'package:gptbanqbusiness/utils/user_data_manager.dart';
import 'package:gptbanqbusiness/utils/validator.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:local_auth/local_auth.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:page_transition/page_transition.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:seon_sdk_flutter_plugin/seon_sdk_flutter_plugin.dart';
import 'package:uuid/uuid.dart';

import '../../l10n/app_localizations.dart'; // <— add this
import '../../translation/dyn_text.dart';
import '../../utils/custom_style.dart';
import '../../utils/input_fields/custom_color.dart';
import '../../utils/input_fields/custom_pincode_input_field_widget.dart';
import '../../widgets/buttons/default_back_button_widget.dart';
import '../../widgets/buttons/primary_button_widget.dart';
import '../../widgets/toast/custom_toast.dart';
import 'forgot_password_face_verification_screen.dart';

class ForgotPasswordOtpScreen extends StatefulWidget {
  ForgotPasswordOtpScreen({
    super.key,
    required this.uniqueId,
    required this.userId,
    required this.message,
  });

  String uniqueId, userId, message;

  @override
  State<ForgotPasswordOtpScreen> createState() =>
      _ForgotPasswordOtpScreenState();
}

class _ForgotPasswordOtpScreenState extends State<ForgotPasswordOtpScreen> {
  final _formkey = GlobalKey<FormState>();
  final String seonSessionId = const Uuid().v4();
  String _seonSession = 'Unknown';
  bool _isLoading = false;

  final _seonSdkFlutterPlugin = SeonSdkFlutterPlugin();
  final TextEditingController _pincontrol = TextEditingController();
  final SignupBloc _signupBloc = SignupBloc();
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final LocalAuthentication _localAuthentication = LocalAuthentication();

  FocusNode focusNode = FocusNode();
  String currunttext = '';
  bool completed = false;

  @override
  void initState() {
    firebaseCloudMessaging_Listeners(context);
    super.initState();
    UserDataManager().clearUserIbanData();

    try {
      _seonSdkFlutterPlugin.setGeolocationEnabled(true);
      _seonSdkFlutterPlugin.setGeolocationTimeout(500);
      getFingerprint();
    } catch (e) {
      debugPrint('$e');
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> getFingerprint() async {
    final t = AppLocalizations.of(context)!;

    setState(() => _isLoading = true);
    String fingerprint;
    try {
      fingerprint = await _seonSdkFlutterPlugin
              .getFingerprint("${t.appName}-$seonSessionId") ??
          'Error getting fingerprint';
    } catch (e) {
      fingerprint = 'Failed to get fingerprint $e';
    }
    if (!mounted) return;
    setState(() {
      _seonSession = fingerprint;
      debugPrint("Seon session ID ---------- ${t.appName}-$seonSessionId");
      debugPrint("Seon fingerprint ---------- $_seonSession");
      _isLoading = false;
    });
  }

  Future<void> getIsUsingBiometricAuth() async {
    String isBioMetric = await UserDataManager().getIsUsingBiometricAuth();
    if (isBioMetric == '1') {
      await _authorizeNow();
    }
  }

  Future<void> getNewToken() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    UserDataManager().getPin().then((pin) {
      _signupBloc.add(GetUserPinEvent(
          userpin: pin, version: packageInfo.version, seonData: _seonSession));
    });
  }

  Future<void> _authorizeNow() async {
    final t = AppLocalizations.of(context)!;

    final canCheckBiometrics = await _localAuthentication.canCheckBiometrics;
    FocusScope.of(context).requestFocus(FocusNode());

    if (canCheckBiometrics) {
      List<BiometricType> availableBiometricTypes =
          await _localAuthentication.getAvailableBiometrics();

      if (Platform.isIOS) {
        if (availableBiometricTypes.contains(BiometricType.face) ||
            availableBiometricTypes.contains(BiometricType.fingerprint)) {
          final isAuthenticated = await _localAuthentication.authenticate(
            localizedReason: t.scanTouchId,
            options: const AuthenticationOptions(
                stickyAuth: true, useErrorDialogs: true),
          );
          if (isAuthenticated) getNewToken();
        }
      } else if (Platform.isAndroid) {
        if (availableBiometricTypes.contains(BiometricType.strong) ||
            availableBiometricTypes.contains(BiometricType.fingerprint)) {
          final isAuthenticated = await _localAuthentication.authenticate(
            localizedReason: t.scanTouchId,
            options: const AuthenticationOptions(
                stickyAuth: true, useErrorDialogs: true),
          );
          if (isAuthenticated) getNewToken();
        }
      }
    }
  }

  void iosPermission() async {
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    debugPrint("123Settings registered: ${settings.authorizationStatus}");
  }

  void firebaseCloudMessaging_Listeners(BuildContext context) {
    iosPermission();

    _firebaseMessaging.getToken().then((token) {
      User.deviceToken = token;
      debugPrint("_123firebaseMessaging.getToken:  ${token!}");
    });

    FirebaseMessaging.instance.getInitialMessage().then((message) async {
      if (message != null && message.notification != null) {
        if (message.data['category'] == 'current-location') {
          if (await Permission.location.isGranted) {
            LocationService().getCurrentLocation();
          }
        }
      }
    });

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {});

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) async {
      if (message.notification != null) {
        if (message.data['category'] == 'current-location') {
          if (await Permission.location.isGranted) {
            LocationService().getCurrentLocation();
          }
        }
      }
    });

    FirebaseMessaging.onBackgroundMessage(myBackgroundMessageHandler);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      resizeToAvoidBottomInset: false,
      body: BlocListener(
        bloc: _signupBloc,
        listener: (context, SignupState state) {
          if (state.forgotPasswordOtpModel?.status == 0) {
            CustomToast.showError(
                context, t.sorryTitle, state.forgotPasswordOtpModel!.message!);
          }

          if (state.forgotPasswordOtpModel?.isBiometric == 1) {
            Navigator.push(
              context,
              PageTransition(
                child: ForgotPasswordFaceVerificationScreen(
                  userId: widget.userId,
                  message: state.forgotPasswordOtpModel!.message!,
                  profileImage: state.forgotPasswordOtpModel!.profileimage!,
                ),
                type: PageTransitionType.fade,
                alignment: Alignment.center,
                duration: const Duration(milliseconds: 300),
                reverseDuration: const Duration(milliseconds: 200),
              ),
            );
          } else if (state.forgotPasswordOtpModel?.isBiometric == 0) {
            Navigator.push(
              context,
              PageTransition(
                child: ResetPasswordScreen(
                  userId: widget.userId,
                  message: state.forgotPasswordOtpModel!.message!,
                ),
                type: PageTransitionType.fade,
                alignment: Alignment.center,
                duration: const Duration(milliseconds: 300),
                reverseDuration: const Duration(milliseconds: 200),
              ),
            );
          }
        },
        child: BlocBuilder(
          bloc: _signupBloc,
          builder: (context, SignupState state) {
            return SafeArea(
              child: ProgressHUD(
                inAsyncCall: state.isloading,
                child: Container(
                  width: double.maxFinite,
                  height: double.maxFinite,
                  padding: const EdgeInsets.only(left: 16, right: 16, top: 40),
                  child: Column(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                DefaultBackButtonWidget(onTap: () {
                                  Navigator.pop(context);
                                }),
                                Container(),
                              ],
                            ),
                            const SizedBox(height: 50),
                            Container(
                              alignment: Alignment.center,
                              child: DynText(
                                t.getCodeTitle, // <-- localized
                                style: CustomStyle.loginVerifyTitleTextStyle,
                              ),
                            ),
                            const SizedBox(height: 32),
                            Form(
                              key: _formkey,
                              child: CustomPinCodeInputFieldWidget(
                                appContext: context,
                                controller: _pincontrol,
                                onCompleted: (value) {
                                  setState(() => completed = true);
                                },
                                validator: (value) => Validator.validateValues(
                                  value: value!,
                                  context: context,
                                ),
                              ),
                            ),
                            Container(
                              alignment: Alignment.center,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 30),
                              child: DynText(
                                widget.message,
                                textAlign: TextAlign.center,
                                style: CustomStyle.setPinSubTitleTextStyle,
                              ),
                            ),
                          ],
                        ),
                      ),
                      PrimaryButtonWidget(
                        onPressed: completed
                            ? () {
                                if (_formkey.currentState!.validate()) {
                                  _signupBloc.add(
                                    ForgotPasswordOtpEvent(
                                      uniqueId: widget.uniqueId,
                                      userId: widget.userId,
                                      code: _pincontrol.text,
                                      seonData: _seonSession,
                                    ),
                                  );
                                }
                              }
                            : null,
                        buttonText: t.verifyOtpButton, // <-- localized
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

Future myBackgroundMessageHandler(RemoteMessage message) async {
  if (message.data != null) {
    if (message.data['category'] == 'current-location') {
      if (await Permission.location.isGranted) {
        LocationService().getCurrentLocation();
      }
    }
  }

  if (message.notification != null) {
    if (message.data['category'] == 'current-location') {
      if (await Permission.location.isGranted) {
        LocationService().getCurrentLocation();
      }
    }
  }
}
