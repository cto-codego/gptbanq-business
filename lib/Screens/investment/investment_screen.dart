import 'dart:io';

import 'package:gptbanqbusiness/Screens/investment/bloc/investment_bloc.dart';
import 'package:gptbanqbusiness/Screens/investment/master_node_dashboard_screen.dart';
import 'package:gptbanqbusiness/utils/assets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:gptbanqbusiness/constant_string/User.dart';
import 'package:gptbanqbusiness/cutom_weidget/cutom_progress_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:page_transition/page_transition.dart';

import '../../utils/input_fields/custom_color.dart';
import '../../widgets/buttons/custom_floating_action_button.dart';
import '../../widgets/buttons/primary_button_widget.dart';
import '../../widgets/toast/custom_toast.dart';
import '../crypto_screen/staking_overivew.dart';

class InvestmentScreen extends StatefulWidget {
  InvestmentScreen({
    super.key,
    required this.isTcInvestmentCall,
    this.isStaking = 3,
    this.isBackToInvestmentMenu = false,
  });

  bool? isTcInvestmentCall;
  bool isBackToInvestmentMenu;
  int isStaking;

  @override
  State<InvestmentScreen> createState() => _InvestmentScreenState();
}

class _InvestmentScreenState extends State<InvestmentScreen> {
  bool active = false;

  bool shownotification = true;
  final InvestmentBloc _investmentBloc = InvestmentBloc();

  Future<void> _onRefresh() async {
    debugPrint('_onRefresh');
    _investmentBloc.add(NodeCheckModuleEvent());
  }

