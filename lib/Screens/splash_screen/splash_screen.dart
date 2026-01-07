// lib/Screens/splash/splash_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';

import 'package:gptbanqbusiness/l10n/app_localizations.dart';
import 'package:gptbanqbusiness/utils/assets.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:gptbanqbusiness/utils/custom_style.dart';
import 'package:gptbanqbusiness/widgets/logo_widget.dart';

import '../../translation/dyn_text.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), _goToLoader);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _goToLoader() {
    if (!mounted || _navigated) return;
    _navigated = true;
    Navigator.pushReplacementNamed(context, 'loaderScreen');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        top: false,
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
                  width: double.maxFinite,
                  height: double.maxFinite,
                ),
              ),
            ),
            // Tap to start (instant navigation)
            Positioned.fill(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _goToLoader, // instant jump to loader if user taps
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: DynText(
                        AppLocalizations.of(context)?.tapToStart ??
                            'Tap to start',
                        style: CustomStyle.splashTextStyle,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
