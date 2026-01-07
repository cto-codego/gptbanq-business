import 'package:gptbanqbusiness/Screens/investment/bloc/investment_bloc.dart';
import 'package:gptbanqbusiness/utils/assets.dart';
import 'package:gptbanqbusiness/widgets/custom_image_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:gptbanqbusiness/widgets/custom_loading/cutom_progress_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:page_transition/page_transition.dart';

import '../../../l10n/app_localizations.dart'; // <-- added
import '../../../translation/dyn_text.dart';
import '../../../utils/input_fields/custom_color.dart';
import '../../../widgets/buttons/primary_button_widget.dart';
import '../../../widgets/toast/custom_toast.dart';
import '../models/cloud_mining_device_list_model.dart';
import 'cloud_mining_device_preview_screen.dart';

class CloudMiningDeviceListScreen extends StatefulWidget {
  const CloudMiningDeviceListScreen({super.key, this.isTcInvestmentCall});

  final bool? isTcInvestmentCall;

  @override
  State<CloudMiningDeviceListScreen> createState() =>
      _CloudMiningDeviceListScreenState();
}

class _CloudMiningDeviceListScreenState
    extends State<CloudMiningDeviceListScreen> {
  final InvestmentBloc _investmentBloc = InvestmentBloc();

  Future<void> _onRefresh() async {
    _investmentBloc.add(CloudMiningDeviceListEvent());
  }

  @override
  void initState() {
    super.initState();
    _investmentBloc.add(CloudMiningDeviceListEvent());
  }

  @override
  void dispose() {
    _investmentBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!; // <-- added

    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      body: BlocListener(
        bloc: _investmentBloc,
        listener: (context, InvestmentState state) {
          final status = state.cloudMiningDeviceListModel?.status;
          if (status == 0) {
            CustomToast.showError(
              context,
              t.toastSorry, // <-- localized
              state.cloudMiningDeviceListModel?.message ?? t.errorUnknown, // <-- localized fallback
            );
          }
        },
        child: BlocBuilder(
          bloc: _investmentBloc,
          builder: (context, InvestmentState state) {
            final data = state.cloudMiningDeviceListModel?.data;
            final devices = data?.machines ?? const [];
            final orderBtnText = (data?.btnName?.trim().isNotEmpty ?? false)
                ? data!.btnName!.trim()
                : t.buttonOrderNow; // <-- localized fallback

            return SafeArea(
              child: ProgressHUD(
                inAsyncCall: state.isloading,
                child: RefreshIndicator(
                  onRefresh: _onRefresh,
                  child: Padding(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _appBarSection(context, t), // <-- pass t
                        const SizedBox(height: 16),
                        Expanded(
                          child: devices.isEmpty
                              ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              const SizedBox(height: 180),
                              Center(
                                child: DynText(
                                  t.emptyNoDevices, // <-- localized
                                  style: GoogleFonts.inter(
                                    color:
                                    CustomColor.primaryTextHintColor,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                            ],
                          )
                              : ListView.builder(
                            itemCount: devices.length,
                            itemBuilder: (context, index) {
                              final machine = devices[index];
                              return _machineCard(
                                context,
                                machine,
                                orderBtnText,
                                t, // <-- pass t
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ---------- App bar ----------
  Widget _appBarSection(BuildContext context, AppLocalizations t) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.pop(context),
            child: CustomImageWidget(
              imagePath: StaticAssets.arrowNarrowLeft,
              width: 24,
              height: 24,
            ),
          ),
          const Spacer(),
          DynText(
            t.appbarDeviceList, // <-- localized
            style: GoogleFonts.inter(
              color: CustomColor.black,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          const SizedBox(width: 24),
        ],
      ),
    );
  }

  // ---------- Card ----------
  Widget _machineCard(
      BuildContext context,
      Machine machine,
      String buttonName,
      AppLocalizations t,
      ) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: CustomColor.dashboardBgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image and Title
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if ((machine.image ?? '').isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      machine.image!,
                      height: 70,
                      width: 70,
                      fit: BoxFit.cover,
                    ),
                  )
                else
                  Container(
                    height: 70,
                    width: 70,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: CustomColor.scaffoldBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.memory,
                        size: 32, color: Colors.blueGrey),
                  ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DynText(
                        (machine.model?.trim().isNotEmpty ?? false)
                            ? machine.model!.trim()
                            : t.labelUnknownModel, // <-- localized
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          color: CustomColor.black,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      DynText(
                        t.labelTotalCost, // <-- localized
                        style: GoogleFonts.inter(
                          color: CustomColor.primaryTextHintColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      DynText(
                        _usd6(machine.totalCostUsd),
                        style: GoogleFonts.inter(
                          color: CustomColor.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      DynText(
                        machine.tc ?? '',
                        style: GoogleFonts.inter(
                          color: CustomColor.primaryTextHintColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1, thickness: 1, color: Color(0xFFF0F0F0)),
            const SizedBox(height: 16),

            // Specs in required order:
            _specRow(Icons.bolt, t.specPowerKw, _num6(machine.powerKw)), // <-- localized
            const SizedBox(height: 12),
            _specRow(Icons.electric_bolt, t.specElectricityPerKwh,
                _usd6(machine.electricityCostPerKwh)), // <-- localized
            const SizedBox(height: 12),
            _specRow(Icons.energy_savings_leaf, t.specDailyEnergyCost,
                _usd6(machine.dailyEnergyCostUsd)), // <-- localized
            const SizedBox(height: 12),
            _specRow(Icons.speed, t.specHashrateThs,
                _num6(machine.hashrateThS)), // <-- localized
            const SizedBox(height: 12),
            _specRow(Icons.attach_money, t.specDailyRevenueUsd,
                _usd6(machine.dailyRevenueUsd)), // <-- localized
            const SizedBox(height: 12),
            _specRow(Icons.trending_up, t.specDailyNetProfit,
                _usd6(machine.dailyNetProfitUsd)), // <-- localized
            const SizedBox(height: 16),

            PrimaryButtonWidget(
              onPressed: () {
                final id = machine.deviceId ?? '';
                Navigator.push(
                  context,
                  PageTransition(
                    type: PageTransitionType.scale,
                    alignment: Alignment.center,
                    isIos: true,
                    duration: const Duration(milliseconds: 300),
                    child: CloudMiningDevicePreviewScreen(
                      deviceId: id,
                    ),
                  ),
                );
              },
              buttonText: buttonName, // <-- use resolved string directly
            ),
          ],
        ),
      ),
    );
  }

  Widget _specRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: CustomColor.primaryColor),
        const SizedBox(width: 8),
        Expanded(
          child: DynText(
            label,
            style: GoogleFonts.inter(
              color: CustomColor.primaryTextHintColor,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        DynText(
          value,
          style: GoogleFonts.inter(
            color: CustomColor.black,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // ---------- formatting helpers (up to 6 decimals, trim zeros) ----------
  String _usd6(dynamic v) {
    final d = _toDouble(v);
    if (d == null) return '-';
    return '\$${_fmt6(d)}';
  }

  String _num6(dynamic v) {
    final d = _toDouble(v);
    if (d == null) return '-';
    return _fmt6(d);
  }

  String _fmt6(double n) {
    String s = n.toStringAsFixed(6);
    s = s.replaceAll(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  double? _toDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    if (v is String) {
      final s = v.trim();
      if (s.isEmpty) return null;
      return double.tryParse(s.replaceAll(',', ''));
    }
    return null;
  }
}
