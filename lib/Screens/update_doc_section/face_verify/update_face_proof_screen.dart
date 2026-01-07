import 'dart:convert';

import 'package:gptbanqbusiness/Screens/update_doc_section/bloc/update_doc_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_face_api/flutter_face_api.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

import '../../../translation/dyn_text.dart';
import '../../../widgets/custom_loading/cutom_progress_bar.dart';
import '../../../../../utils/assets.dart';
import '../../../../../utils/input_fields/custom_color.dart';
import '../../../../../utils/user_data_manager.dart';
import '../../../../../widgets/buttons/default_back_button_widget.dart';
import '../../../../../widgets/buttons/primary_button_widget.dart';
import '../../../../../widgets/custom_image_widget.dart';
import '../../../../../widgets/toast/custom_toast.dart';
import '../../../keys/User.dart';
import '../../../l10n/app_localizations.dart';

class UpdateFaceProofScreen extends StatefulWidget {
  const UpdateFaceProofScreen({super.key});

  @override
  State<UpdateFaceProofScreen> createState() => _UpdateFaceProofScreenState();
}

class _UpdateFaceProofScreenState extends State<UpdateFaceProofScreen> {
  final UpdateDocBloc _updateDocBloc = UpdateDocBloc();
  final faceSdk = FaceSDK.instance;

  String status = "nil";
  String livenessStatus = "nil";

  // Kept for pipeline even if not displayed
  MatchFacesImage? image1;
  MatchFacesImage? image2;

  @override
  void initState() {
    super.initState();
    _updateDocBloc.add(KycGetUserImageEvent(uniqueId: User.updateUniqueId));
    _init();
  }

  Future<void> _init() async {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    await _initializeSdk();
    if (!mounted) return;
    setState(() => status = AppLocalizations.of(context)!.faceStatusReady);
  }

