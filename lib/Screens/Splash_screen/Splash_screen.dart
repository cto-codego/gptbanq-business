import 'package:gptbanqbusiness/Config/bloc/app_bloc.dart';
import 'package:gptbanqbusiness/Screens/no_network_connection/Location_denied.dart';
import 'package:gptbanqbusiness/Screens/no_network_connection/no_network_connection.dart';
import 'package:gptbanqbusiness/constant_string/User.dart';
import 'package:gptbanqbusiness/utils/assets.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:gptbanqbusiness/utils/location_serveci.dart';
import 'package:gptbanqbusiness/utils/user_data_manager.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upgrader/upgrader.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../Config/bloc/app_respotary.dart';
import '../../utils/custom_style.dart';
import '../../utils/strings.dart';
import '../../widgets/logo_widget.dart';
import '../../widgets/success/success_widget.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // Keep explicit instances since this widget owns them.
  final _firebaseMessaging = FirebaseMessaging.instance;
  final _appBloc = AppBloc();

  final _appRespo = AppRespo();
  final _customColor = CustomColor();

  @override
  void initState() {
    super.initState();
    _boot();
  }
  Future<void> _boot() async {
    // One-shot boot work.
    _appRespo.getUserStatus();
    User.Screen = 'Splash';
    _initFcmListeners();
    _customColor.loadColors();

    // 1) Check for app update FIRST. If update available -> go to update screen and STOP.
    final redirectedToUpdate = await _checkForUpdateAndMaybeRedirect();
    if (redirectedToUpdate) return;

    // 2) No update required: continue with normal flow.
    if (!mounted) return;
    await Future<void>.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    _appBloc.add(UserstatusEvent());
  }

  /// Returns true if we redirected to update screen.
  Future<bool> _checkForUpdateAndMaybeRedirect() async {
    try {
      final upgrader = Upgrader(
        debugLogging: kDebugMode,
        // If you only want **mandatory** updates to redirect, set minAppVersion in store or via backend
        // and replace the condition below with: (await upgrader.initialize()) && upgrader.blocked()
      );
      await upgrader.initialize();

      if (!mounted) return false;

      // Redirect whenever an update is available.
      if (upgrader.isUpdateAvailable()) {
        // Optional: persist release notes or target version if your UpdateAppScreen needs it.
        // UserDataManager().statusTitleSave('Update available'); // example
        Navigator.pushNamedAndRemoveUntil(context, 'updateAppScreen', (_) => false);
        return true;
      }
    } catch (e) {
      debugPrint('Upgrader check failed: $e');
    }
    return false;
  }

  @override
  void dispose() {
    _appBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        top: false,
        child: BlocListener<AppBloc, AppState>(
          bloc: _appBloc,
          listener: (context, state) async {
            if (!mounted) return;

            switch (state) {
              case WelcomeScreenState():
                _goNamed('WelcomeScreen');
              case SignUpUserInfoPage1ScreenState():
                _goNamed('signUpUserInfoPage1Screen');
              case FirstKYCScreenState():
                _goNamed('kycWelcomeScreen');
              case Pendingstatus():
                _goNamed('pending');
              case SetPinScreenState():
                _goNamed('setpin');
              case GetUserPinScreenState():
                _goNamed('getpin');
              case UpdateDocScreenState():
                _goNamed('updateDocScreen');
              case UnderMaintenanceState():
                _goNamed('underMaintenanceScreen');

              case LockScreenState():
                final message = await UserDataManager().getStatusMessage();
                if (!mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SuccessWidget(
                      imageType: SuccessImageType.warning,
                      title: 'Sorry!',
                      subTitle: message,
                      btnText: 'Continue',
                      disableButton: true,
                      onTap: () => Navigator.pop(context),
                    ),
                  ),
                      (_) => false,
                );

              case OpenScreenstate():
                final url = User.urlweb;
                if (url != null) {
                  await _launchInWebView(Uri.parse(url));
                }

              case NoNetworkState():
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => NoNetworkConnectionScreen()),
                );
                if (!mounted) return;
                _appBloc.add(UserstatusEvent());

              case locationdenied():
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => LocationDeniedScreen()),
                );
                if (!mounted) return;
                _appBloc.add(UserstatusEvent());

              default:
              // No-op for other states.
                break;
            }
          },
          child: Stack(
            children: [
              const SizedBox.expand(
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: Image(
                    image: AssetImage(StaticAssets.splashBg),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              // Overlay tint
              Container(color: CustomColor.splashBgColor),
              // Logo
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: LogoWidget(
                      width: double.maxFinite, height: double.maxFinite),
                ),
              ),
              // Tap hint
              Positioned.fill(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {}, // Reserved for future tap-to-skip if desired.
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(Strings.tapToStart,
                            style: CustomStyle.splashTextStyle),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _launchInWebView(Uri url) async {
    final ok = await canLaunchUrl(url);
    if (!ok) return;
    await launchUrl(url, mode: LaunchMode.inAppWebView);
  }

  void _goNamed(String routeName) {
    Navigator.pushNamedAndRemoveUntil(context, routeName, (_) => false);
  }

  void _initFcmListeners() {
    _requestIosPermission();

    // Token logging is non-blocking and null-safe.
    _firebaseMessaging.getToken().then((token) {
      if (token != null) {
        debugPrint('FCM token: $token');
      }
    });

    FirebaseMessaging.onMessage.listen((message) {
      // Foreground notifications can be surfaced here if needed.
      final body = message.notification?.body;
      if (body != null) debugPrint('onMessage: $body');
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      final body = message.notification?.body;
      if (body != null) debugPrint('onMessageOpenedApp: $body');
      // Handle deep links based on message.data if required.
    });

    _firebaseMessaging.getInitialMessage().then((message) {
      if (message == null) return;
      final category = message.data['category'] as String?;
      if (category == 'current-location') {
        // Handle cold-start deep link.
      }
    });

    FirebaseMessaging.onBackgroundMessage(myBackgroundMessageHandler);
  }

  void _requestIosPermission() {
    _firebaseMessaging.requestPermission(alert: true, badge: true, sound: true);
  }
}

// Top-level, kept as entry-point for background isolate.
@pragma('vm:entry-point')
Future<void> myBackgroundMessageHandler(RemoteMessage message) async {
  final data = message.data;
  if (data.isNotEmpty) {
    debugPrint('BG data category: ${data['category']}');
    if (data['category'] == 'current-location') {
      Locationservece().getbgcurruntlocation();
    }
  }

  final notification = message.notification;
  if (notification != null) {
    debugPrint('BG notification category: ${data['category']}');
    if (data['category'] == 'current-location') {
      // Optionally gate location access here.
    }
  }
}