  @override
  void initState() {
    super.initState();
    User.Screen = 'Investment screen';

    _investmentBloc.add(NodeCheckModuleEvent());

    if (widget.isTcInvestmentCall == true) {
      _investmentBloc.add(
        SwiftTermsEvent(
          type: "investment",
          deviceType: Platform.isAndroid ? "android" : "ios",
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: BlocListener(
        bloc: _investmentBloc,
        listener: (context, InvestmentState state) {
          if (state.statusModel?.status == 0) {
            CustomToast.showError(
                context, "Sorry!", state.statusModel!.message!);
          }
        },
        child: BlocBuilder(
          bloc: _investmentBloc,
          builder: (context, InvestmentState state) {
            // ✅ Step-1: permission flags
            final allowStaking = User.hideinvest == 0 || kDebugMode;
            final allowMasternode = User.hideMasternode == 1 || kDebugMode;

            // ✅ Step-2: keep widget.isStaking behavior exactly
            final showStaking = allowStaking &&
                (widget.isStaking == 1 || widget.isStaking == 3);

            final showMasternode = allowMasternode &&
                (widget.isStaking == 0 || widget.isStaking == 3);

            final hasAnyVisibleSection = showStaking || showMasternode;

            return SafeArea(
              child: ProgressHUD(
                inAsyncCall: state.isloading,
                child: RefreshIndicator(
                  onRefresh: _onRefresh,
                  child: Container(
                    padding: const EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 10,
                      bottom: 60,
                    ),
                    child: hasAnyVisibleSection
                        ? ListView(
                            children: [
                              appBarSection(context, state),

                              // ===================== STAKING =====================
                              if (showStaking)
                                Container(
                                  padding: const EdgeInsets.only(
                                      left: 16, right: 16, top: 16),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(16),
                                    ),
                                    color: CustomColor.hubContainerBgColor,
                                    image: DecorationImage(
                                      alignment: Alignment.topRight,
                                      image: AssetImage(StaticAssets.stake),
                                      scale: 3,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 3, vertical: 8),
                                            child: Text(
                                              "Staking",
                                              style: GoogleFonts.inter(
                                                color: CustomColor.black,
                                                fontSize: 25,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            "${state.nodeCheckModuleModel?.wlMasternode!.toUpperCase()}",
                                            style: GoogleFonts.inter(
                                              color: CustomColor.black,
                                              fontSize: 25,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Container(
                                        alignment: Alignment.center,
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: CustomColor
                                              .stakingSmallContainerColor,
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          border: Border.all(
                                            color: CustomColor
                                                .dashboardProfileBorderColor,
                                          ),
                                        ),
                                        child: Text(
                                          'Guaranteed earnings up to ${state.nodeCheckModuleModel?.stakingProfit} per month',
                                          textAlign: TextAlign.center,
                                          style: GoogleFonts.inter(
                                            color: CustomColor.black
                                                .withValues(alpha: 0.7),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Container(
                                        alignment: Alignment.center,
                                        width: 250,
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Icon(
                                                  Icons.check_circle_outline,
                                                  color: CustomColor
                                                      .primaryTextHintColor,
                                                  size: 18,
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: Text(
                                                    'Profit credited every month',
                                                    textAlign: TextAlign.left,
                                                    style: GoogleFonts.inter(
                                                      color: CustomColor
                                                          .primaryTextHintColor,
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Icon(
                                                  Icons.check_circle_outline,
                                                  color: CustomColor
                                                      .primaryTextHintColor,
                                                  size: 18,
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: Text(
                                                    'You can unlock your investment\nwhenever you want',
                                                    textAlign: TextAlign.left,
                                                    style: GoogleFonts.inter(
                                                      color: CustomColor
                                                          .primaryTextHintColor,
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      PrimaryButtonWidget(
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            PageTransition(
                                              type: PageTransitionType.scale,
                                              alignment: Alignment.center,
                                              isIos: true,
                                              duration: const Duration(
                                                  microseconds: 500),
                                              child: StakingOverviewScreen(
                                                isBackToInvestmentMenu: widget
                                                    .isBackToInvestmentMenu,
                                                symbol:
                                                    "${state.nodeCheckModuleModel?.wlMasternode!}",
                                              ),
                                            ),
                                          );
                                        },
                                        buttonText: 'Next',
                                      ),
                                    ],
                                  ),
                                ),

                              // spacing only if BOTH are visible in mode=3
                              if (widget.isStaking == 3 &&
                                  showStaking &&
                                  showMasternode)
                                const SizedBox(height: 15),

                              // ===================== MASTERNODE =====================
                              if (showMasternode)
                                Container(
                                  padding: const EdgeInsets.only(
                                      left: 16, right: 16, top: 16),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(16),
                                    ),
                                    color: CustomColor.hubContainerBgColor,
                                    image: DecorationImage(
                                      alignment: Alignment.bottomRight,
                                      image:
                                          AssetImage(StaticAssets.masternode),
                                      scale: 1,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 3, vertical: 8),
                                            child: Text(
                                              "Buy Virtual\nMaster Node",
                                              textAlign: TextAlign.center,
                                              style: GoogleFonts.inter(
                                                color: CustomColor.black,
                                                fontSize: 25,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: CustomColor
                                              .stakingSmallContainerColor,
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          border: Border.all(
                                            color: CustomColor
                                                .dashboardProfileBorderColor,
                                          ),
                                        ),
                                        child: Text(
                                          'up to ${state.nodeCheckModuleModel?.investmentProfit} per month',
                                          textAlign: TextAlign.center,
                                          style: GoogleFonts.inter(
                                            color: CustomColor.black
                                                .withValues(alpha: 0.7),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Container(
                                        alignment: Alignment.center,
                                        width: 250,
                                        child: Column(
                                          children: [
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.check_circle_outline,
                                                  color: CustomColor
                                                      .primaryTextHintColor,
                                                  size: 18,
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: Text(
                                                    'Profit in ${state.nodeCheckModuleModel?.period} years',
                                                    style: GoogleFonts.inter(
                                                      color: CustomColor
                                                          .primaryTextHintColor,
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.check_circle_outline,
                                                  color: CustomColor
                                                      .primaryTextHintColor,
                                                  size: 18,
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: Text(
                                                    'Daily profit payment',
                                                    style: GoogleFonts.inter(
                                                      color: CustomColor
                                                          .primaryTextHintColor,
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      PrimaryButtonWidget(
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            PageTransition(
                                              type: PageTransitionType.scale,
                                              alignment: Alignment.center,
                                              isIos: true,
                                              duration: const Duration(
                                                  microseconds: 500),
                                              child: MasterNodeDashboardScreen(
                                                isBackToInvestmentMenu: widget
                                                    .isBackToInvestmentMenu,
                                              ),
                                            ),
                                          );
                                        },
                                        buttonText: 'Next',
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          )
                        : Center(
                            child: Text(
                              'Service Not Available',
                              style: GoogleFonts.inter(
                                color: CustomColor.primaryTextHintColor,
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
      floatingActionButton: CustomFloatingActionButton(),
    );
  }

  Container appBarSection(BuildContext context, state) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.only(bottom: 20, top: 10),
      child: Text(
        'Investment Dashboard',
        textAlign: TextAlign.center,
        style: GoogleFonts.inter(
          color: CustomColor.black,
          fontSize: 18,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
