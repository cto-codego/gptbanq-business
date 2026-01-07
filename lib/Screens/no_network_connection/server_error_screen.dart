import 'package:gptbanqbusiness/utils/connectionStatusSingleton.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// 🔤 localization
import '../../l10n/app_localizations.dart';
import '../../translation/dyn_text.dart';

class ServerErrorScreen extends StatefulWidget {
  static const id = 'NoNetworkConnectionScreen';
  final String? data;

  const ServerErrorScreen({super.key, this.data});

  @override
  _ServerErrorScreenState createState() => _ServerErrorScreenState();
}

class _ServerErrorScreenState extends State<ServerErrorScreen> {
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: false,
        body: SafeArea(
          bottom: false,
          child: SizedBox(
            width: double.infinity,
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 15),
                  DynText(
                    t.serverErrorTitle, // "Server Error"
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      color: Colors.black, // was white on white bg
                      fontSize: 26,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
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
                      color: Colors.black, // was white on white bg
                    ),
                  ),
                  const SizedBox(height: 5),
                  DynText(
                    t.tryAgainButtonText, // "Try again"
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      color: Colors.black,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                  DynText(
                    t.serverErrorDescription,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      color: Colors.black,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 25),
                  if (widget.data != null && widget.data!.isNotEmpty)
                    DynText(
                      widget.data!,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        color: Colors.black54,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
