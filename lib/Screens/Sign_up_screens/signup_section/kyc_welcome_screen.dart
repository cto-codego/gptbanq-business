import 'dart:async';

import 'package:gptbanqbusiness/Screens/Sign_up_screens/bloc/signup_bloc.dart';
import 'package:gptbanqbusiness/widgets/custom_loading/cutom_progress_bar.dart';
import 'package:gptbanqbusiness/utils/assets.dart';
import 'package:gptbanqbusiness/utils/user_data_manager.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../l10n/app_localizations.dart';
import '../../../translation/dyn_text.dart';
import '../../../utils/input_fields/custom_color.dart';
import '../../../widgets/buttons/primary_button_widget.dart';
import '../../../widgets/custom_image_widget.dart';
import '../bloc/Signup_respotary.dart';

class KycWelcomeScreen extends StatefulWidget {
  const KycWelcomeScreen({super.key});

  @override
  State<KycWelcomeScreen> createState() => _KycWelcomeScreenState();
}

class _KycWelcomeScreenState extends State<KycWelcomeScreen> {
  SignupRespo signupRespo = SignupRespo();
  bool completed = false;

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final SignupBloc _signupBloc = SignupBloc();

  String token = "";
  String message = "";

  @override
  void initState() {
    super.initState();
    userData();
    firebaseCloudMessaging_Listeners(context);
  }

  Future<void> userData() async {
    final fetchedToken = await UserDataManager().getUserSumSubToken();
    final fetchedMessage = await UserDataManager().getStatusMessage();
    if (!mounted) return;
    setState(() {
      token = fetchedToken;
      message = fetchedMessage;
    });
  }

  final bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      resizeToAvoidBottomInset: false,
      body: BlocListener(
        bloc: _signupBloc,
        listener: (context, SignupState state) async {},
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
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : Column(
                          children: [
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  CustomImageWidget(
                                    imagePath: StaticAssets.kycWelcome,
                                    imageType: 'svg',
                                    height: 250,
                                  ),
                                  const SizedBox(height: 50),
                                  DynText(
                                    t.kycWelcomeTitle,
                                    style: GoogleFonts.inter(
                                      color: CustomColor.black,
                                      fontSize: 28,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  DynText(
                                    t.kycWelcomeSubTitle,
                                    // or `message` if you want server text
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.inter(
                                      color: CustomColor
                                          .primaryInputHintBorderColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            PrimaryButtonWidget(
                              onPressed: () {
                                Navigator.pushNamedAndRemoveUntil(
                                  context,
                                  'kycStartScreen',
                                  (route) => false,
                                );
                              },
                              buttonText: t.commonContinue,
                            ),
                            const SizedBox(height: 10),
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

  void iOS_Permission() async {
    final settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    debugPrint("iOS permission: ${settings.authorizationStatus}");
  }

  void firebaseCloudMessaging_Listeners(BuildContext context) {
    FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        try {
          if (message.notification != null) {
            final cat = message.data['category'];
            if (cat == 'kyc_verified') {
              Navigator.pushNamedAndRemoveUntil(
                  context, 'setPinScreen', (route) => false);
            } else if (cat == 'kyc_rejected') {
              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
            }
          }
        } catch (e) {
          debugPrint(e.toString());
        }
      }
    });

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      try {
        if (message.notification != null) {
          final cat = message.data['category'];
          if (cat == 'kyc_verified') {
            Navigator.pushNamedAndRemoveUntil(
                context, 'setPinScreen', (route) => false);
          } else if (cat == 'kyc_rejected') {
            Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
          }
        }
      } catch (e) {
        debugPrint(e.toString());
      }
    });

    FirebaseMessaging.onBackgroundMessage(myBackgroundMessageHandler);

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      try {
        if (message.notification != null) {
          final cat = message.data['category'];
          if (cat == 'kyc_verified') {
            Navigator.pushNamedAndRemoveUntil(
                context, 'setPinScreen', (route) => false);
          } else if (cat == 'kyc_rejected') {
            Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
          }
        }
      } catch (e) {
        debugPrint(e.toString());
      }
    });
  }
}

Future myBackgroundMessageHandler(RemoteMessage message) async {
  if (message.data.isNotEmpty) {
    debugPrint('KYC welcome background data: $message');
  }
  if (message.notification != null) {
    debugPrint('KYC welcome background notification: $message');
  }
}
