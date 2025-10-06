import 'package:gptbanqbusiness/Screens/investment/bloc/investment_bloc.dart';
import 'package:gptbanqbusiness/utils/webview_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:gptbanqbusiness/cutom_weidget/cutom_progress_bar.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../utils/input_fields/custom_color.dart';
import '../../../widgets/buttons/custom_floating_action_button.dart';
import '../../../widgets/toast/custom_toast.dart';
import 'order_details_bottom_sheet.dart';

class CloudMiningDashboardScreen extends StatefulWidget {
  const CloudMiningDashboardScreen({super.key});

  @override
  State<CloudMiningDashboardScreen> createState() =>
      _CloudMiningDashboardScreenState();
}

class _CloudMiningDashboardScreenState
    extends State<CloudMiningDashboardScreen> {
  bool active = false;
  bool shownotification = true;
  final InvestmentBloc _investmentBloc = InvestmentBloc();
  TextEditingController storeController = TextEditingController();

  Future<void> _onRefresh() async {
    _investmentBloc.add(CloudMiningDashboardEvent());
    debugPrint('_onRefresh');
  }

  @override
  void initState() {
    super.initState();
    _investmentBloc.add(CloudMiningDashboardEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: BlocListener(
        bloc: _investmentBloc,
        listener: (context, InvestmentState state) {
          if (state.cloudMiningDashboardModel?.status == 0) {
            CustomToast.showError(context, "Sorry!",
                state.cloudMiningDashboardModel?.message ?? "Failed");
          }
        },
        child: BlocBuilder(
          bloc: _investmentBloc,
          builder: (context, InvestmentState state) {
            // 0 HIDE NO BUTTON, 1 SHOW UNSTAKE , 2 STAKE BUTTON
            final dashboard = state.cloudMiningDashboardModel;
            final balanceText = dashboard?.btcBalance ?? "--";
            final logo = dashboard?.btcImage ?? "";
            final btcAddress = dashboard?.btcAddress ?? "";
            final totalHashrate = dashboard?.totalHashrate ?? "--";
            final totalPowerKw = dashboard?.totalPowerKw ?? "--";
            final poolMiningUrl = dashboard?.transactionUrl ?? "--";
            final totalActive = dashboard?.totalActive.toString() ?? "0";
            final totalInProcess = dashboard?.totalInProcess.toString() ?? "0";
            final activeOrderList = dashboard?.activeOrderList ?? const [];
            final inProcessOrderList =
                dashboard?.inprocessOrderList ?? const [];

            return SafeArea(
              child: ProgressHUD(
                inAsyncCall: state.isloading,
                child: RefreshIndicator(
                  onRefresh: _onRefresh,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(
                        left: 10, right: 10, top: 10, bottom: 50),
                    children: [
                      Column(
                        children: [
                          appBarSection(context, state),
                          const Divider(),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      if (logo.isNotEmpty)
                                        Image.network(
                                          logo,
                                          height: 50,
                                          width: 50,
                                        )
                                      else
                                        const SizedBox(width: 50, height: 50),
                                    ],
                                  ),
                                ),
                                Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Text(
                                      "Available Balance",
                                      style: GoogleFonts.inter(
                                          color: Colors.grey,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w400),
                                    ),
                                    Text(
                                      balanceText,
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.inter(
                                          color: CustomColor.black,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  width: 10,
                                )
                              ],
                            ),
                          ),
                        ],
                      ),
                      // Totals row: Hashrate and Power
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8.0, vertical: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: _MetricTile(
                                icon: Icons.speed,
                                label: "Total Hashrate (TH/s)",
                                value: totalHashrate, // e.g. "320 TH/s"
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _MetricTile(
                                icon: Icons.bolt,
                                label: "Total Power (kW)",
                                value: totalPowerKw, // e.g. "12.4 kW"
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (btcAddress.isNotEmpty)
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.symmetric(vertical: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: CustomColor.hubContainerBgColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Text(
                                  "Btc Address: $btcAddress",
                                  textAlign: TextAlign.start,
                                  style: GoogleFonts.inter(
                                    color: CustomColor.primaryTextHintColor,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.copy,
                                    size: 18, color: Colors.black54),
                                onPressed: () {
                                  Clipboard.setData(
                                      ClipboardData(text: btcAddress));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text("Address copied")),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),

                      // Action buttons
                      Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.pushNamedAndRemoveUntil(
                                        context,
                                        'cloudMiningDeviceListScreen',
                                        (r) => true);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: CustomColor.primaryColor,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(100),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 20, vertical: 12),
                                  ),
                                  child: Text(
                                    "Order Now",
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
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            WebViewScreen(url: poolMiningUrl),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: CustomColor.primaryColor,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(100),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 20, vertical: 12),
                                  ),
                                  child: Text(
                                    "Pool Mining",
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
                      const SizedBox(height: 15),

                      // Tabs + lists
                      DefaultTabController(
                        length: 2,
                        child: Column(
                          children: [
                            TabBar(
                              labelColor: CustomColor.black,
                              unselectedLabelColor: Colors.grey,
                              indicatorColor: CustomColor.primaryColor,
                              dividerColor: CustomColor.transparent,
                              indicatorWeight: 0.2,
                              indicatorPadding: const EdgeInsets.only(top: 5),
                              padding: EdgeInsets.zero,
                              labelPadding: const EdgeInsets.all(8),
                              tabs: [
                                Tab(
                                  child: Container(
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: CustomColor
                                          .dashboardProfileBorderColor,
                                      borderRadius: BorderRadius.circular(100),
                                      // border: Border.all(
                                      //     color: const Color(0xff37E01A)),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    margin: const EdgeInsets.only(bottom: 10),
                                    child: Text(
                                      "Active : $totalActive",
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
                                      borderRadius: BorderRadius.circular(100),
                                      // border: Border.all(color: Colors.grey),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    margin: const EdgeInsets.only(bottom: 10),
                                    child: Text(
                                      "In process : $totalInProcess",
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
                            // Fix a sensible height that fits on most screens;
                            // since the parent is a ListView, this area can be tall safely.
                            SizedBox(
                              height: MediaQuery.of(context).size.height * 0.5,
                              child: TabBarView(
                                children: [
                                  ListView.builder(
                                    physics: NeverScrollableScrollPhysics(),
                                    itemCount: activeOrderList.length,
                                    itemBuilder: (context, index) {
                                      final item = activeOrderList[index];
                                      return CdgDeviceListItem(
                                        deviceColor: CustomColor.green,
                                        model: item.model ?? "",
                                        totalMachine: item.totalMachine ?? "",
                                        totalHashrateThS:
                                            item.totalHashrateThS ?? "",
                                        totalElectricityCost:
                                            item.totalElectryCost ?? "",
                                        status: item.status ?? "",
                                        onTap: () =>
                                            showOrderDetailsBottomSheet(
                                          context,
                                          model: item.model,
                                          status: item.status,
                                          totalMachine: item.totalMachine,
                                          totalHashrateThS:
                                              item.totalHashrateThS,
                                          totalElectryCost:
                                              item.totalElectryCost,
                                          totalPowerKw: item.totalPowerKw,
                                          electricityCostPerKwh:
                                              item.electricityCostPerKwh,
                                          nextEnergyCostDate:
                                              item.nextEnergyCostDate,
                                          statusColor: CustomColor.green,
                                        ),
                                      );
                                    },
                                  ),
                                  ListView.builder(
                                    physics: NeverScrollableScrollPhysics(),
                                    itemCount: inProcessOrderList.length,
                                    itemBuilder: (context, index) {
                                      final item = inProcessOrderList[index];
                                      return CdgDeviceListItem(
                                        deviceColor: Colors.grey,
                                        model: item.model ?? "",
                                        totalMachine: item.totalMachine ?? "",
                                        totalHashrateThS:
                                            item.totalHashrateThS ?? "",
                                        totalElectricityCost:
                                            item.totalElectryCost ?? "",
                                        status: item.status ?? "",
                                        onTap: () =>
                                            showOrderDetailsBottomSheet(
                                          context,
                                          model: item.model,
                                          status: item.status,
                                          totalMachine: item.totalMachine,
                                          totalHashrateThS:
                                              item.totalHashrateThS,
                                          totalElectryCost:
                                              item.totalElectryCost,
                                          totalPowerKw: item.totalPowerKw,
                                          electricityCostPerKwh:
                                              item.electricityCostPerKwh,
                                          nextEnergyCostDate:
                                              item.nextEnergyCostDate,
                                          statusColor: Colors.grey,
                                        ),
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
              ),
            );
          },
        ),
      ),
      floatingActionButton: const CustomFloatingActionButton(),
    );
  }

  Container appBarSection(BuildContext context, state) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.only(bottom: 10, top: 10),
      child: Text(
        'Cloud Mining',
        style: GoogleFonts.inter(
            color: CustomColor.black,
            fontSize: 18,
            fontWeight: FontWeight.w500),
      ),
    );
  }
}

class CdgDeviceListItem extends StatelessWidget {
  final String model;
  final String totalMachine;
  final String totalHashrateThS;
  final String totalElectricityCost;
  final String status;
  final Color deviceColor;
  final VoidCallback onTap;

  const CdgDeviceListItem({
    super.key,
    required this.model,
    required this.totalMachine,
    required this.totalHashrateThS,
    required this.totalElectricityCost,
    required this.status,
    required this.deviceColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.memory, size: 16, color: Colors.grey),
                        const SizedBox(width: 6),
                        Text(
                          "Model:",
                          style: GoogleFonts.inter(
                            color: Colors.grey[700],
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          model,
                          style: GoogleFonts.inter(
                            color: CustomColor.black,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.devices, size: 16, color: Colors.grey),
                        const SizedBox(width: 6),
                        Text(
                          "Total Machine:",
                          style: GoogleFonts.inter(
                            color: Colors.grey[700],
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          totalMachine,
                          style: GoogleFonts.inter(
                            color: CustomColor.black,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(Icons.speed, size: 16, color: Colors.grey),
                        const SizedBox(width: 6),
                        Text(
                          "Total Hashrate TH:",
                          style: GoogleFonts.inter(
                            color: Colors.grey[700],
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          totalHashrateThS,
                          style: GoogleFonts.inter(
                            color: CustomColor.black,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(Icons.electric_bolt,
                            size: 16, color: Colors.grey),
                        const SizedBox(width: 6),
                        Text(
                          "Total Electricity Cost:",
                          style: GoogleFonts.inter(
                            color: Colors.grey[700],
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          totalElectricityCost,
                          style: GoogleFonts.inter(
                            color: CustomColor.black,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Status badge aligned center right
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: deviceColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: GoogleFonts.inter(
                      color: CustomColor.whiteColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: CustomColor.hubContainerBgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: CustomColor.dashboardProfileBorderColor),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[700]),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: GoogleFonts.inter(
                      color: Colors.grey[700],
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    )),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    color: CustomColor.black,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
