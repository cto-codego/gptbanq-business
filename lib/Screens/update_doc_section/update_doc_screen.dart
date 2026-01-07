import 'dart:async';
import 'package:gptbanqbusiness/Screens/update_doc_section/bloc/update_doc_bloc.dart';
import 'package:gptbanqbusiness/Screens/update_doc_section/bloc/update_doc_repo.dart';
import 'package:gptbanqbusiness/widgets/custom_loading/cutom_progress_bar.dart';
import 'package:gptbanqbusiness/utils/assets.dart';
import 'package:gptbanqbusiness/widgets/custom_image_widget.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../keys/User.dart';
import '../../../utils/input_fields/custom_color.dart';
import '../../../widgets/buttons/primary_button_widget.dart';
import '../../../widgets/main_logo_widget.dart';

// NEW: localization import
import '../../l10n/app_localizations.dart';
import '../../translation/dyn_text.dart';

class UpdateDocScreen extends StatefulWidget {
  const UpdateDocScreen({super.key});

  @override
  State<UpdateDocScreen> createState() => _UpdateDocScreenState();
}

class _UpdateDocScreenState extends State<UpdateDocScreen> {
  bool completed = false;

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  final UpdateDocBloc _updateDocBloc = UpdateDocBloc();
  UpdateDocRepo updateDocRepo = UpdateDocRepo();

  String message = "";
  Color idProofIconColor = CustomColor.kycContainerBgColor;
  String idProofTick = StaticAssets.arrowRight;
  String idProofMessage = ""; // localized below
  Color addressProofIconColor = CustomColor.kycContainerBgColor;
  String addressProofTick = StaticAssets.arrowRight;
  String addressProofMessage = ""; // localized below
  Color selfieIconColor = CustomColor.kycContainerBgColor;
  String selfieTick = StaticAssets.arrowRight;
  String selfieMessage = ""; // localized below
  int updateDocStatus = User.updateDocStatus;

  int docStatusCheck = 0;
  int docTypeStatusCheck = 4;
  String userUniqueId = "";

  Timer? _statusTimer;

  @override
  void initState() {
    super.initState();
    _updateDocBloc.add(UpdateDocCheckStatusEvent());
  }