  Future<bool> _initializeSdk() async {
    final t = AppLocalizations.of(context)!;
    setState(() => status = t.faceStatusInitializing);
    final lic = await _loadAssetIfExists("assets/regula.license");
    final config = lic != null ? InitConfig(lic) : null;
    final (ok, err) = await faceSdk.initialize(config: config);
    if (!ok) {
      if (!mounted) return false;
      setState(() => status = err?.message ?? t.faceStatusInitFailed);
      debugPrint("${err?.code}: ${err?.message}");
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

  void setImage(Uint8List bytes, ImageType type, int number) {
    setState(() {
      final mf = MatchFacesImage(bytes, type);
      if (number == 1) {
        image1 = mf;
        livenessStatus = "nil";
      } else {
        image2 = mf;
      }
    });
  }

  Future<void> loadImageFromUrl(String url, int number) async {
    try {
      final r = await http.get(Uri.parse(url));
      if (r.statusCode == 200) {
        // Remote profile photo → PRINTED
        setImage(r.bodyBytes, ImageType.PRINTED, number);
      }
    } catch (e) {
      debugPrint('Error loading image from URL: $e');
    }
  }

  // Future<void> startLiveness() async {
  //   final t = AppLocalizations.of(context)!;
  //   try {
  //     setState(() => status = t.faceStatusProcessing);
  //     final result = await faceSdk.startLiveness(
  //       config: LivenessConfig(skipStep: [LivenessSkipStep.ONBOARDING_STEP]),
  //       notificationCompletion: (n) => debugPrint(n.status.toString()),
  //     );
  //     if (result.image == null) {
  //       if (mounted) setState(() => status = t.faceStatusReady);
  //       return;
  //     }
  //
  //     // Save as "live" second image
  //     setImage(result.image!, ImageType.LIVE, 2);
  //     if (!mounted) return;
  //
  //     setState(() => livenessStatus = result.liveness.name.toLowerCase());
  //
  //     final userImageB64 = base64Encode(result.image!);
  //     UserDataManager().similarityImageSave(userImageB64);
  //     // Keep if your backend expects a placeholder similarity:
  //     UserDataManager().similaritySave("90.00");
  //
  //     if (userImageB64.isNotEmpty) {
  //       _updateDocBloc.add(
  //         KycFaceVerifyEvent(
  //           image: userImageB64,
  //           uniqueId: User.updateUniqueId,
  //           docTypeStatus: User.updateDocTypeStatus,
  //         ),
  //       );
  //     } else {
  //       setState(() => status = t.faceSecondImageMissing);
  //       if (mounted) _showToastError();
  //     }
  //   } catch (e) {
  //     if (mounted) {
  //       _showToastError();
  //       setState(() => status = t.faceStatusReady);
  //     }
  //     debugPrint("Error during liveness check: $e");
  //   }
  // }

  void _showToastError() {
    final t = AppLocalizations.of(context)!;
    CustomToast.showError(
      context,
      t.toastSorryTitle,
      t.selfieCaptureError,
    );
  }

  @override
  void dispose() {
    _updateDocBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return BlocListener<UpdateDocBloc, UpdateDocState>(
      bloc: _updateDocBloc,
      listener: (context, state) {
        if (state.kycGetUserImageModel?.status == 0) {
          CustomToast.showError(
              context, t.toastSorryTitle, state.kycGetUserImageModel!.message!);
        }
        if (state.kycGetUserImageModel?.status == 1) {
          final userImageUrl =
              state.kycGetUserImageModel!.profileimage.toString();
          loadImageFromUrl(userImageUrl, 1);
          UserDataManager().similarityUserImageSave(userImageUrl);
        }
        if (state.kycFaceVerifyModel?.status == 1) {
          Navigator.pushNamedAndRemoveUntil(
              context, 'updateDocScreen', (route) => false);
        } else if (state.kycFaceVerifyModel?.status == 0) {
          CustomToast.showError(
              context, t.toastSorryTitle, state.kycFaceVerifyModel!.message!);
        }
      },
      child: Scaffold(
        backgroundColor: CustomColor.scaffoldBg,
        body: SafeArea(
          child: BlocBuilder<UpdateDocBloc, UpdateDocState>(
            bloc: _updateDocBloc,
            builder: (context, state) {
              return ProgressHUD(
                inAsyncCall: state.isloading,
                child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  padding: const EdgeInsets.only(left: 16, right: 16, top: 40),
                  child: Column(
                    children: [
                      Expanded(
                        child: ListView(
                          shrinkWrap: true,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                DefaultBackButtonWidget(onTap: () {
                                  Navigator.pushNamedAndRemoveUntil(context,
                                      'kycStartScreen', (route) => false);
                                }),
                                const SizedBox.shrink(),
                              ],
                            ),
                            const SizedBox(height: 40),
                            _uploadProofIdentity(t),
                          ],
                        ),
                      ),
                      PrimaryButtonWidget(
                        onPressed: () async {
                          try {
                            setState(() => status = t.faceStatusProcessing);
                            final result = await faceSdk.startLiveness(
                              config: LivenessConfig(
                                  skipStep: [LivenessSkipStep.ONBOARDING_STEP]),
                              notificationCompletion: (n) =>
                                  debugPrint(n.status.toString()),
                            );
                            if (result.image == null) {
                              if (mounted) {
                                setState(() => status = t.faceStatusReady);
                              }
                              return;
                            }

                            // Save as "live" second image
                            setImage(result.image!, ImageType.LIVE, 2);
                            if (!mounted) return;

                            setState(() => livenessStatus =
                                result.liveness.name.toLowerCase());

                            final userImageB64 = base64Encode(result.image!);
                            UserDataManager().similarityImageSave(userImageB64);
                            // Keep if your backend expects a placeholder similarity:
                            UserDataManager().similaritySave("90.00");

                            if (userImageB64.isNotEmpty) {
                              _updateDocBloc.add(
                                KycFaceVerifyEvent(
                                  image: userImageB64,
                                  uniqueId: User.updateUniqueId,
                                  docTypeStatus: User.updateDocTypeStatus,
                                ),
                              );
                            } else {
                              setState(() => status = t.faceSecondImageMissing);
                              if (mounted) _showToastError();
                            }
                          } catch (e) {
                            if (mounted) {
                              _showToastError();
                              setState(() => status = t.faceStatusReady);
                            }
                            debugPrint("Error during liveness check: $e");
                          }
                        },
                        buttonText: t.faceStart, // <-- localized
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
    return Center(
      child: Container(
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.0)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.center,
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
            // Status text (only visible while processing)
            DynText(
              status,
              style: GoogleFonts.inter(
                fontSize: 18,
                color: status == t.faceStatusProcessing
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
