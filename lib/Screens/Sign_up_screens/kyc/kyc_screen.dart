// ignore_for_file: unused_field


import 'package:gptbanqbusiness/utils/assets.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:gptbanqbusiness/widgets/custom_image_widget.dart';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:io';

import '../../../Config/bloc/app_bloc.dart';
import '../../../Config/bloc/app_respotary.dart';
import '../../../Models/kyc/kyc_document_type_model.dart';
import '../../../translation/dyn_text.dart';
import '../../../widgets/custom_loading/cutom_progress_bar.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/user_data_manager.dart';
import '../../../widgets/toast/custom_toast.dart';
import '../bloc/signup_bloc.dart';
import 'id_verify/capture_view_front_screen.dart';
import 'passport_verify/passport_view_screen.dart';

class KycScreen extends StatefulWidget {
  const KycScreen({super.key});

  @override
  State<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends State<KycScreen> {
  final TextEditingController _selectCardController = TextEditingController();

  final SignupBloc _kycScreenBloc = SignupBloc();
  AppRespo appRespo = AppRespo();
  final AppBloc _appBloc = AppBloc();

  String? _selectedCard;
  List<String> _cardTypes = [];

  late CameraController _controller;
  late Future<void> _initializeControllerFuture;
  String? _frontImagePath;
  String? _backImagePath;
  String? _passportImagePath;
  String? _selfiePhoto;
  File? idCapture;

  @override
  void initState() {
    super.initState();
    appRespo.getUserStatus();
    _appBloc.add(UserstatusEvent());
    _kycScreenBloc.add(KycDocumentTypeEvent());
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    final firstCamera = cameras.first;

    _controller = CameraController(
      firstCamera,
      ResolutionPreset.medium,
      imageFormatGroup:
      Platform.isIOS ? ImageFormatGroup.yuv420 : ImageFormatGroup.bgra8888,
    );

    _initializeControllerFuture = _controller.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void takePicture(String side) async {
    try {
      await _initializeControllerFuture;
      final XFile image = await _controller.takePicture();

      if (side == 'front') {
        setState(() => _frontImagePath = image.path);
      } else if (side == 'back') {
        setState(() => _backImagePath = image.path);
      } else if (side == 'passport') {
        setState(() => _passportImagePath = image.path);
      }
    } catch (e) {
      debugPrint('Error taking picture: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return BlocListener(
      bloc: _kycScreenBloc,
      listener: (context, SignupState state) {
        if (state.kycDocumentTypeModel?.status == 0) {
          CustomToast.showError(context, "Sorry!", state.statusModel!.message!);
        } else if (state.kycDocumentTypeModel?.status == 1) {
          setState(() {
            _cardTypes = state.kycDocumentTypeModel?.doc
                ?.map((doc) => doc.type ?? '')
                .toList() ??
                [];
            _selectedCard =
            _cardTypes.isNotEmpty ? _cardTypes[0] : t.selectTypeHint;
            _selectCardController.text = _cardTypes.isNotEmpty
                ? state.kycDocumentTypeModel!.doc![0].type!.toString()
                : '';
          });
        }
      },
      child: Scaffold(
        backgroundColor: CustomColor.scaffoldBg,
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: BlocBuilder(
            bloc: _kycScreenBloc,
            builder: (context, SignupState state) {
              return ProgressHUD(
                inAsyncCall: state.isloading,
                child: Container(
                  width: double.maxFinite,
                  height: double.maxFinite,
                  padding: const EdgeInsets.only(left: 16, right: 16, top: 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 15),
                      DynText(
                        t.idDocTitle,
                        style: GoogleFonts.inter(
                          fontSize: 28,
                          fontWeight: FontWeight.w600,
                          color: CustomColor.black,
                        ),
                      ),
                      DynText(
                        t.idDocSubTitle,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: CustomColor.subtitleTextColor,
                        ),
                      ),
                      const SizedBox(height: 30),
                      Expanded(
                        child: ListView(
                          shrinkWrap: true,
                          children: [
                            _selectTypeWidget(
                              context,
                              state.kycDocumentTypeModel?.doc,
                              _selectCardController,
                              t,
                            ),
                            const SizedBox(height: 40),
                            InkWell(
                              onTap: () {
                                // If API returns literal "passport", open passport flow, else ID front flow.
                                _selectCardController.text.toLowerCase() ==
                                    "passport"
                                    ? showDialog<File?>(
                                  context: context,
                                  builder: (context) => PassportViewScreen(
                                    fileCallback: (imagePath) {},
                                    title: t.passportCaptureTitle,
                                    info: t.passportCaptureInfo,
                                    hideIdWidget: false,
                                  ),
                                )
                                    : showDialog<File?>(
                                  context: context,
                                  builder: (context) =>
                                      CaptureViewFrontScreen(
                                        fileCallback: (imagePath) {},
                                        title: t.idFrontCaptureTitle,
                                        info: t.idFrontCaptureInfo,
                                        hideIdWidget: false,
                                      ),
                                );
                                setState(() {});
                              },
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.all(20.0),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10.0),
                                    border: Border.all(
                                      color: CustomColor.black.withValues(alpha:0.4),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                        children: [
                                          CustomImageWidget(
                                            imagePath: StaticAssets.icDoc,
                                            imageType: "svg",
                                            height: 24,
                                          ),
                                          DynText(
                                            t.identityDocuments,
                                            style: GoogleFonts.inter(
                                              fontSize: 16,
                                              color: CustomColor.black,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          DynText(
                                            t.identityDocumentsSubTitle,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            textAlign: TextAlign.center,
                                            style: GoogleFonts.inter(
                                              fontSize: 13,
                                              color: CustomColor
                                                  .subtitleTextColor,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 30),
                          ],
                        ),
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

  Widget _selectTypeWidget(
      BuildContext context,
      List<Doc>? cardTypes,
      TextEditingController controller,
      AppLocalizations t,
      ) {
    if (cardTypes == null || cardTypes.isEmpty) {
      // No items: show nothing (matches your current behavior). If you prefer a text:
      // return DynText(t.kycNoDocTypes, style: GoogleFonts.inter(...));
      return const SizedBox.shrink();
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DynText(
            t.chooseYourIdentityType,
            style: GoogleFonts.inter(
              fontSize: 18,
              color: CustomColor.black,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 5),
          DocumentTypeSelector(
            cardTypes: cardTypes,
            onSelected: (selectedType) {
              controller.text = selectedType;
              UserDataManager().kycDocTypeSave(selectedType);
            },
          ),
        ],
      );
    }
  }
}

class DottedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = CustomColor.primaryInputHintBorderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    const double dashWidth = 5;
    const double dashSpace = 5;

    final Path path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          const Radius.circular(12),
        ),
      );

    final metrics = path.computeMetrics();
    for (final metric in metrics) {
      double distance = 0.0;
      while (distance < metric.length) {
        final dashPath = metric.extractPath(distance, distance + dashWidth);
        canvas.drawPath(dashPath, paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class DottedBorder extends StatelessWidget {
  final Widget child;
  const DottedBorder({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: DottedBorderPainter(),
      child: child,
    );
  }
}

class DocumentTypeSelector extends StatefulWidget {
  final List<Doc> cardTypes;
  final Function(String) onSelected;

  const DocumentTypeSelector({
    required this.cardTypes,
    required this.onSelected,
    super.key,
  });

  @override
  State<DocumentTypeSelector> createState() => _DocumentTypeSelectorState();
}

class _DocumentTypeSelectorState extends State<DocumentTypeSelector> {
  String? _selectedCardType;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: widget.cardTypes.map((type) {
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedCardType = type.type;
              widget.onSelected(type.type!);
            });
          },
          child: Container(
            padding:
            const EdgeInsets.symmetric(vertical: 10.0, horizontal: 15.0),
            margin: const EdgeInsets.symmetric(vertical: 5.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: CustomColor.primaryInputHintBorderColor,
                width: 1,
              ),
            ),
            child: Row(
              children: [
                CustomImageWidget(
                  imagePath: StaticAssets.icDoc,
                  imageType: "svg",
                  height: 24,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DynText(
                    type.type!,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: CustomColor.black,
                    ),
                  ),
                ),
                CustomRadioButton(
                  isSelected: _selectedCardType == type.type,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class CustomRadioButton extends StatelessWidget {
  final bool isSelected;
  const CustomRadioButton({required this.isSelected, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 16,
      width: 16,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: CustomColor.primaryInputHintBorderColor,
          width: 2.0,
        ),
      ),
      child: isSelected
          ? Center(
        child: Container(
          height: 14,
          width: 14,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: CustomColor.black,
          ),
        ),
      )
          : null,
    );
  }
}
