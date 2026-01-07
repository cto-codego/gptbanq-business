import 'package:gptbanqbusiness/Screens/crypto_screen/bloc/crypto_bloc.dart';
import 'package:gptbanqbusiness/Screens/crypto_screen/stake_confirm_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:page_transition/page_transition.dart';

import '../../translation/dyn_text.dart';
import '../../utils/input_fields/custom_color.dart';
import '../../widgets/custom_loading/cutom_progress_bar.dart';
import '../../widgets/toast/custom_toast.dart';

// 🔹 localization
import '../../l10n/app_localizations.dart';

class StakingScreen extends StatefulWidget {
  final String symbol;

  const StakingScreen({super.key, required this.symbol});

  @override
  State<StakingScreen> createState() => _StakingScreenState();
}

class _StakingScreenState extends State<StakingScreen> {
  final CryptoBloc _cryptoBloc = CryptoBloc();
  final TextEditingController _amountController = TextEditingController();

  @override
  void initState() {
    super.initState();

    _cryptoBloc.add(StakeFeeEvent(symbol: widget.symbol));
    _cryptoBloc.add(StakeOverviewEvent(symbol: widget.symbol));
  }

  @override
  void dispose() {
    _cryptoBloc.close(); // Close the bloc
    super.dispose();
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

            if (state.stakeOrderModel != null &&
                state.stakeOrderModel!.status == 1) {
              String orderId = state.stakeOrderModel!.orderId!;
              Navigator.push(
                context,
                PageTransition(
                  type: PageTransitionType.scale,
                  alignment: Alignment.center,
                  isIos: true,
                  duration: const Duration(microseconds: 500),
                  child: StakeConfirmScreen(
                    orderId: orderId,
                    amount: state.stakeOrderModel!.amount!,
                    coin: state.stakeOrderModel!.coin!,
                    commission: state.stakeOrderModel!.commission!,
                    profit: state.stakeOrderModel!.profit!,
                    period: state.stakeOrderModel!.period!,
                  ),
                ),
              );
            }

            if (state.stakeOverviewModel!.status == 1) {
              _amountController.text =
                  state.stakeOverviewModel!.amount.toString();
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
                                  t.stakingTitle,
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
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Container(
                              height: 140,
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
                                          t.stakingAmountLabel,
                                          style: GoogleFonts.inter(
                                              color: Colors.black,
                                              fontSize: 14,
                                               
                                              fontWeight: FontWeight.bold),
                                        ),
                                        DynText(
                                          t.stakingCoinRate(
                                            state.stakeFeeBalanceModel!.coin!,
                                            state.stakeFeeBalanceModel!.eurPrice!,
                                          ),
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
                                    child: TextFormField(
                                      autofocus: true,
                                      controller: _amountController,
                                      readOnly:
                                      state.stakeOverviewModel!.isEdit == 0
                                          ? false
                                          : true,
                                      keyboardType: TextInputType.number,
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return t.stakingEnterAmountError;
                                        }
                                        final amount = double.tryParse(value);
                                        if (amount == null ||
                                            amount <
                                                double.parse(state
                                                    .stakeOverviewModel!.amount
                                                    .toString())) {
                                          return t.stakingMinAmountError;
                                        }
                                        return null;
                                      },
                                      style: GoogleFonts.inter(
                                          fontSize: 30,
                                          fontWeight: FontWeight.bold),
                                      decoration: InputDecoration(
                                          contentPadding:
                                          const EdgeInsets.all(0),
                                          hintText: t.stakingAmountHint,
                                          hintStyle: GoogleFonts.inter(
                                               
                                              fontSize: 30,
                                              height: 2,
                                              fontWeight: FontWeight.w900,
                                              color: Color(0xffC4C4C4)),
                                          enabledBorder:
                                          const OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color: Colors.transparent,
                                              width: 0,
                                            ),
                                          ),
                                          errorBorder: const OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color: Colors.transparent,
                                              width: 0,
                                            ),
                                          ),
                                          errorMaxLines: 1,
                                          errorStyle: GoogleFonts.inter(
                                             
                                            fontSize: 12,
                                            color: Colors.transparent,
                                          ),
                                          focusedBorder:
                                          const OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color: Colors.transparent,
                                              width: 0,
                                            ),
                                          ),
                                          suffixText:
                                          state.stakeFeeBalanceModel!.coin!,
                                          suffixStyle: GoogleFonts.inter(
                                              color: Colors.black,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 20),
                            child: Container(
                              height: 163,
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
                                          t.stakingPriceLabel,
                                          style: GoogleFonts.inter(
                                              color: Colors.black,
                                              fontSize: 14,
                                               
                                              fontWeight: FontWeight.bold),
                                        ),
                                        if (state.stakeFeeBalanceModel!
                                            .eurPrice!.isNotEmpty)
                                          DynText(
                                            state.stakeFeeBalanceModel!
                                                .eurPrice!,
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
                                          t.stakingAvailableBalanceLabel,
                                          style: GoogleFonts.inter(
                                              color: Colors.black,
                                              fontSize: 14,
                                               
                                              fontWeight: FontWeight.bold),
                                        ),
                                        if (state.stakeFeeBalanceModel!.balance!
                                            .isNotEmpty)
                                          DynText(
                                            state
                                                .stakeFeeBalanceModel!.balance!,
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
                                          t.stakingProfitLabel,
                                          style: GoogleFonts.inter(
                                              color: Colors.black,
                                              fontSize: 14,
                                               
                                              fontWeight: FontWeight.bold),
                                        ),
                                        if (state.stakeFeeBalanceModel!
                                            .stakingProfit!.isNotEmpty)
                                          DynText(
                                            state.stakeFeeBalanceModel!
                                                .stakingProfit!,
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
                                          t.stakingPeriodLabel,
                                          style: GoogleFonts.inter(
                                              color: Colors.black,
                                              fontSize: 14,
                                               
                                              fontWeight: FontWeight.bold),
                                        ),
                                        if (state.stakeOverviewModel!.period!
                                            .isNotEmpty)
                                          DynText(
                                            t.stakingPeriodMonth(
                                              state.stakeOverviewModel!.period!,
                                            ),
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
                              _cryptoBloc.add(StakeOrderEvent(
                                  symbol: state.stakeFeeBalanceModel!.coin,
                                  amount: _amountController.text));
                            },
                            style: ElevatedButton.styleFrom(
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(40)),
                              backgroundColor: const Color(0xffF57B3E),
                              minimumSize: const Size.fromHeight(55),
                            ),
                            child: DynText(
                              t.commonContinue,
                              style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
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
