import 'dart:io';

import 'package:gptbanqbusiness/widgets/custom_loading/cutom_progress_bar.dart';
import 'package:gptbanqbusiness/utils/custom_scroll_behavior.dart';
import 'package:gptbanqbusiness/utils/user_data_manager.dart';
import 'package:gptbanqbusiness/utils/validator.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:local_auth/local_auth.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../l10n/app_localizations.dart';
import '../../translation/dyn_text.dart';

class CardPinVerifyScreen extends StatefulWidget {
  const CardPinVerifyScreen({super.key});

  @override
  _TransactionPinVerifyScreenState createState() =>
      _TransactionPinVerifyScreenState();
}

class _TransactionPinVerifyScreenState extends State<CardPinVerifyScreen> {
  int secondsCountDown = 60;
  TextEditingController controller = TextEditingController(text: "");
  String thisText = "";
  int pinLength = 4;
  bool hasError = false;
  String? errorMessage;

  final TextEditingController _pinEditingController =
  TextEditingController(text: '');

  final LocalAuthentication _localAuthentication = LocalAuthentication();

  bool _didInitBiometric = false;

  // ---------------- BIOMETRICS ----------------

  Future<void> getIsUsingBiometricAuth(String reason) async {
    final isBioMetric = await UserDataManager().getIsUsingBiometricAuth();
    if (isBioMetric == '1') {
      await _authorizeNow(reason);
    }
  }

  Future<void> _authorizeNow(String reason) async {
    final canCheckBiometrics = await _localAuthentication.canCheckBiometrics;
    FocusScope.of(context).unfocus();
    if (!canCheckBiometrics) return;

    final availableBiometricTypes =
    await _localAuthentication.getAvailableBiometrics();

    Future<void> authFlow() async {
      final ok = await _localAuthentication.authenticate(
        localizedReason: reason, // ✅ localized, no Strings.SCAN_TOUCH_ID
        options: const AuthenticationOptions(stickyAuth: true),
      );
      if (ok && mounted) Navigator.pop(context, true);
    }

    if (Platform.isIOS) {
      if (availableBiometricTypes.contains(BiometricType.strong) ||
          availableBiometricTypes.contains(BiometricType.face) ||
          availableBiometricTypes.contains(BiometricType.fingerprint)) {
        await authFlow();
      }
    } else if (Platform.isAndroid) {
      if (availableBiometricTypes.contains(BiometricType.face) ||
          availableBiometricTypes.contains(BiometricType.strong) ||
          availableBiometricTypes.contains(BiometricType.fingerprint)) {
        await authFlow();
      }
    }
  }

  // ---------------- LIFECYCLE ----------------

  @override
  void initState() {
    super.initState();
    _pinEditingController.addListener(() {
      debugPrint('controller execute. pin:${_pinEditingController.text}');
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didInitBiometric) return;
    final t = AppLocalizations.of(context)!;
    // Kick off biometric auth only after Localizations are available.
    getIsUsingBiometricAuth(t.scanTouchId);
    _didInitBiometric = true;
  }

  @override
  void dispose() {
    _pinEditingController.dispose();
    controller.dispose();
    super.dispose();
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xffFAFAFA),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: ProgressHUD(
            inAsyncCall: false,
            child: SizedBox(
              height: double.maxFinite,
              child: Column(
                children: [
                  Container(
                    margin: const EdgeInsets.only(right: 20, left: 20, top: 50),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        InkWell(
                          onTap: () => Navigator.pop(context),
                          child: SizedBox(
                            width: 30,
                            child: Image.asset('images/backarrow.png'),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: DynText(
                              t.cardPinVerifyTitle,
                              style: GoogleFonts.inter(
                                color: Colors.black,
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 30),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SizedBox(
                      height: MediaQuery.of(context).size.height,
                      child: ScrollConfiguration(
                        behavior: CustomScrollBehavior(),
                        child: ListView(
                          physics: const ScrollPhysics(),
                          children: [
                            Container(
                              padding:
                              const EdgeInsets.only(left: 30, right: 30),
                              child: Column( // ← avoid nested ListView
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  const SizedBox(height: 46),
                                  DynText(
                                    t.cardPinVerifySubtitle,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      color: Colors.black,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 37),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Center(
                                      child: PinCodeTextField(
                                        appContext: context,
                                        pastedTextStyle: GoogleFonts.inter(
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                        length: 4,
                                        obscureText: true,
                                        textStyle: GoogleFonts.inter(
                                          color: Colors.black,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 16,
                                        ),
                                        blinkWhenObscuring: true,
                                        backgroundColor: Colors.transparent,
                                        animationType: AnimationType.fade,
                                        autoUnfocus: true,
                                        autoFocus: true,
                                        validator: (value) =>
                                            Validator.validateValues(
                                              value: value,
                                              context: context,
                                            ),
                                        pinTheme: PinTheme(
                                          shape: PinCodeFieldShape.box,
                                          disabledColor: Colors.transparent,
                                          activeColor: Colors.black,
                                          selectedColor: Colors.black,
                                          inactiveColor: Colors.black,
                                          inactiveFillColor:
                                          Colors.transparent,
                                          selectedFillColor:
                                          Colors.transparent,
                                          fieldOuterPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 4,
                                          ),
                                          borderWidth: 1,
                                          borderRadius:
                                          BorderRadius.circular(15),
                                          fieldHeight: 45,
                                          fieldWidth: 45,
                                          activeFillColor: Colors.transparent,
                                        ),
                                        cursorColor: Colors.white,
                                        animationDuration:
                                        const Duration(milliseconds: 300),
                                        enableActiveFill: true,
                                        controller: _pinEditingController,
                                        keyboardType: TextInputType.number,
                                        mainAxisAlignment:
                                        MainAxisAlignment.center,
                                        onCompleted: (v) async {
                                          if (_pinEditingController
                                              .text.length ==
                                              4) {
                                            final userPin =
                                            await UserDataManager()
                                                .getPin();
                                            if (userPin ==
                                                _pinEditingController.text) {
                                              if (mounted) {
                                                Navigator.pop(context, true);
                                              }
                                            } else {
                                              if (!mounted) return;
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                  content: DynText(
                                                    t.cardPinVerifyMismatch,
                                                  ),
                                                ),
                                              );
                                            }
                                          }
                                        },
                                        onChanged: (value) {},
                                        enablePinAutofill: false,
                                        errorTextMargin:
                                        const EdgeInsets.only(top: 10),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
