import 'package:gptbanqbusiness/widgets/toast/custom_dialog_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../Screens/dashboard/bloc/dashboard_bloc.dart';
import '../translation/dyn_text.dart';
import '../utils/custom_scroll_behavior.dart';
import 'cutom_progress_bar.dart';

class TrxConfirmationScreen extends StatefulWidget {
  const TrxConfirmationScreen({
    super.key,
    required this.uniqueId,
  });

  final String uniqueId;

  @override
  State<TrxConfirmationScreen> createState() => _TrxConfirmationScreenState();
}

class _TrxConfirmationScreenState extends State<TrxConfirmationScreen> {
  final DashboardBloc _trxBloc = DashboardBloc();

  @override
  void initState() {
    super.initState();
    _trxBloc.add(TrxBiometricDetailsEvent(uniqueId: widget.uniqueId));
  }

  @override
  void dispose() {
    _trxBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: BlocListener(
        bloc: _trxBloc,
        listener: (context, DashboardState state) {
          /// ❌ ERROR
          if (state.statusModel?.status == 0) {
            CustomDialogWidget.showErrorDialog(
              context: context,
              title: 'Error',
              subTitle: state.statusModel?.message ?? '',
              btnOkText: 'OK',
              btnOkOnPress: () {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  'dashboard',
                  (route) => false,
                );
              },
            );
          }

          /// ✅ SUCCESS
          if (state.transactionApprovedModel?.status == 1) {
            CustomDialogWidget.showSuccessDialog(
              context: context,
              title: 'Success',
              subTitle: state.transactionApprovedModel?.message ?? '',
              btnOkText: 'OK',
              btnOkOnPress: () {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  'dashboard',
                  (route) => false,
                );
              },
            );
          }
        },
        child: BlocBuilder(
          bloc: _trxBloc,
          builder: (context, DashboardState state) {
            final data = state.trxBiometricConfirmationNotificationsModel?.data;

            final title = data?.title ?? '';
            final body = data?.body ?? '';
            final image = data?.image ?? '';

            return ProgressHUD(
              inAsyncCall: state.isloading,
              child: Column(
                children: [
                  Expanded(
                    child: ScrollConfiguration(
                      behavior: CustomScrollBehavior(),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: ListView(
                          children: [
                            const SizedBox(height: 20),
                            DynText(
                              title,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.inter(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 150),
                            Column(
                              children: [
                                Image.network(
                                  image,
                                  height: 100,
                                  loadingBuilder: (context, child, progress) {
                                    if (progress == null) return child;
                                    return const CircularProgressIndicator();
                                  },
                                  errorBuilder: (context, error, stackTrace) {
                                    return Image.asset(
                                      'images/bell.png',
                                      height: 100,
                                    );
                                  },
                                ),
                                const SizedBox(height: 20),
                                DynText(
                                  body,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.inter(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 100),
                            DynText(
                              "Tap 'Approve' to verify the payment. If you do not recognize the purchase, decline.",
                              textAlign: TextAlign.center,
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 20),

                            /// APPROVE
                            ElevatedButton(
                              onPressed: () {
                                _trxBloc.add(
                                  TrxBiometricConfirmOrCancelEvent(
                                    uniqueId: widget.uniqueId,
                                    loginStatus: "APPROVED",
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size.fromHeight(50),
                                backgroundColor: const Color(0xff090B78),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                              child: DynText(
                                'Approve',
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),

                            const SizedBox(height: 30),

                            /// DECLINE
                            InkWell(
                              onTap: () {
                                _trxBloc.add(
                                  TrxBiometricConfirmOrCancelEvent(
                                    uniqueId: widget.uniqueId,
                                    loginStatus: "DECLINED",
                                  ),
                                );
                              },
                              child: Center(
                                child: DynText(
                                  'Decline',
                                  style: GoogleFonts.inter(
                                    fontSize: 16,
                                    decoration: TextDecoration.underline,
                                    color: Colors.black.withValues(alpha:0.7),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
