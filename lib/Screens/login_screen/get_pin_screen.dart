// ignore_for_file: unused_local_variable, unnecessary_null_comparison

import 'dart:io';

import 'package:gptbanqbusiness/Models/application.dart';
import 'package:gptbanqbusiness/Screens/Sign_up_screens/bloc/signup_bloc.dart';
import 'package:gptbanqbusiness/Screens/Sign_up_screens/touchID_screen.dart';
import 'package:gptbanqbusiness/keys/User.dart';
import 'package:gptbanqbusiness/widgets/custom_loading/cutom_progress_bar.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:gptbanqbusiness/utils/location_serveci.dart';
import 'package:gptbanqbusiness/utils/user_data_manager.dart';
import 'package:gptbanqbusiness/utils/validator.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:local_auth/local_auth.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:seon_sdk_flutter_plugin/seon_sdk_flutter_plugin.dart';
import 'package:uuid/uuid.dart';

import '../../l10n/app_localizations.dart';
import '../../translation/dyn_text.dart';
import '../../utils/assets.dart';
import '../../utils/custom_style.dart';
import '../../utils/input_fields/custom_pincode_input_field_widget.dart';
import '../../utils/permissions/permission_manager.dart';
import '../../utils/strings.dart';
import '../../widgets/success/success_widget.dart';
import '../../widgets/toast/custom_toast.dart';
import '../dashboard/bloc/dashboard_bloc.dart';

// ⬇️ Add this to use LocaleCubit

// ⬇️ If your LanguageSwitcher is in another file, import it here.
// import 'package:gptbanqbusiness/widgets/language_switcher.dart';

class GetPinScreen extends StatefulWidget {
  const GetPinScreen({super.key});

  @override
  State<GetPinScreen> createState() => _GetPinScreenState();
}

class _GetPinScreenState extends State<GetPinScreen> {
  String currunttext = '';
  final String seonSessionId = const Uuid().v4();
  String _seonSession = 'Unknown';
  bool _isLoading = false;

  final _seonSdkFlutterPlugin = SeonSdkFlutterPlugin();

  final SignupBloc _signupBloc = SignupBloc();

  final _formkey = GlobalKey<FormState>();

  final TextEditingController _pincontrol = TextEditingController();
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final LocalAuthentication _localAuthentication = LocalAuthentication();

