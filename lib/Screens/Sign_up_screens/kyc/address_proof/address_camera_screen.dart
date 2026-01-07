import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../translation/dyn_text.dart';
import '../image_preview/address_preview_screen.dart';


class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  _CameraScreenState createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  final ImagePicker _picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      body: Stack(
        children: [
          _buildOverlayWidgets(t),
        ],
      ),
    );
  }

  Widget _buildOverlayWidgets(AppLocalizations t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: Container()),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: DynText(
            t.cameraAddressInstruction, // localized
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 18.0,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: _takePicture,
                style: ElevatedButton.styleFrom(
                  shape: const CircleBorder(),
                  padding: const EdgeInsets.all(20),
                ),
                child: const Icon(
                  Icons.camera,
                  size: 40,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _takePicture() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.rear,
    );

    if (image != null) {
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = '${DateTime.now()}_front.png';
      final savedImage = File('${appDir.path}/$fileName');
      await savedImage.writeAsBytes(await image.readAsBytes());

      if (!mounted) return;
      _navigateToPreviewScreen(savedImage);
    }
  }

  void _navigateToPreviewScreen(File imageFile) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddressPreviewScreen(imageFile: imageFile),
      ),
    );
  }
}