  void _startStatusTimer() {
    if (_statusTimer != null && _statusTimer!.isActive) return;
    _statusTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      _updateDocBloc.add(UpdateDocCheckStatusEvent());
      debugPrint('API called every 1 minute because docStatus == 1');
    });
  }

  void _stopStatusTimer() {
    _statusTimer?.cancel();
    _statusTimer = null;
  }

  @override
  void dispose() {
    _stopStatusTimer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    // set localized default messages once per build
    idProofMessage = t.resubmitIdProof;
    addressProofMessage = t.resubmitAddressProof;
    selfieMessage = t.resubmitSelfie;

    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      resizeToAvoidBottomInset: false,
      body: BlocListener(
        bloc: _updateDocBloc,
        listener: (context, UpdateDocState state) async {
          if (state.updateDocCheckModel?.status == 1) {
            setState(() {
              docStatusCheck =
                  state.updateDocCheckModel!.updateDocData!.docStatus!;
              docTypeStatusCheck =
                  state.updateDocCheckModel!.updateDocData!.docTypeStatus!;
              userUniqueId =
                  state.updateDocCheckModel!.updateDocData!.uniqueId!;
              User.updateUniqueId =
                  state.updateDocCheckModel!.updateDocData!.uniqueId!;
              User.updateDocTypeStatus = state
                  .updateDocCheckModel!.updateDocData!.docTypeStatus!
                  .toString();
            });
          }

          if (state.updateDocCheckModel?.updateDocData!.docStatus == 1) {
            _startStatusTimer();
          } else if (state.updateDocCheckModel?.updateDocData!.docStatus == 3) {
            Navigator.pushNamedAndRemoveUntil(
                context, 'dashboard', (route) => false);
          }
        },
        child: BlocBuilder(
          bloc: _updateDocBloc,
          builder: (context, UpdateDocState state) {
            return ProgressHUD(
              inAsyncCall: state.isloading,
              child: Container(
                width: double.maxFinite,
                height: double.maxFinite,
                padding: const EdgeInsets.only(left: 16, right: 16, top: 30),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    docStatusCheck == 1
                        ? Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Center(
                                  child: MainLogoWidget(
                                      width: 250.w, height: 120.h),
                                ),
                                const SizedBox(height: 42),
                                if (state.updateDocCheckModel?.updateDocData
                                        ?.message !=
                                    null)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10),
                                    child: DynText(
                                      state.updateDocCheckModel!.updateDocData!
                                          .message!,
                                      maxLines: 5,
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.inter(
                                        color: Colors.black,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          )
                        : Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 50),
                                  Center(
                                    child: MainLogoWidget(
                                        width: 250.w, height: 120.h),
                                  ),
                                  DynText(
                                    t.updateDocTitle,
                                    textAlign: TextAlign.left,
                                    style: GoogleFonts.inter(
                                      color: CustomColor.black,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  DynText(
                                    t.updateDocSubTitle,
                                    textAlign: TextAlign.left,
                                    style: GoogleFonts.inter(
                                      color: CustomColor
                                          .primaryInputHintBorderColor,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // ID proof
                                  if ((docStatusCheck == 0 ||
                                          docStatusCheck == 2) &&
                                      docTypeStatusCheck == 1)
                                    Container(
                                      alignment: Alignment.center,
                                      margin: const EdgeInsets.symmetric(
                                          vertical: 5),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 10),
                                      decoration: BoxDecoration(
                                        color: idProofIconColor,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: CustomColor
                                              .primaryInputHintBorderColor,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Expanded(
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                CustomImageWidget(
                                                  imagePath: StaticAssets.icDoc,
                                                  imageType: 'svg',
                                                  height: 25,
                                                ),
                                                const SizedBox(width: 5),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      DynText(
                                                        t.identityDocuments,
                                                        maxLines: 1,
                                                        style:
                                                            GoogleFonts.inter(
                                                          color:
                                                              CustomColor.black,
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                      DynText(
                                                        idProofMessage,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style:
                                                            GoogleFonts.inter(
                                                          color: CustomColor
                                                              .primaryInputHintBorderColor,
                                                          fontSize: 13,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          CustomImageWidget(
                                            imagePath: idProofTick,
                                            imageType: 'svg',
                                            height: 20,
                                          ),
                                        ],
                                      ),
                                    ),

                                  // Address proof
                                  if ((docStatusCheck == 0 ||
                                          docStatusCheck == 2) &&
                                      docTypeStatusCheck == 2)
                                    Container(
                                      alignment: Alignment.center,
                                      margin: const EdgeInsets.symmetric(
                                          vertical: 5),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 10),
                                      decoration: BoxDecoration(
                                        color: addressProofIconColor,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: CustomColor
                                              .primaryInputHintBorderColor,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Expanded(
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                CustomImageWidget(
                                                  imagePath:
                                                      StaticAssets.addressProof,
                                                  imageType: 'svg',
                                                  height: 25,
                                                ),
                                                const SizedBox(width: 5),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      DynText(
                                                        t.addressProof,
                                                        maxLines: 1,
                                                        style:
                                                            GoogleFonts.inter(
                                                          color:
                                                              CustomColor.black,
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                      DynText(
                                                        addressProofMessage,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style:
                                                            GoogleFonts.inter(
                                                          color: CustomColor
                                                              .primaryInputHintBorderColor,
                                                          fontSize: 13,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          CustomImageWidget(
                                            imagePath: addressProofTick,
                                            imageType: 'svg',
                                            height: 20,
                                          ),
                                        ],
                                      ),
                                    ),

                                  // Selfie
                                  if ((docStatusCheck == 0 ||
                                          docStatusCheck == 2) &&
                                      (docTypeStatusCheck == 3 ||
                                          docTypeStatusCheck == 1))
                                    Container(
                                      alignment: Alignment.center,
                                      margin: const EdgeInsets.symmetric(
                                          vertical: 5),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 10),
                                      decoration: BoxDecoration(
                                        color: selfieIconColor,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: CustomColor
                                              .primaryInputHintBorderColor,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Expanded(
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                CustomImageWidget(
                                                  imagePath:
                                                      StaticAssets.selfie,
                                                  imageType: 'svg',
                                                  height: 25,
                                                ),
                                                const SizedBox(width: 5),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      DynText(
                                                        t.selfies,
                                                        maxLines: 1,
                                                        style:
                                                            GoogleFonts.inter(
                                                          color:
                                                              CustomColor.black,
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                      DynText(
                                                        selfieMessage,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style:
                                                            GoogleFonts.inter(
                                                          color: CustomColor
                                                              .primaryInputHintBorderColor,
                                                          fontSize: 13,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          CustomImageWidget(
                                            imagePath: selfieTick,
                                            imageType: 'svg',
                                            height: 20,
                                          ),
                                        ],
                                      ),
                                    ),

                                  if ((state.updateDocCheckModel?.updateDocData
                                              ?.message?.isNotEmpty ??
                                          false) &&
                                      docStatusCheck != 2)
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if (state.updateDocCheckModel!
                                            .updateDocData!.message!.isNotEmpty)
                                          SizedBox(
                                            width: 30,
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 4,
                                                      horizontal: 5),
                                              child: CustomImageWidget(
                                                imagePath: StaticAssets.info,
                                                imageType: 'svg',
                                                height: 13,
                                              ),
                                            ),
                                          ),
                                        Expanded(
                                          child: DynText(
                                            state.updateDocCheckModel!
                                                .updateDocData!.message!,
                                            textAlign: TextAlign.start,
                                            style: GoogleFonts.inter(
                                              color: const Color(0xff393939),
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                  if (docStatusCheck == 2)
                                    Container(
                                      margin: const EdgeInsets.only(top: 20),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(52.58),
                                        color: CustomColor.errorColor
                                            .withValues(alpha:0.2),
                                        border: Border.all(
                                            color: CustomColor.whiteColor,
                                            width: 2),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Container(
                                            margin: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 10),
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: CustomColor.errorColor,
                                            ),
                                            child: CustomImageWidget(
                                              imagePath: StaticAssets.warning,
                                              imageType: 'svg',
                                              height: 16,
                                            ),
                                          ),
                                          Expanded(
                                            child: Padding(
                                              padding: const EdgeInsets.all(12),
                                              child: DynText(
                                                state
                                                        .updateDocCheckModel!
                                                        .updateDocData!
                                                        .rejectedReason ??
                                                    '',
                                                textAlign: TextAlign.left,
                                                style: GoogleFonts.inter(
                                                  color: CustomColor.errorColor,
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                ),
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
                    if (docStatusCheck == 0 || docStatusCheck == 2)
                      PrimaryButtonWidget(
                        onPressed: () {
                          if (docTypeStatusCheck == 1) {
                            Navigator.pushNamedAndRemoveUntil(context,
                                'updateIdProofScreen', (route) => false);
                          } else if (docTypeStatusCheck == 2) {
                            Navigator.pushNamedAndRemoveUntil(context,
                                'updateAddressProofScreen', (route) => false);
                          } else if (docTypeStatusCheck == 3) {
                            Navigator.pushNamedAndRemoveUntil(context,
                                'updateFaceProofScreen', (route) => false);
                          } else {
                            Navigator.pushNamedAndRemoveUntil(
                                context, '/', (route) => false);
                          }
                        },
                        buttonText: t.continueButton,
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
