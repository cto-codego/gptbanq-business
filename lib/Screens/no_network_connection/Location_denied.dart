import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:location/location.dart' as Loc;
import 'package:permission_handler/permission_handler.dart';

// 🔤 localization
import '../../l10n/app_localizations.dart';
import '../../translation/dyn_text.dart';

class LocationDeniedScreen extends StatefulWidget {
  static const id = 'LocationDeniedScreen';

  const LocationDeniedScreen({super.key});

  @override
  _LocationDeniedScreenState createState() => _LocationDeniedScreenState();
}

class _LocationDeniedScreenState extends State<LocationDeniedScreen> {
  PermissionStatus _permissionStatus = PermissionStatus.denied;
  Loc.Location location = Loc.Location();

  Future<void> requestPermission(Permission permission) async {
    final status = await permission.request();
    setState(() {
      _permissionStatus = status;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: false,
        body: SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(
                Icons.location_off_rounded,
                color: Colors.black,
                size: 56,
              ),
              const SizedBox(height: 5),
              DynText(
                t.locationDeniedMessage, // localized
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  color: Colors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 25),
              InkWell(
                onTap: () async {
                  Permission.location.request();

                  if (await Permission.location.isDenied ||
                      await Permission.location.isPermanentlyDenied) {
                    Geolocator.openLocationSettings();
                  }

                  if (!mounted) return;
                  Navigator.pop(context);
                },
                child: const Icon(
                  Icons.refresh,
                  size: 50,
                  color: Colors.green,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
