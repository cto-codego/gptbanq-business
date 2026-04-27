import 'dart:convert';

import 'package:gptbanqbusiness/utils/assets.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:gptbanqbusiness/widgets/custom_image_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_face_api/flutter_face_api.dart';

import '../../../../cutom_weidget/cutom_progress_bar.dart';
import '../../utils/custom_style.dart';
import '../../widgets/buttons/default_back_button_widget.dart';
import '../../widgets/buttons/primary_button_widget.dart';
import '../../widgets/main_logo_widget.dart';
import '../../widgets/toast/custom_toast.dart';
import 'bloc/crypto_bloc.dart';

class CryptoWithdrawFaceVerifyScreen extends StatefulWidget {
  final String uniqueId;
  final String message;

  const CryptoWithdrawFaceVerifyScreen({
    super.key,
    required this.uniqueId,
    required this.message,
  });

  @override
  State<CryptoWithdrawFaceVerifyScreen> createState() =>
      _CryptoWithdrawFaceVerifyScreenState();
}

class _CryptoWithdrawFaceVerifyScreenState
    extends State<CryptoWithdrawFaceVerifyScreen> {
  final CryptoBloc _cryptoBloc = CryptoBloc();
  final faceSdk = FaceSDK.instance;

  MatchFacesImage? image1; // profile
  MatchFacesImage? image2; // live selfie
  String _status = "";

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    if (!await _initializeSdk()) return;
    // await _loadImageFromUrl(widget.profileImage, 1);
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

  // Future<void> _loadImageFromUrl(String url, int number) async {
  //   try {
  //     final r = await http.get(Uri.parse(url));
  //     if (r.statusCode == 200) {
  //       _setImage(r.bodyBytes, ImageType.PRINTED, number);
  //     }
  //   } catch (e) {
  //     debugPrint('Error loading image from URL: $e');
  //   }
  // }

  // void _setImage(Uint8List bytes, ImageType type, int number) {
  //   setState(() {
  //     final mf = MatchFacesImage(bytes, type);
  //     if (number == 1) {
  //       image1 = mf;
  //     } else {
  //       image2 = mf;
  //     }
  //   });
  // }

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
      _cryptoBloc.add(
        CryptoWithdrawVerifyFaceBioEvent(
          uniqueId: widget.uniqueId,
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
    _cryptoBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CryptoBloc, CryptoState>(
      bloc: _cryptoBloc,
      listener: (context, state) {
        if (state.faceBioModel?.status == 1) {
          CustomToast.showSuccess(
              context, "Hey!", state.faceBioModel!.message!);

          Navigator.pushNamedAndRemoveUntil(
              context, 'cryptoScreen', (route) => false);
        } else if (state.faceBioModel?.status == 2) {
          CustomToast.showError(
              context, "Sorry!", state.faceBioModel!.message!);

          Navigator.pushNamedAndRemoveUntil(
              context, 'cryptoScreen', (route) => false);
        } else if (state.faceBioModel?.status == 0) {
          CustomToast.showError(
              context, "Sorry!", state.faceBioModel!.message!);

          Navigator.pushNamedAndRemoveUntil(
              context, 'cryptoScreen', (route) => false);
        }
      },
      child: Scaffold(
        backgroundColor: CustomColor.scaffoldBg,
        body: SafeArea(
          child: BlocBuilder<CryptoBloc, CryptoState>(
            bloc: _cryptoBloc,
            builder: (context, state) {
              return ProgressHUD(
                inAsyncCall: state.isloading,
                child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  padding: const EdgeInsets.only(left: 16, right: 16, top: 0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          DefaultBackButtonWidget(onTap: () {
                            Navigator.pop(context);
                          }),
                          Container()
                        ],
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            const MainLogoWidget(height: 100, width: 150),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 40),
                              child: CustomImageWidget(
                                imagePath: StaticAssets.fingerprint,
                                imageType: 'svg',
                              ),
                            ),
                            Text("Let's Verify facial biometric",
                                textAlign: TextAlign.center,
                                style: CustomStyle.loginTitleStyle),
                            const SizedBox(height: 20),
                            Text(widget.message,
                                textAlign: TextAlign.center,
                                style: CustomStyle.loginSubTitleStyle),
                            const SizedBox(height: 10),
                          ],
                        ),
                      ),
                      PrimaryButtonWidget(
                        onPressed:
                            _status == "Processing..." ? null : _startLiveness,
                        buttonText: 'Continue',
                      ),
                      // Padding(
                      //   padding: const EdgeInsets.all(8.0),
                      //   child: Text(
                      //     _status,
                      //     textAlign: TextAlign.center,
                      //     style: GoogleFonts.inter(
                      //       fontSize: 18,
                      //       color: _status == "Processing..."
                      //           ? CustomColor.black
                      //           : Colors.transparent,
                      //     ),
                      //   ),
                      // ),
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
}
