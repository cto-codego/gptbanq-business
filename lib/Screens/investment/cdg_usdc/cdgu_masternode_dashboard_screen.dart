import 'package:gptbanqbusiness/Screens/investment/bloc/investment_bloc.dart';
import 'package:gptbanqbusiness/Screens/investment/cdg_masternode/cdg_masternode_dashboard_screen.dart';
import 'package:gptbanqbusiness/Screens/investment/cdg_usdc/cdgu_masternode_log_details_screen.dart';
import 'package:gptbanqbusiness/utils/assets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:gptbanqbusiness/cutom_weidget/cutom_progress_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:page_transition/page_transition.dart';

import '../../../utils/input_fields/custom_color.dart';
import '../../../widgets/buttons/custom_floating_action_button.dart';
import '../../../widgets/toast/custom_toast.dart';
import 'active_cdgu_device_screen.dart';
import 'order_cdgu_masternode_sheet.dart';

class CdgUsdcMasternodeDashboardScreen extends StatefulWidget {
  const CdgUsdcMasternodeDashboardScreen({super.key});

  @override
  State<CdgUsdcMasternodeDashboardScreen> createState() =>
      _CdgUsdcMasternodeDashboardScreenState();
}

class _CdgUsdcMasternodeDashboardScreenState
    extends State<CdgUsdcMasternodeDashboardScreen> {
  final InvestmentBloc _investmentBloc = InvestmentBloc();

  Future<void> _onRefresh() async {
    _investmentBloc.add(CdgUsdcDashboardEvent());
    _investmentBloc.add(CdgUsdcDeviceListEvent());
    _investmentBloc.add(CdgUsdcAccountsEvent());
  }

  @override
  void initState() {
    super.initState();
    _investmentBloc.add(CdgUsdcDashboardEvent());
    _investmentBloc.add(CdgUsdcDeviceListEvent());
    _investmentBloc.add(CdgUsdcAccountsEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: BlocListener(
        bloc: _investmentBloc,
        listener: (context, InvestmentState state) {
          if (state.cdgDashboardModel?.status == 0) {
            CustomToast.showError(context, "Sorry!",
                state.cdgDashboardModel?.message ?? "Failed");
          }
        },
        child: BlocBuilder(
          bloc: _investmentBloc,
          builder: (context, InvestmentState state) {
            final dashboard = state.cdgDashboardModel;
            final balanceText = dashboard?.balance ?? "--";
            final logo = dashboard?.logo ?? "";
            final totalWorking = dashboard?.totalWorking ?? "0";
            final totalDevice = dashboard?.totalDevice ?? "0";
            final totalOffline = dashboard?.totalOffline ?? "0";
            final workingList = dashboard?.working ?? const [];
            final deviceList = dashboard?.device ?? const [];
            final offlineList = dashboard?.offline ?? const [];

            return SafeArea(
              child: ProgressHUD(
                inAsyncCall: state.isloading,
                child: Stack(
                  children: [
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Image.asset(
                        StaticAssets.cdgBg1,
                        height: 300,
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      child: Image.asset(
                        StaticAssets.cdgBg2,
                        width: 150,
                        height: 150,
                      ),
                    ),
                    RefreshIndicator(
                      onRefresh: _onRefresh,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 10),
                        children: [
                          // Header / App bar
                          Column(
                            children: [
                              _appBarSection(context),
                              const Divider(),
                              // Balance block
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 20),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    const SizedBox(height: 12),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        if (logo.isNotEmpty)
                                          Image.network(
                                            logo,
                                            height: 44,
                                            width: 44,
                                            fit: BoxFit.contain,
                                          )
                                        else
                                          const SizedBox(width: 44, height: 44),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  "Available Balance",
                                                  style: GoogleFonts.inter(
                                                      color:
                                                          Colors.grey.shade600,
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w500),
                                                ),
                                                Text(
                                                  balanceText,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: GoogleFonts.inter(
                                                      color: CustomColor.black,
                                                      fontSize: 24,
                                                      fontWeight:
                                                          FontWeight.w700),
                                                ),
                                              ]),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          // Action buttons
                          Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () {
                                        showModalBottomSheet(
                                          useSafeArea: true,
                                          context: context,
                                          isScrollControlled: true,
                                          elevation: 5,
                                          builder: (context) {
                                            return Padding(
                                              padding: EdgeInsets.only(
                                                bottom: MediaQuery.of(context)
                                                    .viewInsets
                                                    .bottom,
                                              ),
                                              child: SizedBox(
                                                height: MediaQuery.of(context)
                                                        .size
                                                        .height *
                                                    0.85,
                                                child:
                                                    const OrderCdgUsdcMasternodeSheet(),
                                              ),
                                            );
                                          },
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            CustomColor.primaryColor,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(100),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 20, vertical: 12),
                                      ),
                                      child: Text(
                                        "Order Masternode",
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.inter(
                                          color: CustomColor.whiteColor,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          PageTransition(
                                            type: PageTransitionType.scale,
                                            alignment: Alignment.center,
                                            isIos: true,
                                            duration: const Duration(
                                                microseconds: 500),
                                            child:
                                                const ActiveCdguDeviceScreen(),
                                          ),
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            CustomColor.primaryColor,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(100),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 20, vertical: 12),
                                      ),
                                      child: Text(
                                        "Active",
                                        style: GoogleFonts.inter(
                                          color: CustomColor.whiteColor,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          // Tabs + lists
                          DefaultTabController(
                            length: 3,
                            child: Column(
                              children: [
                                TabBar(
                                  labelColor: CustomColor.black,
                                  unselectedLabelColor: Colors.grey,
                                  indicatorColor: CustomColor.primaryColor,
                                  dividerColor: CustomColor.transparent,
                                  indicatorWeight: 0.2,
                                  indicatorPadding:
                                      const EdgeInsets.only(top: 5),
                                  padding: EdgeInsets.zero,
                                  labelPadding: const EdgeInsets.all(8),
                                  tabs: [
                                    Tab(
                                      child: Container(
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: CustomColor
                                              .dashboardProfileBorderColor,
                                          borderRadius:
                                              BorderRadius.circular(100),
                                          border: Border.all(
                                              color: const Color(0xff37E01A)),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        margin:
                                            const EdgeInsets.only(bottom: 10),
                                        child: Text(
                                          "Working : $totalWorking",
                                          style: GoogleFonts.inter(
                                            color: CustomColor.black,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Tab(
                                      child: Container(
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: CustomColor
                                              .dashboardProfileBorderColor,
                                          borderRadius:
                                              BorderRadius.circular(100),
                                          border:
                                              Border.all(color: Colors.grey),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        margin:
                                            const EdgeInsets.only(bottom: 10),
                                        child: Text(
                                          "Devices : $totalDevice",
                                          style: GoogleFonts.inter(
                                            color: CustomColor.black,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Tab(
                                      child: Container(
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: CustomColor
                                              .dashboardProfileBorderColor,
                                          borderRadius:
                                              BorderRadius.circular(100),
                                          border: Border.all(
                                              color: CustomColor.errorColor),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        margin:
                                            const EdgeInsets.only(bottom: 10),
                                        child: Text(
                                          "Offline : $totalOffline",
                                          style: GoogleFonts.inter(
                                            color: CustomColor.black,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.5,
                                  child: TabBarView(
                                    children: [
                                      // Working list
                                      ListView.builder(
                                        itemCount: workingList.length,
                                        itemBuilder: (context, index) {
                                          final item = workingList[index];
                                          return CdgDeviceListItem(
                                            deviceColor:
                                                item.status == "working"
                                                    ? CustomColor.green
                                                    : item.status == "offline"
                                                        ? CustomColor.errorColor
                                                        : Colors.grey,
                                            image: item.image,
                                            serialNumber: item.serialNumber,
                                            orderId: item.orderId,
                                            status: item.status,
                                            onTap: () {
                                              Navigator.push(
                                                context,
                                                PageTransition(
                                                  type:
                                                      PageTransitionType.scale,
                                                  alignment: Alignment.center,
                                                  isIos: true,
                                                  duration: const Duration(
                                                      microseconds: 500),
                                                  child:
                                                      CdguMasternodeLogDetailsScreen(
                                                    orderId: item.orderId ?? '',
                                                  ),
                                                ),
                                              );
                                            },
                                          );
                                        },
                                      ),
                                      // Devices list
                                      ListView.builder(
                                        itemCount: deviceList.length,
                                        itemBuilder: (context, index) {
                                          final item = deviceList[index];
                                          return CdgDeviceListItem(
                                            deviceColor:
                                                item.status == "working"
                                                    ? CustomColor.green
                                                    : item.status == "offline"
                                                        ? CustomColor.errorColor
                                                        : Colors.grey,
                                            image: item.image,
                                            serialNumber: item.serialNumber,
                                            orderId: item.orderId,
                                            status: item.status,
                                            onTap: () {
                                              Navigator.push(
                                                context,
                                                PageTransition(
                                                  type:
                                                      PageTransitionType.scale,
                                                  alignment: Alignment.center,
                                                  isIos: true,
                                                  duration: const Duration(
                                                      microseconds: 500),
                                                  child:
                                                      CdguMasternodeLogDetailsScreen(
                                                    orderId: item.orderId ?? '',
                                                  ),
                                                ),
                                              );
                                            },
                                          );
                                        },
                                      ),
                                      // Offline list
                                      ListView.builder(
                                        itemCount: offlineList.length,
                                        itemBuilder: (context, index) {
                                          final item = offlineList[index];
                                          return CdgDeviceListItem(
                                            deviceColor:
                                                item.status == "working"
                                                    ? CustomColor.green
                                                    : item.status == "offline"
                                                        ? CustomColor.errorColor
                                                        : Colors.grey,
                                            image: item.image,
                                            serialNumber: item.serialNumber,
                                            orderId: item.orderId,
                                            status: item.status,
                                            onTap: () {
                                              Navigator.push(
                                                context,
                                                PageTransition(
                                                  type:
                                                      PageTransitionType.scale,
                                                  alignment: Alignment.center,
                                                  isIos: true,
                                                  duration: const Duration(
                                                      microseconds: 500),
                                                  child:
                                                      CdguMasternodeLogDetailsScreen(
                                                    orderId: item.orderId ?? '',
                                                  ),
                                                ),
                                              );
                                            },
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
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
      floatingActionButton: const CustomFloatingActionButton(),
    );
  }

  Container _appBarSection(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.only(bottom: 10, top: 10),
      child: Text(
        'CDG USDC Masternode',
        style: GoogleFonts.inter(
            color: CustomColor.black,
            fontSize: 18,
            fontWeight: FontWeight.w500),
      ),
    );
  }
}
