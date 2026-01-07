// lib/Screens/loader/loader_screen.dart
import 'dart:async';
import 'package:gptbanqbusiness/widgets/main_logo_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:upgrader/upgrader.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:gptbanqbusiness/Config/bloc/app_bloc.dart';
import 'package:gptbanqbusiness/Config/bloc/app_respotary.dart';
import 'package:gptbanqbusiness/Screens/no_network_connection/Location_denied.dart';
import 'package:gptbanqbusiness/Screens/no_network_connection/no_network_connection.dart';
import 'package:gptbanqbusiness/keys/User.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:gptbanqbusiness/utils/location_serveci.dart';
import 'package:gptbanqbusiness/utils/user_data_manager.dart';
import 'package:gptbanqbusiness/widgets/success/success_widget.dart';
import 'package:gptbanqbusiness/l10n/app_localizations.dart';

import '../../translation/dyn_text.dart';
import '../../utils/get_imei.dart';

class LoaderScreen extends StatefulWidget {
  const LoaderScreen({super.key});

  @override
  State<LoaderScreen> createState() => _LoaderScreenState();
}

class _LoaderScreenState extends State<LoaderScreen> {
  // Owned instances
  final _firebaseMessaging = FirebaseMessaging.instance;
  final _appBloc = AppBloc();
  final _appRespo = AppRespo();

  // ✅ DeviceIMEI instance
  final _deviceImei = DeviceIMEI();

  // Rotating messages
  int _msgIndex = 0;
  Timer? _msgTimer;

  AppLocalizations? get _l10n => AppLocalizations.of(context);

  @override
  void initState() {
    super.initState();
    _startMessageRotation();
    _boot();
  }

  @override
  void dispose() {
    _msgTimer?.cancel();
    _appBloc.close();
    super.dispose();
  }

  // ---------------- Boot flow ----------------

  Future<void> _boot() async {
    // ✅ Seed DeviceIMEI only if missing
    try {
      final existingImei = await UserDataManager().getImei();
      if (existingImei.isEmpty) {
        final newImei = await _deviceImei.creatrandom();
        if (kDebugMode) {
          debugPrint('DeviceIMEI generated: ${newImei.isNotEmpty}');
        }
      } else {
        if (kDebugMode) {
          debugPrint('DeviceIMEI exists: ${existingImei.isNotEmpty}');
        }
      }
    } catch (e) {
      debugPrint('DeviceIMEI init error: $e');
    }

    // Existing flow
    // _appRespo.getUserStatus();
    _initFcmListeners();

    // 2) Check updates first
    final redirected = await _checkForUpdateAndMaybeRedirect();
    if (redirected || !mounted) return;

    // 3) Continue: trigger user status flow
    _appBloc.add(UserstatusEvent());
  }

  Future<bool> _checkForUpdateAndMaybeRedirect() async {
    try {
      final upgrader = Upgrader(debugLogging: kDebugMode);
      await upgrader.initialize();
      if (!mounted) return false;
      if (upgrader.isUpdateAvailable()) {
        Navigator.pushNamedAndRemoveUntil(
            context, 'updateAppScreen', (_) => false);
        return true;
      }
    } catch (e) {
      debugPrint('Upgrader check failed: $e');
    }
    return false;
  }

  void _initFcmListeners() {
    _firebaseMessaging.requestPermission(alert: true, badge: true, sound: true);

    _firebaseMessaging.getToken().then((t) {
      if (t != null) debugPrint('FCM token: $t');
    });

    FirebaseMessaging.onMessage.listen((m) {
      final body = m.notification?.body;
      if (body != null) debugPrint('onMessage: $body');
    });

    FirebaseMessaging.onMessageOpenedApp.listen((m) {
      final body = m.notification?.body;
      if (body != null) debugPrint('onMessageOpenedApp: $body');
      // handle deep links via m.data if required
    });

    _firebaseMessaging.getInitialMessage().then((m) {
      final category = m?.data['category'] as String?;
      if (category == 'current-location') {
        // handle cold-start deep link if needed
      }
    });

    FirebaseMessaging.onBackgroundMessage(myBackgroundMessageHandler);
  }

  // ---------------- UI helpers ----------------

  void _startMessageRotation() {
    _msgTimer?.cancel();
    _msgTimer = Timer.periodic(const Duration(milliseconds: 1200), (_) {
      if (!mounted) return;
      setState(() => _msgIndex++);
    });
  }

  List<String> _messages(BuildContext context) {
    final l = _l10n;
    final out = <String>[];

    void addMsg(String? text, String emoji) {
      if (text != null && text.trim().isNotEmpty) {
        out.add('$emoji  $text');
      }
    }

    addMsg(l?.loadingCheckingUpdates, '🔄');
    addMsg(l?.loadingVerifyingInformation, '🔍');
    addMsg(l?.loadingSyncingProfile, '🔁');
    addMsg(l?.loadingFetchingStatus, '📡');
    addMsg(l?.loadingSecuringDevice, '🔐');
    addMsg(l?.loadingPreparingDashboard, '🛠️');
    addMsg(l?.loadingAlmostThere, '✨');

    if (out.isEmpty) {
      // No hard-coded strings; fall back to localized "loading" if present.
      final fallback = l?.loading;
      if (fallback != null && fallback.isNotEmpty) {
        out.add('⏳  $fallback');
      } else {
        out.add('⏳'); // last resort, still no hard-coded text
      }
    }
    return out;
  }

  // ---------------- Build ----------------

  @override
  Widget build(BuildContext context) {
    final messages = _messages(context);
    final current = messages[_msgIndex % messages.length];

    return Scaffold(
      body: BlocListener<AppBloc, AppState>(
        bloc: _appBloc,
        listener: (context, state) async {
          if (!mounted) return;

          switch (state) {
            case WelcomeScreenState():
              _goNamed('welcomeScreen');
            case SignUpUserInfoPage1ScreenState():
              _goNamed('signUpUserInfoPage1Screen');
            case FirstKYCScreenState():
              _goNamed('kycWelcomeScreen');
            case Pendingstatus():
              _goNamed('pending');
            case SetPinScreenState():
              _goNamed('setPinScreen');
            case GetUserPinScreenState():
              _goNamed('getPinScreen');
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
                    title: _l10n?.sorryTitle ?? '',
                    subTitle: message,
                    btnText: _l10n?.continueButton ?? '',
                    disableButton: true,
                    onTap: () => Navigator.pop(context),
                  ),
                ),
                (_) => false,
              );

            case OpenScreenstate():
              final url = User.urlweb;
              if (url != null) await _launchInWebView(Uri.parse(url));

            case NoNetworkState():
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => NoNetworkConnectionScreen()),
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
              _goNamed('welcomeScreen');
              break;
          }
        },
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              MainLogoWidget(
                width: MediaQuery.of(context).size.width * 0.7,
                height: 80,
              ),
              SpinKitDualRing(
                size: 50,
                lineWidth: 3,
                color: CustomColor.primaryColor,
              ),
              const SizedBox(height: 14),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 320),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: DynText(
                  current,
                  key: ValueKey<String>(current),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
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
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.inAppWebView);
    }
  }

  void _goNamed(String routeName) {
    Navigator.pushNamedAndRemoveUntil(context, routeName, (_) => false);
  }
}

// --------- FCM background handler (top-level) ---------
@pragma('vm:entry-point')
Future<void> myBackgroundMessageHandler(RemoteMessage message) async {
  final data = message.data;
  if (data.isNotEmpty) {
    debugPrint('BG data category: ${data['category']}');
    if (data['category'] == 'current-location') {
      LocationService().getbgcurruntlocation();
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
