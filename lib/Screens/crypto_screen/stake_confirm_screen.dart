import 'package:gptbanqbusiness/Screens/crypto_screen/bloc/crypto_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../translation/dyn_text.dart';
import '../../utils/input_fields/custom_color.dart';
import '../../widgets/custom_loading/cutom_progress_bar.dart';
import '../../widgets/toast/custom_toast.dart';

// 🔹 localization
import '../../l10n/app_localizations.dart';

// ignore: must_be_immutable
class StakeConfirmScreen extends StatefulWidget {
  String orderId, amount, coin, commission, profit, period;

  StakeConfirmScreen(
      {super.key,
      required this.orderId,
      required this.amount,
      required this.coin,
      required this.commission,
      required this.profit,
      required this.period});

  @override
  State<StakeConfirmScreen> createState() => _StakeConfirmScreenState();
}

class _StakeConfirmScreenState extends State<StakeConfirmScreen> {
  final CryptoBloc _cryptoBloc = CryptoBloc();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      body: BlocListener(
          bloc: _cryptoBloc,
          listener: (context, CryptoState state) async {
            if (state.statusModel != null && state.statusModel!.status == 0) {
              CustomToast.showError(
                  context, t.commonSorryTitle, state.statusModel!.message!);
            }

            if (state.stakeConfirmModel != null &&
                state.stakeConfirmModel!.status == 1) {
              CustomToast.showSuccess(context, t.stakeThankYouTitle,
                  state.stakeConfirmModel!.message!);

              Navigator.pushNamedAndRemoveUntil(
                  context, 'cryptoScreen', (route) => false);
            }
          },
          child: BlocBuilder(
              bloc: _cryptoBloc,
              builder: (context, CryptoState state) {
                return SafeArea(
                  child: ProgressHUD(
                    inAsyncCall: state.isloading,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      child: ListView(
                        children: [
                          const SizedBox(height: 30),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                InkWell(
                                  onTap: () {
                                    Navigator.pop(context);
                                  },
                                  child: SizedBox(
                                      width: 30,
                                      child:
                                          Image.asset('images/backarrow.png')),
                                ),
                                DynText(
                                  t.stakeDetailsTitle,
                                  style: GoogleFonts.inter(
                                      color: Colors.black,
                                      fontSize: 15,
                                       
                                      fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(width: 30),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 20),
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 5),
                              decoration: BoxDecoration(
                                borderRadius: const BorderRadius.all(
                                  Radius.circular(10),
                                ),
                                color:
                                    const Color(0xFF263159).withValues(alpha:0.05),
                              ),
                              child: Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(10.0),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        DynText(
                                          t.stakeMyStakeLabel,
                                          style: GoogleFonts.inter(
                                              color: Colors.black,
                                              fontSize: 14,
                                               
                                              fontWeight: FontWeight.bold),
                                        ),
                                        DynText(
                                          "${widget.amount} ${widget.coin}",
                                          style: GoogleFonts.inter(
                                              color: Colors.black,
                                              fontSize: 14,
                                               
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(10.0),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        DynText(
                                          t.stakeCommissionLabel,
                                          style: GoogleFonts.inter(
                                              color: Colors.black,
                                              fontSize: 14,
                                               
                                              fontWeight: FontWeight.bold),
                                        ),
                                        DynText(
                                          widget.commission,
                                          style: GoogleFonts.inter(
                                              color: Colors.black,
                                              fontSize: 14,
                                               
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(10.0),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        DynText(
                                          t.stakeProfitLabel,
                                          style: GoogleFonts.inter(
                                              color: Colors.black,
                                              fontSize: 14,
                                               
                                              fontWeight: FontWeight.bold),
                                        ),
                                        DynText(
                                          widget.profit,
                                          style: GoogleFonts.inter(
                                              color: Colors.black,
                                              fontSize: 14,
                                               
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(10.0),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        DynText(
                                          t.stakePeriodLabel,
                                          style: GoogleFonts.inter(
                                              color: Colors.black,
                                              fontSize: 14,
                                               
                                              fontWeight: FontWeight.bold),
                                        ),
                                        DynText(
                                          widget.period,
                                          style: GoogleFonts.inter(
                                              color: Colors.black,
                                              fontSize: 14,
                                               
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              _cryptoBloc.add(
                                  StakeConfirmEvent(orderId: widget.orderId));
                            },
                            style: ElevatedButton.styleFrom(
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(40)),
                              backgroundColor: const Color(0xffF57B3E),
                              minimumSize: const Size.fromHeight(55),
                            ),
                            child: DynText(
                              t.commonConfirm,
                              style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                    ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: DynText(
                              t.stakeAboutTitle,
                              style: GoogleFonts.inter(
                                  color: Colors.black,
                                  fontSize: 15,
                                   
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 20),
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 5),
                              decoration: BoxDecoration(
                                borderRadius: const BorderRadius.all(
                                  Radius.circular(10),
                                ),
                                color:
                                    const Color(0xFF263159).withValues(alpha:0.05),
                              ),
                              child: Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(10.0),
                                    child: DynText(
                                      t.stakeAboutDescription,
                                      textAlign: TextAlign.justify,
                                      style: GoogleFonts.inter(
                                          color: Colors.black,
                                          fontSize: 14,
                                           
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              })),
    );
  }
}
