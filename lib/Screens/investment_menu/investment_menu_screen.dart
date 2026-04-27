import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:gptbanqbusiness/utils/assets.dart';
import 'package:gptbanqbusiness/widgets/custom_image_widget.dart';

import '../../constant_string/User.dart';
import '../../cutom_weidget/cutom_progress_bar.dart';
import '../../widgets/buttons/custom_floating_action_button.dart';
import '../../widgets/main/hub_popup_content.dart';
import '../dashboard/bloc/dashboard_bloc.dart';
import '../investment/cdg_masternode/cdg_investment_dashboard_screen.dart';
import '../investment/cdg_usdc/cdgu_investment_dashboard_screen.dart';
import '../investment/investment_screen.dart';

class InvestmentMenuScreen extends StatefulWidget {
  const InvestmentMenuScreen({super.key});

  @override
  State<InvestmentMenuScreen> createState() => _InvestmentMenuScreenState();
}

class _InvestmentMenuScreenState extends State<InvestmentMenuScreen> {
  final DashboardBloc _dashboardBloc = DashboardBloc();

  @override
  void initState() {
    _dashboardBloc.add(TermsPdfEvent());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: CustomColor.scaffoldBg,
        body: SafeArea(
          child: BlocListener(
            bloc: _dashboardBloc,
            listener: (context, DashboardState state) async {
              if (state.termsPdfModel!.status == 1) {
                User.termsPdf = state.termsPdfModel!.tcpdf!;
                User.tccdgpdf = state.termsPdfModel!.tccdgpdf!;

                debugPrint("tccdgpdf: ${User.tccdgpdf}");
              }
            },
            child: BlocBuilder(
              bloc: _dashboardBloc,
              builder: (context, DashboardState state) {
                return ProgressHUD(
                  inAsyncCall: state.isloading,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        appBarSection(context),
                        const SizedBox(height: 16),
                        Expanded(
                          child: GridView.count(
                            crossAxisCount: 3,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 14,
                            childAspectRatio: 0.92,
                            children: [
                              // hideinvest visible if hideinvest==0 OR debug
                              if (User.hideinvest == 0 || kDebugMode)
                                _GridCard(
                                  iconPath: StaticAssets.stakingIcon,
                                  title: 'Staking',
                                  onTap: () =>
                                      TermsNavigator.maybeShowTermsThenNavigate(
                                          context: context,
                                          flagValue: User.tcInvestment,
                                          pdf: User.termsPdf,
                                          setAcceptedFlag: () =>
                                              User.tcInvestment = 1,
                                          navigate: () => Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      InvestmentScreen(
                                                    isTcInvestmentCall: true,
                                                    isBackToInvestmentMenu:
                                                        true,
                                                    isStaking: 1,
                                                  ),
                                                ),
                                              ),
                                          directNavigate: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    InvestmentScreen(
                                                  isTcInvestmentCall: false,
                                                  isBackToInvestmentMenu: true,
                                                  isStaking: 1,
                                                ),
                                              ),
                                            );
                                          }),
                                ),
                              // masternode visible if hideMasternode==1 OR debug
                              if (User.hideMasternode == 1 || kDebugMode)
                                _GridCard(
                                  iconPath: StaticAssets.masterNodeIcon,
                                  title: 'Virtual Master Node',
                                  onTap: () =>
                                      TermsNavigator.maybeShowTermsThenNavigate(
                                          context: context,
                                          flagValue: User.tcInvestment,
                                          pdf: User.termsPdf,
                                          setAcceptedFlag: () =>
                                              User.tcInvestment = 1,
                                          navigate: () => Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      InvestmentScreen(
                                                    isTcInvestmentCall: true,
                                                    isStaking: 0,
                                                    isBackToInvestmentMenu:
                                                        true,
                                                  ),
                                                ),
                                              ),
                                          directNavigate: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    InvestmentScreen(
                                                  isTcInvestmentCall: false,
                                                  isBackToInvestmentMenu: true,
                                                  isStaking: 0,
                                                ),
                                              ),
                                            );
                                          }),
                                ),
                              // CDG visible if hidecdg==0 OR debug
                              if (User.hidecdg == 0 || kDebugMode)
                                _GridCard(
                                  iconPath: StaticAssets.coinIcon,
                                  title: 'CDG',
                                  onTap: () =>
                                      TermsNavigator.maybeShowTermsThenNavigate(
                                          context: context,
                                          flagValue: User.tcCdg,
                                          pdf: User.tccdgpdf,
                                          setAcceptedFlag: () => User.tcCdg = 1,
                                          navigate: () => Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      CdgInvestmentDashboardScreen(
                                                    isTcInvestmentCall: true,
                                                  ),
                                                ),
                                              ),
                                          directNavigate: () {
                                            Navigator.pushNamedAndRemoveUntil(
                                                context,
                                                'cdgInvestmentDashboardScreen',
                                                (route) => false);
                                          }),
                                ),

                              // CDG USDC visible if hidecdgu==0 OR debug
                              // if (User.hidecdg == 0 || kDebugMode)
                                _GridCard(
                                  iconPath: StaticAssets.coinIcon,
                                  title: 'CDG USDC',
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          CdgUsdcInvestmentDashboardScreen(),
                                    ),
                                  ),
                                ),

                              // cloud mining visible if hideshocloudmine==0 OR debug
                              if (User.hideshocloudmine == 0 || kDebugMode)
                                _GridCard(
                                  iconPath: StaticAssets.cloudMiningIcon,
                                  title: 'Cloud Mining',
                                  onTap: () {
                                    Navigator.pushNamedAndRemoveUntil(
                                        context,
                                        'cloudMiningDashboardScreen',
                                        (r) => false);
                                  },
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: CustomFloatingActionButton());
  }
}

/* ================== APP BAR ================== */

Widget appBarSection(BuildContext context) {
  return Container(
    padding: const EdgeInsets.only(bottom: 20),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Investment Menu',
          style: GoogleFonts.inter(
              color: CustomColor.black,
              fontSize: 18,
              fontWeight: FontWeight.w500),
        ),
      ],
    ),
  );
}

/* ================== GRID TILE ================== */

class _GridCard extends StatelessWidget {
  final String iconPath, title;
  final VoidCallback? onTap;

  const _GridCard({
    required this.iconPath,
    required this.title,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final text = GoogleFonts.inter;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(5),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0x11000000)),
            borderRadius: BorderRadius.circular(18),
            color: CustomColor.hubContainerBgColor,
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomImageWidget(
                    imagePath: iconPath, imageType: 'svg', height: 24),
                const SizedBox(height: 10),
                Text(title,
                    textAlign: TextAlign.center,
                    style: text(fontSize: 12, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* ================== SMALL HELPER ================== */

class _Row extends StatelessWidget {
  final String label;
  final String value;

  const _Row({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final text = GoogleFonts.inter;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        Expanded(child: Text(label, style: text(fontSize: 13.5))),
        Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
                color: const Color(0xFFF5F6F8),
                borderRadius: BorderRadius.circular(8)),
            child: Text(value,
                style: text(fontSize: 13.5, fontWeight: FontWeight.w600))),
      ]),
    );
  }
}
