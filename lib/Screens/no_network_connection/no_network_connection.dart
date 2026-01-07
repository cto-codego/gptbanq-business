import 'package:gptbanqbusiness/utils/connectionStatusSingleton.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// 🔤 localization
import '../../l10n/app_localizations.dart';
import '../../translation/dyn_text.dart';

class NoNetworkConnectionScreen extends StatefulWidget {
  static const id = 'NoNetworkConnectionScreen';

  const NoNetworkConnectionScreen({super.key});

  @override
  _NoNetworkConnectionScreenState createState() =>
      _NoNetworkConnectionScreenState();
}

class _NoNetworkConnectionScreenState extends State<NoNetworkConnectionScreen> {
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
                Icons.signal_wifi_statusbar_connected_no_internet_4_rounded,
                color: Colors.black,
                size: 56,
              ),
              const SizedBox(height: 5),
              DynText(
                t.noNetworkMessage, // localized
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
                  if (await ConnectionStatusSingleton.getInstance()
                      .isConnectedToInternet()) {
                    if (!mounted) return;
                    Navigator.popUntil(context, (route) => route.isFirst);
                  } else {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: DynText(t.pleaseCheckNetwork)),
                    );
                  }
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
