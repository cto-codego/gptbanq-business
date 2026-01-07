import 'package:gptbanqbusiness/Screens/investment/bloc/investment_bloc.dart';
import 'package:gptbanqbusiness/utils/webview_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:gptbanqbusiness/widgets/custom_loading/cutom_progress_bar.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../l10n/app_localizations.dart'; // <-- added
import '../../../translation/dyn_text.dart';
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
    final t = AppLocalizations.of(context)!; // <-- added

    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: BlocListener(
        bloc: _investmentBloc,
        listener: (context, InvestmentState state) {
          if (state.cloudMiningDashboardModel?.status == 0) {
            CustomToast.showError(
              context,
              t.toastSorry, // <-- localized
              state.cloudMiningDashboardModel?.message ?? "Failed",
            );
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
                                    DynText(
                                      t.labelAvailableBalance, // <-- localized
                                      style: GoogleFonts.inter(
                                          color: Colors.grey,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w400),
                                    ),
                                    DynText(
                                      balanceText,
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.inter(
                                          color: CustomColor.black,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 10)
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
                                label: t.totalHashrateLabel, // <-- localized
                                value: totalHashrate,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _MetricTile(
                                icon: Icons.bolt,
                                label: t.totalPowerLabel, // <-- localized
                                value: totalPowerKw,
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
                                  "${t.btcAddressLabel} $btcAddress",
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
                                  CustomToast.showSuccess(
                                    context,
                                    t.toastHey,
                                    t.addressCopied ?? "Failed",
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
                                  child: DynText(
                                    t.orderNow, // <-- localized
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
                              if (poolMiningUrl.isNotEmpty || kDebugMode)
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () {
                                      if (poolMiningUrl.isNotEmpty) {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => WebViewScreen(
                                                url: poolMiningUrl),
                                          ),
                                        );
                                      } else {
                                        CustomToast.showError(
                                          context,
                                          t.toastSorry, // <-- localized
                                          "Not available right now",
                                        );
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: CustomColor.primaryColor,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(100),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 20, vertical: 12),
                                    ),
                                    child: DynText(
                                      t.poolMining, // <-- localized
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
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    margin: const EdgeInsets.only(bottom: 10),
                                    child: DynText(
                                      "${t.tabActive} $totalActive",
                                      // <-- localized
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
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    margin: const EdgeInsets.only(bottom: 10),
                                    child: DynText(
                                      "${t.tabInProcess} $totalInProcess",
                                      // <-- localized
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
                              height: MediaQuery.of(context).size.height * 0.5,
                              child: TabBarView(
                                children: [
                                  ListView.builder(
                                    physics:
                                        const NeverScrollableScrollPhysics(),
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
                                    physics:
                                        const NeverScrollableScrollPhysics(),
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
    final t = AppLocalizations.of(context)!; // <-- added
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.only(bottom: 10, top: 10),
      child: DynText(
        t.cloudMiningTitle, // <-- localized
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
    final t = AppLocalizations.of(context)!; // <-- added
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
                        DynText(
                          t.modelLabel, // <-- localized
                          style: GoogleFonts.inter(
                            color: Colors.grey[700],
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(width: 4),
                        DynText(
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
                        DynText(
                          t.totalMachineLabel, // <-- localized
                          style: GoogleFonts.inter(
                            color: Colors.grey[700],
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(width: 4),
                        DynText(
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
                        DynText(
                          t.totalHashrateThLabel, // <-- localized
                          style: GoogleFonts.inter(
                            color: Colors.grey[700],
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(width: 4),
                        DynText(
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
                        DynText(
                          t.totalElectricityCostLabel, // <-- localized
                          style: GoogleFonts.inter(
                            color: Colors.grey[700],
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(width: 4),
                        DynText(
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
                  child: DynText(
                    status,
                    // (server-provided); localize only if you map values separately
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
                DynText(label,
                    style: GoogleFonts.inter(
                      color: Colors.grey[700],
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    )),
                const SizedBox(height: 2),
                DynText(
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

Container appBarSection(BuildContext context, state) {
  final t = AppLocalizations.of(context)!; // <-- added
  return Container(
    alignment: Alignment.center,
    padding: const EdgeInsets.only(bottom: 10, top: 10),
    child: DynText(
      t.cloudMiningTitle, // <-- localized
      style: GoogleFonts.inter(
          color: CustomColor.black, fontSize: 18, fontWeight: FontWeight.w500),
    ),
  );
}
