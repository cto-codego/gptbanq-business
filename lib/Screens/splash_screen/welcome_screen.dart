import 'package:gptbanqbusiness/Screens/splash_screen/bloc/splash_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../keys/User.dart';
import '../../l10n/app_localizations.dart';
import '../../translation/google_translator.dart';
import '../../translation/language_picker.dart';
import '../../translation/dynamic_translator.dart';
import '../../utils/input_fields/custom_color.dart';
import '../../utils/user_data_manager.dart';
import '../../widgets/buttons/primary_button_widget.dart';
import '../../widgets/buttons/secondary_button_widget.dart';
import '../../widgets/custom_loading/cutom_progress_bar.dart';
import '../../widgets/main_logo_widget.dart';
import '../../widgets/toast/custom_toast.dart';

import 'package:gptbanqbusiness/Config/locale_cubit.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  @override
  void initState() {
    super.initState();

    // ✅ Apply saved locale + predownload model after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _applyDefaultLocaleAndWarmup();
    });
  }

  Future<void> _applyDefaultLocaleAndWarmup() async {
    String? code;
    try {
      code = await UserDataManager().getDefaultLanguage();
    } catch (_) {
      code = User.language;
    }

    if (!mounted || code.trim().isEmpty) return;

    final target = _normalizeToSupported(code);
    final localeCubit = context.read<LocaleCubit>();
    final current = localeCubit.state;

    // ✅ Pre-download/warmup translation model to reduce UI latency later
    try {
      final translator = context.read<DynamicTranslator>();
      await translator.predownloadTargetModel(target.languageCode);
      // optional warmup
      await translator.translateTo(
        'OK',
        target.languageCode,
        detectSource: false,
        sourceBcp47: 'en',
      );
    } catch (_) {
      // ignore (no crash if model fails)
    }

    if (!mounted) return;

    // ✅ Set locale only if different
    if (current.languageCode != target.languageCode) {
      localeCubit.setLocale(target);
    }
  }

  Locale _normalizeToSupported(String code) {
    final lang = code.split(RegExp(r'[_-]')).first.toLowerCase();
    if (GoogleTranslator.supportedLanguages.containsKey(lang)) {
      return Locale(lang);
    }
    return const Locale('en');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: CustomColor.scaffoldBg,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: LanguagePickerAction(),
          ),
        ],
      ),
      body: BlocListener<SplashBloc, SplashState>(
        listener: (context, state) {
          if (state.statusModel?.status == 1) {
            CustomToast.showSuccess(
              context,
              AppLocalizations.of(context)!.toastHey,
              state.statusModel!.message!,
            );
          } else if (state.statusModel?.status == 0) {
            CustomToast.showError(
              context,
              AppLocalizations.of(context)!.toastSorry,
              state.statusModel!.message!,
            );
          }
        },
        child: BlocBuilder<SplashBloc, SplashState>(
          builder: (context, state) {
            return SafeArea(
              child: ProgressHUD(
                inAsyncCall: state.isLoading,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 30),
                          child: MainLogoWidget(width: double.maxFinite),
                        ),
                      ),
                      const SizedBox(height: 24),
                      PrimaryButtonWidget(
                        onPressed: () => Navigator.pushNamed(context, 'login'),
                        buttonText:
                            AppLocalizations.of(context)?.loginButtonText ??
                                'Log In',
                      ),
                      // SecondaryButtonWidget(
                      //   onPressed: () =>
                      //       Navigator.pushNamed(context, 'signUpScreen'),
                      //   buttonText:
                      //       AppLocalizations.of(context)?.signUpButtonText ??
                      //           'Sign Up',
                      //   apiBackgroundColor: CustomColor.whiteColor,
                      // ),
                      const SizedBox(height: 20),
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
