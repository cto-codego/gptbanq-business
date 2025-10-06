
import 'package:gptbanqbusiness/Screens/investment/bloc/investment_bloc.dart';
import 'package:gptbanqbusiness/utils/assets.dart';
import 'package:gptbanqbusiness/widgets/custom_image_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:gptbanqbusiness/cutom_weidget/cutom_progress_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:page_transition/page_transition.dart';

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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      body: BlocListener(
        bloc: _investmentBloc,
        listener: (context, InvestmentState state) {
          final status = state.cloudMiningDeviceListModel?.status;
          if (status == 0) {
            CustomToast.showError(
              context,
              "Sorry!",
              state.cloudMiningDeviceListModel?.message ?? 'Unknown error',
            );
          }
        },
        child: BlocBuilder(
          bloc: _investmentBloc,
          builder: (context, InvestmentState state) {
            final data = state.cloudMiningDeviceListModel?.data;
            final devices = data?.machines ?? const [];

            return SafeArea(
              child: ProgressHUD(
                inAsyncCall: state.isloading,
                child: RefreshIndicator(
                  onRefresh: _onRefresh,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _appBarSection(context),
                        const SizedBox(height: 16),
                        Expanded(
                          child: devices.isEmpty
                              ? ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  children: [
                                    const SizedBox(height: 180),
                                    Center(
                                      child: Text(
                                        'No devices found',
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
                                        machine, data?.btnName ?? "Order Now");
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
  Widget _appBarSection(BuildContext context) {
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
          Text(
            'Device List',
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
  Widget _machineCard(Machine machine, String buttonName) {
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
                      Text(
                        machine.model ?? 'Unknown model',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          color: CustomColor.black,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Total Cost',
                        style: GoogleFonts.inter(
                          color: CustomColor.primaryTextHintColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        _usd6(machine.totalCostUsd),
                        style: GoogleFonts.inter(
                          color: CustomColor.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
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
            _specRow(Icons.bolt, 'Power (KW)', _num6(machine.powerKw)),
            const SizedBox(height: 12),
            _specRow(Icons.electric_bolt, 'Electricity (per kWh)',
                _usd6(machine.electricityCostPerKwh)),
            const SizedBox(height: 12),
            _specRow(Icons.energy_savings_leaf, 'Daily energy cost',
                _usd6(machine.dailyEnergyCostUsd)),
            const SizedBox(height: 12),
            _specRow(
                Icons.speed, 'Hashrate (TH/s)', _num6(machine.hashrateThS)),
            const SizedBox(height: 12),
            _specRow(Icons.attach_money, 'Daily revenue (USD)',
                _usd6(machine.dailyRevenueUsd)),
            const SizedBox(height: 12),
            _specRow(Icons.trending_up, 'Daily net profit',
                _usd6(machine.dailyNetProfitUsd)),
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
              buttonText: buttonName ?? "Order Now",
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
          child: Text(
            label,
            style: GoogleFonts.inter(
              color: CustomColor.primaryTextHintColor,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Text(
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
    // keep up to 6 decimals, remove trailing zeros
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