  FocusNode focusNode = FocusNode();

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
        userpin: pin,
        version: packageInfo.version,
        seonData: _seonSession,
      ));
    });
  }

  void iOS_Permission() async {
    await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<void> _authorizeNow() async {
    final canCheckBiometrics = await _localAuthentication.canCheckBiometrics;
    FocusScope.of(context).requestFocus(FocusNode());

    if (!canCheckBiometrics) return;

    final availableBiometricTypes =
        await _localAuthentication.getAvailableBiometrics();

    Future<void> tryAuth() async {
      final t = AppLocalizations.of(context)!;

      final isAuthenticated = await _localAuthentication.authenticate(
        localizedReason: t.scanTouchId,
        options: const AuthenticationOptions(
            stickyAuth: true, useErrorDialogs: true),
      );
      if (isAuthenticated) {
        getNewToken();
      }
    }

    if (Platform.isIOS) {
      if (availableBiometricTypes.contains(BiometricType.face) ||
          availableBiometricTypes.contains(BiometricType.fingerprint)) {
        await tryAuth();
      }
    } else if (Platform.isAndroid) {
      if (availableBiometricTypes.contains(BiometricType.strong) ||
          availableBiometricTypes.contains(BiometricType.fingerprint)) {
        await tryAuth();
      }
    }
  }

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
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,

      // ✅ Top-right language dropdown (same as Welcome screen)
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: CustomColor.scaffoldBg,
        // actions: [
        //   Padding(
        //     padding: const EdgeInsets.only(right: 12),
        //     child: LanguageSwitcher(
        //       onLocaleChanged: (loc) async {
        //         // 1) update UI language immediately
        //         context.read<LocaleCubit>().setLocale(loc);
        //
        //         // 2) persist for next launch
        //         final code = loc.languageCode; // "en","es","ja","ko"
        //         await UserDataManager().defaultLanguageSave(code);
        //         User.language = code;
        //
        //         // (No SplashBloc here; not needed on this screen)
        //         _signupBloc.add(LanguageSelectEvent(lang: code));
        //       },
        //     ),
        //   ),
        // ],
      ),

      resizeToAvoidBottomInset: false,
      body: BlocListener(
        bloc: _signupBloc,
        listener: (context, SignupState state) {
          if (state.userGetPinModel?.status == 1) {
            UserDataManager().saveToken(state.userGetPinModel!.token!);
            User.isIban = state.userGetPinModel?.isIban;
            User.hidepage = state.userGetPinModel!.hidepage!;
            User.hidecdg = state.userGetPinModel!.hidecdg!;
            User.isEu = state.userGetPinModel!.isEu!;
            User.showGc = state.userGetPinModel!.showgc!;
            User.tcInvestment = state.userGetPinModel!.tcInvestment!;
            User.isCdgShow = state.userGetPinModel!.tcInvestment!;
            User.tcCrypto = state.userGetPinModel!.tcCrypto!;
            User.isCardEu = state.userGetPinModel!.isCardEu!;
            User.hideinvest = state.userGetPinModel!.hideinvest!;
            User.tcCdg = state.userGetPinModel!.tcCdg!;
            User.cryptoGatewayHide = state.userGetPinModel!.isCryptoMerchant!;
            User.hideshocloudmine =
            state.userGetPinModel!.hideshocloudmine!;
            User.moduleinvestment =
            state.userGetPinModel!.moduleinvestment!;
            var username =  state.userGetPinModel!.uname!;
            UserDataManager().setUserNameSave(username);
            Navigator.pushNamedAndRemoveUntil(
                context, 'dashboard', (route) => false);
          } else if (state.userGetPinModel?.status == 0) {
            CustomToast.showError(
              context,
              t.toastSorry,
              state.userGetPinModel!.message!,
            );
          } else if (state.userGetPinModel?.status == 2) {
            UserDataManager().saveToken(state.userGetPinModel!.token!);
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (ctx) => SuccessWidget(
                  imageType: SuccessImageType.warning,
                  title: t.upgradeAppTitle,
                  subTitle: state.userGetPinModel!.message!,
                  btnText: "",
                  disableButton: true,
                  onTap: () {},
                ),
              ),
              (route) => false,
            );
          } else if (state.userGetPinModel?.status == 20) {
            User.updateDocStatus = state.userGetPinModel!.status!;
            Navigator.pushNamedAndRemoveUntil(
                context, 'updateDocScreen', (route) => false);
          }

          if (state.statusModel?.status == 1) {
            CustomToast.showSuccess(
              context,
              t.toastHey,
              state.statusModel!.message!,
            );
          } else if (state.statusModel?.status == 0) {
            CustomToast.showError(
              context,
              t.toastSorry,
              state.statusModel!.message!,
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
                  padding: const EdgeInsets.only(left: 25, right: 25, top: 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 50),
                      Center(
                        child: DynText(
                          t.setOtpTitle,
                          textAlign: TextAlign.center,
                          style: CustomStyle.loginVerifyTitleTextStyle,
                        ),
                      ),
                      const SizedBox(height: 32),
                      Form(
                        key: _formkey,
                        child: CustomPinCodeInputFieldWidget(
                          appContext: context,
                          controller: _pincontrol,
                          onCompleted: (v) async {
                            final packageInfo =
                                await PackageInfo.fromPlatform();
                            final orderConfirm = await UserDataManager()
                                .getGiftCardOrderConfirm();

                            UserDataManager().cardNumberShowSave("true");

                            if (orderConfirm == "Yes") {
                              final DashboardBloc buyGiftCardConfirmDetails =
                                  DashboardBloc();
                              buyGiftCardConfirmDetails
                                  .add(GiftCardGetOrderConfirmEvent());
                              Navigator.pushNamed(context, "buyGiftCardScreen");
                            } else {
                              _signupBloc.add(GetUserPinEvent(
                                userpin: _pincontrol.text,
                                version: packageInfo.version,
                                seonData: "",
                              ));
                            }
                          },
                          validator: (value) => Validator.validateValues(
                            value: value!,
                            context: context,
                          ),
                        ),
                      ),
                      const SizedBox(height: 50),
                      Application.isBiometricsSupported
                          ? InkWell(
                              onTap: () {
                                Application.isBioMetric == '1'
                                    ? getIsUsingBiometricAuth()
                                    : UserDataManager().getPin().then(
                                          (pin) => Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  TouchidScreen(userPin: pin),
                                            ),
                                          ),
                                        );
                              },
                              child: Center(
                                child: SvgPicture.asset(
                                  StaticAssets.fingerprint,
                                  width: 100,
                                  height: 100,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                      const SizedBox(height: 24),
                      Application.isBiometricsSupported
                          ? Center(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 30),
                                child: DynText(
                                  t.setOtpSubTitle,
                                  textAlign: TextAlign.center,
                                  style: CustomStyle.setPinSubTitleTextStyle,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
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

  void firebaseCloudMessaging_Listeners(BuildContext context) {
    iOS_Permission();

    _firebaseMessaging.getToken().then((token) {
      User.deviceToken = token;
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
}

Future myBackgroundMessageHandler(RemoteMessage message) async {
  if (message.data.isNotEmpty) {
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
