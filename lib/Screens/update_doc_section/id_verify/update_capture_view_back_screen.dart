import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../l10n/app_localizations.dart';
import '../../../translation/dyn_text.dart';
import '../../Sign_up_screens/kyc/captuer/capture_controller.dart';
import '../image_preview/update_back_preview_screen.dart';

class UpdateCaptureViewBackScreen extends StatefulWidget {
  const UpdateCaptureViewBackScreen({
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
  State<UpdateCaptureViewBackScreen> createState() =>
      _UpdateCaptureViewBackScreenState();
}

class _UpdateCaptureViewBackScreenState
    extends State<UpdateCaptureViewBackScreen> {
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
          imageFormatGroup: Platform.isIOS
              ? ImageFormatGroup.yuv420
              : ImageFormatGroup.bgra8888,
        );
      } else {
        controller = CameraController(
          cameras.first,
          ResolutionPreset.ultraHigh,
          imageFormatGroup: Platform.isIOS
              ? ImageFormatGroup.yuv420
              : ImageFormatGroup.bgra8888,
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

  bool get _isCameraReady {
    try {
      return controller.value.isInitialized;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          alignment: Alignment.bottomCenter,
          fit: StackFit.expand,
          children: [
            _isCameraReady
                ? CameraPreview(controller)
                : const ColoredBox(color: Colors.black),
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
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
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
            Positioned(
              bottom: 0,
              child: Column(
                children: [
                  Container(
                    height: 70,
                    alignment: Alignment.center,
                    width: MediaQuery.of(context).size.width * 0.95,
                    margin: const EdgeInsets.symmetric(
                        horizontal: 15, vertical: 10),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: DynText(
                      t.captureIdBackBannerText,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        color: const Color.fromRGBO(0, 0, 0, 1),
                        fontSize: 12,
                        fontWeight: FontWeight.normal,
                        height: 1,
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
                        if (!_isCameraReady) return;

                        final XFile shot = await controller.takePicture();
                        final File? savedImage =
                            await CaptureController.saveImage(File(shot.path));
                        if (savedImage == null) return;

                        widget.fileCallback(savedImage);

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => UpdateBackPreviewScreen(
                              idCapture: savedImage,
                              title: t.backIdTitle,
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
