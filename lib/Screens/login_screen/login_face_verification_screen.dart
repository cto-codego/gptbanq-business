import 'dart:convert';

import 'package:gptbanqbusiness/Screens/Sign_up_screens/bloc/signup_bloc.dart';
import 'package:gptbanqbusiness/utils/assets.dart';
import 'package:gptbanqbusiness/widgets/custom_image_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_face_api/flutter_face_api.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

import '../../../../cutom_weidget/cutom_progress_bar.dart';
import '../../utils/input_fields/custom_color.dart';
import '../../utils/user_data_manager.dart';
import '../../widgets/buttons/primary_button_widget.dart';
import '../../widgets/toast/custom_toast.dart';

class LoginFaceVerificationScreen extends StatefulWidget {
  final String profileImage;
  final String token;
  final String userId;
  final String message;

  const LoginFaceVerificationScreen(
      {super.key,
      required this.profileImage,
      required this.token,
      required this.userId,
      required this.message});

  @override
  State<LoginFaceVerificationScreen> createState() =>
      _LoginFaceVerificationScreenState();
}

class _LoginFaceVerificationScreenState
    extends State<LoginFaceVerificationScreen> {
  final SignupBloc _signupBloc = SignupBloc();
  final faceSdk = FaceSDK.instance;

  MatchFacesImage? image1; // profile
  MatchFacesImage? image2; // live selfie
  String _similarity = "nil";
  String _status = "";

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    if (!await _initializeSdk()) return;
    await _loadImageFromUrl(widget.profileImage, 1);
  }

  Future<bool> _initializeSdk() async {
    final lic = await _loadAssetIfExists("assets/regula.license");
    final config = lic != null ? InitConfig(lic) : null;
    final (ok, err) = await faceSdk.initialize(config: config);
    if (!ok) debugPrint("${err?.code}: ${err?.message}");
    return ok;
  }

  Future<ByteData?> _loadAssetIfExists(String path) async {
    try {
      return await rootBundle.load(path);
    } catch (_) {
      return null;
    }
  }

  void _setImage(Uint8List bytes, ImageType type, int number) {
    setState(() {
      final mf = MatchFacesImage(bytes, type);
      if (number == 1) {
        image1 = mf;
      } else {
        image2 = mf;
      }
    });
  }

  Future<void> _loadImageFromUrl(String url, int number) async {
    try {
      final r = await http.get(Uri.parse(url));
      if (r.statusCode == 200) {
        _setImage(r.bodyBytes, ImageType.PRINTED, number);
      }
    } catch (e) {
      debugPrint('Error loading image from URL: $e');
    }
  }

  Future<void> _startLiveness() async {
    try {
      setState(() => _status = "Processing...");
      final result = await faceSdk.startLiveness(
        config: LivenessConfig(skipStep: [LivenessSkipStep.ONBOARDING_STEP]),
        notificationCompletion: (n) => debugPrint(n.status.toString()),
      );

      if (result.image == null) {
        if (mounted) setState(() => _status = "nil");
        return;
      }

      // ✅ Convert the live image to Base64 correctly
      final userImageB64 = base64Encode(result.image!);

      // ✅ Trigger your backend verification API through Bloc
      _signupBloc.add(
        LoginRequestVerifyFaceBioEvent(
          userImage: userImageB64.isNotEmpty
              ? "data:image/png;base64,$userImageB64"
              : "",
          similarity: "90",
        ),
      );

      if (mounted) setState(() => _status = "nil");
    } catch (e) {
      if (mounted) setState(() => _status = "nil");
      debugPrint("Liveness error: $e");
    }
  }

  @override
  void dispose() {
    _signupBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SignupBloc, SignupState>(
      bloc: _signupBloc,
      listener: (context, state) {
        // if (state.logoutModel?.status == 1) {
        //   Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
        // }
        //
        // if (state.logoutModel?.status == 1) {
        //   Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
        // }

        if (state.faceBioModel?.status == 1) {
          Navigator.pushNamedAndRemoveUntil(
              context, 'setPinScreen', (route) => false);
        } else if (state.faceBioModel?.status == 2) {
          CustomToast.showError(
              context, "Sorry!", state.faceBioModel!.message!);
        } else if (state.faceBioModel?.status == 0) {
          CustomToast.showError(
              context, "Sorry!", state.faceBioModel!.message!);
          UserDataManager().clearUserSessionData();

          Navigator.pushNamedAndRemoveUntil(context, 'login', (route) => false);
        }
      },
      child: Scaffold(
        backgroundColor: CustomColor.scaffoldBg,
        body: SafeArea(
          child: BlocBuilder<SignupBloc, SignupState>(
            bloc: _signupBloc,
            builder: (context, state) {
              return ProgressHUD(
                inAsyncCall: state.isloading,
                child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  padding: const EdgeInsets.only(left: 25, right: 25, top: 40),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(height: 15),
                      Text(
                        "Let's Verify Your Biometric",
                        style: GoogleFonts.inter(
                          fontSize: 25,
                          fontWeight: FontWeight.w500,
                          color: CustomColor.black,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        widget.message,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: CustomColor.black,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: ListView(
                          shrinkWrap: true,
                          children: [
                            const SizedBox(height: 40),
                            _uploadProofIdentity(),
                          ],
                        ),
                      ),
                      PrimaryButtonWidget(
                        onPressed:
                            _status == "Processing..." ? null : _startLiveness,
                        buttonText: 'Continue',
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

  Widget _uploadProofIdentity() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.0)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            CustomImageWidget(
              imagePath: StaticAssets.biometricImage,
              imageType: 'svg',
              height: 300,
            ),
            Text(
              _similarity,
              style: TextStyle(
                fontSize: 18,
                color: _similarity == "Processing..."
                    ? Colors.black
                    : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
