import 'package:gptbanqbusiness/widgets/custom_loading/cutom_progress_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../l10n/app_localizations.dart';
import '../../../translation/dyn_text.dart';
import '../../../widgets/main_logo_widget.dart';
import '../../../widgets/toast/custom_toast.dart';
import '../bloc/signup_bloc.dart';

class KycSubmitScreen extends StatefulWidget {
  const KycSubmitScreen({super.key});

  @override
  State<KycSubmitScreen> createState() => _KycSubmitScreenState();
}

class _KycSubmitScreenState extends State<KycSubmitScreen> {
  final SignupBloc _kycSubmitBloc = SignupBloc();

  @override
  void initState() {
    super.initState();
    _kycSubmitBloc.add(KycSubmitEvent());
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return BlocListener(
      bloc: _kycSubmitBloc,
      listener: (context, SignupState state) {
        if (state.kycSubmitModel?.status == 0) {
          CustomToast.showError(
              context, "Sorry!", state.kycSubmitModel!.message!);
          Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
        } else if (state.kycSubmitModel?.status == 1) {
          Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: SafeArea(
          child: BlocBuilder(
            bloc: _kycSubmitBloc,
            builder: (context, SignupState state) {
              return ProgressHUD(
                inAsyncCall: state.isloading,
                child: Container(
                  width: double.maxFinite,
                  height: double.maxFinite,
                  padding: const EdgeInsets.only(left: 16, right: 16, top: 40),
                  child: Column(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            MainLogoWidget(
                              height: 180,
                            ),
                            const SizedBox(height: 32),
                            DynText(
                              t.kycSubmittingTitle,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.inter(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF2C2C2C),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              child: DynText(
                                t.kycSubmittingMessage,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF2C2C2C),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),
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
