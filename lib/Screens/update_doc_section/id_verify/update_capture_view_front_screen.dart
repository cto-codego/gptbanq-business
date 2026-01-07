import 'dart:io';
import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../l10n/app_localizations.dart';
import '../../../translation/dyn_text.dart';
import '../../Sign_up_screens/kyc/captuer/capture_controller.dart';
import '../image_preview/update_front_preview_screen.dart';

class UpdateCaptureViewFrontScreen extends StatefulWidget {
  const UpdateCaptureViewFrontScreen({
    super.key,
    required this.fileCallback,
    required this.title,
    this.info,
    this.hideIdWidget,
  });

  final Function(File imagePath) fileCallback;
  final String title;
  final String? info;
  final bool? hideIdWidget;

  @override
  State<UpdateCaptureViewFrontScreen> createState() =>
      _UpdateCaptureViewFrontScreenState();
}

class _UpdateCaptureViewFrontScreenState
    extends State<UpdateCaptureViewFrontScreen> {
  late CameraController controller;
  late List<CameraDescription> cameras;

  @override
  void initState() {
    super.initState();
    initializeCameras().then((_) {
      if (cameras.isEmpty) {
        controller = CameraController(
          getDefaultCameraDescription(),
          ResolutionPreset.ultraHigh,
          imageFormatGroup:
          Platform.isIOS ? ImageFormatGroup.yuv420 : ImageFormatGroup.bgra8888,
        );
      } else {
        controller = CameraController(
          cameras.first,
          ResolutionPreset.ultraHigh,
          imageFormatGroup:
          Platform.isIOS ? ImageFormatGroup.yuv420 : ImageFormatGroup.bgra8888,
        );
      }

      controller.initialize().then((_) {
        if (!mounted) return;
        setState(() {});
      });
    });
  }

  Future<void> initializeCameras() async {
    cameras = await availableCameras();
    setState(() {});
  }

  CameraDescription getDefaultCameraDescription() {
    return const CameraDescription(
      name: "default",
      lensDirection: CameraLensDirection.back,
      sensorOrientation: 180,
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    final double cardWidth = MediaQuery.of(context).size.width * 0.8;
    final double cardHeight = cardWidth * 0.63;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          alignment: Alignment.bottomCenter,
          fit: StackFit.expand,
          children: [
            // Live camera preview (fallback to empty container until initialized)
            if ((() {
              try {
                return controller.value.isInitialized;
              } catch (_) {
                return false;
              }
            })())
              CameraPreview(controller)
            else
              const ColoredBox(color: Colors.black),

            // Glass blur overlay
            Positioned.fill(
              child: IgnorePointer(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                  child: Container(color: Colors.transparent),
                ),
              ),
            ),

            // Focus rectangle
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: cardWidth,
                  height: cardHeight,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black, width: 5),
                  ),
                  child: ((){
                    try {
                      return controller.value.isInitialized;
                    } catch (_) {
                      return false;
                    }
                  })()
                      ? ClipRect(
                    child: OverflowBox(
                      alignment: Alignment.center,
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: SizedBox(
                          width: cardWidth,
                          height: cardHeight,
                          child: CameraPreview(controller),
                        ),
                      ),
                    ),
                  )
                      : const SizedBox.shrink(),
                ),
              ),
            ),

            // Top bar (back + title + optional info)
            Align(
              alignment: Alignment.topLeft,
              child: Container(
                margin: const EdgeInsets.only(top: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      child: DynText(
                        widget.title,
                        style:  GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (widget.info != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: DynText(
                          widget.info!,
                          style:  GoogleFonts.inter(color: Colors.white),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Bottom hint + capture button
            Positioned(
              bottom: 0,
              child: Column(
                children: [
                  Container(
                    height: 70,
                    alignment: Alignment.center,
                    width: MediaQuery.of(context).size.width * 0.95,
                    margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: DynText(
                      t.captureIdBannerText,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        color: const Color.fromRGBO(0, 0, 0, 1),
                        fontSize: 10,
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.black12,
                      shape: BoxShape.circle,
                    ),
                    margin: const EdgeInsets.all(25),
                    child: IconButton(
                      enableFeedback: true,
                      color: Colors.white,
                      onPressed: () async {
                        if (((){
                          try {
                            return controller.value.isInitialized;
                          } catch (_) {
                            return false;
                          }
                        })() == false) {
                          return;
                        }

                        final XFile shot = await controller.takePicture();
                        final File? savedImage =
                        await CaptureController.saveImage(File(shot.path));
                        if (savedImage == null) return;

                        widget.fileCallback(savedImage);

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => UpdateFrontPreviewScreen(
                              idCapture: savedImage,
                              isPassport: false,
                              title: t.frontIdTitle,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.camera),
                      iconSize: 72,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
