import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_face_api/flutter_face_api.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../translation/dyn_text.dart';
import '../../../../utils/assets.dart';
import '../../../../utils/input_fields/custom_color.dart';
import '../../../../utils/user_data_manager.dart';
import '../../../../widgets/buttons/default_back_button_widget.dart';
import '../../../../widgets/buttons/primary_button_widget.dart';
import '../../../../widgets/custom_image_widget.dart';
import '../../../../widgets/custom_loading/cutom_progress_bar.dart';
import '../../../../widgets/toast/custom_toast.dart';
import '../../bloc/signup_bloc.dart';

// ✅ localization only
import '../../../../l10n/app_localizations.dart';

class FaceProofScreen extends StatefulWidget {
  const FaceProofScreen({super.key});

  @override
  State<FaceProofScreen> createState() => _FaceProofScreenState();
}

class _FaceProofScreenState extends State<FaceProofScreen> {
  final SignupBloc _kycFaceVerifyBloc = SignupBloc();
  final faceSdk = FaceSDK.instance;

  String status = "nil";

  Image uiImage1 = Image.asset('images/portrait.png');
  Image uiImage2 = Image.asset('images/portrait.png');

  MatchFacesImage? image1;
  MatchFacesImage? image2;

  @override
  void initState() {
    super.initState();
    _kycFaceVerifyBloc.add(KycGetUserImageEvent());
    _init();
  }

  Future<void> _init() async {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    if (!await _initializeSdk()) return;
    if (!mounted) return;
    setState(() => status = "Ready");
  }

  Future<bool> _initializeSdk() async {
    setState(() => status = "Initializing...");
    final lic = await _loadAssetIfExists("assets/regula.license");
    final config = lic != null ? InitConfig(lic) : null;
    final (ok, err) = await faceSdk.initialize(config: config);
    if (!ok) {
      if (!mounted) return false;
      setState(() => status = err?.message ?? "Init failed");
    }
    return ok;
  }

  Future<ByteData?> _loadAssetIfExists(String path) async {
    try {
      return await rootBundle.load(path);
    } catch (_) {
      return null;
    }
  }

  Future<void> startLiveness() async {
    try {
      setState(() => status = "Processing...");
      final result = await faceSdk.startLiveness(
        config: LivenessConfig(skipStep: [LivenessSkipStep.ONBOARDING_STEP]),
      );

      if (result.image == null) {
        if (!mounted) return;
        setState(() => status = "Ready");
        return;
      }

      final userImageB64 = base64Encode(result.image!);
      UserDataManager().similarityImageSave(userImageB64);
      UserDataManager().similaritySave("90.00");

      _kycFaceVerifyBloc.add(KycFaceVerifyEvent(image: userImageB64));
      if (mounted) setState(() => status = "Ready");
    } catch (_) {
      if (mounted) {
        _showToastError();
        setState(() => status = "Ready");
      }
    }
  }

  void _showToastError() {
    CustomToast.showError(
      context,
      "Sorry!",
      "Can't get your Selfie Properly, Please try again",
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return BlocListener<SignupBloc, SignupState>(
      bloc: _kycFaceVerifyBloc,
      listener: (context, state) {
        if (state.kycFaceVerifyModel?.status == 1) {
          Navigator.pushNamedAndRemoveUntil(
              context, 'kycStartScreen', (route) => false);
        }
      },
      child: Scaffold(
        backgroundColor: CustomColor.scaffoldBg,
        body: SafeArea(
          child: BlocBuilder<SignupBloc, SignupState>(
            bloc: _kycFaceVerifyBloc,
            builder: (context, state) {
              return ProgressHUD(
                inAsyncCall: state.isloading,
                child: Container(
                  padding: const EdgeInsets.only(left: 16, right: 16, top: 40),
                  child: Column(
                    children: [
                      Expanded(
                        child: ListView(
                          children: [
                            Row(
                              children: [
                                DefaultBackButtonWidget(onTap: () {
                                  Navigator.pushNamedAndRemoveUntil(
                                      context, 'kycStartScreen', (route) => false);
                                }),
                              ],
                            ),
                            const SizedBox(height: 40),
                            _uploadProofIdentity(t),
                          ],
                        ),
                      ),
                      PrimaryButtonWidget(
                        onPressed: startLiveness,
                        buttonText: t.commonStart,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _uploadProofIdentity(AppLocalizations t) {
    return Column(
      children: [
        CustomImageWidget(
          imagePath: StaticAssets.biometricImage,
          imageType: "svg",
          height: 250,
        ),
        DynText(
          t.biometricTitle,
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: 26,
            fontWeight: FontWeight.w600,
            color: CustomColor.black,
          ),
        ),
        DynText(
          t.biometricSubTitle,
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: CustomColor.subtitleTextColor,
          ),
        ),
        DynText(
          status,
          style: GoogleFonts.inter(fontSize: 18),
        ),
      ],
    );
  }
}
