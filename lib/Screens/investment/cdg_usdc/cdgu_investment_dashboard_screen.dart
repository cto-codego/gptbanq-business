import 'package:gptbanqbusiness/Screens/investment/bloc/investment_bloc.dart';
import 'package:gptbanqbusiness/Models/cdg/cdgu_device_list_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:gptbanqbusiness/constant_string/User.dart';
import 'package:gptbanqbusiness/cutom_weidget/cutom_progress_bar.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../utils/input_fields/custom_color.dart';
import '../../../widgets/buttons/custom_floating_action_button.dart';
import '../../../widgets/buttons/primary_button_widget.dart';
import '../../../widgets/toast/custom_toast.dart';

class CdgUsdcInvestmentDashboardScreen extends StatefulWidget {
  const CdgUsdcInvestmentDashboardScreen({super.key, this.isTcInvestmentCall});

  final bool? isTcInvestmentCall;

  @override
  State<CdgUsdcInvestmentDashboardScreen> createState() =>
      _CdgUsdcInvestmentDashboardScreenState();
}

class _CdgUsdcInvestmentDashboardScreenState
    extends State<CdgUsdcInvestmentDashboardScreen> {
  final InvestmentBloc _investmentBloc = InvestmentBloc();

  Future<void> _onRefresh() async {
    _investmentBloc.add(CdgUsdcDeviceListEvent());
  }

  @override
  void initState() {
    super.initState();
    _investmentBloc.add(CdgUsdcDeviceListEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      appBar: AppBar(
        title: Text(
          'CDG USDC Investment Dashboard',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
              color: CustomColor.black,
              fontSize: 18,
              fontWeight: FontWeight.w500),
        ),
        backgroundColor: CustomColor.scaffoldBg,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: BlocListener(
          bloc: _investmentBloc,
          listener: (context, InvestmentState state) {
            if (state.cdguDeviceListModel?.status == 0) {
              CustomToast.showError(
                  context, "Sorry!", state.cdguDeviceListModel!.message ?? 'Failed');
            }
          },
          child: BlocBuilder(
              bloc: _investmentBloc,
              builder: (context, InvestmentState state) {
                final devices = state.cdguDeviceListModel?.data ?? [];
                final isVisible = kDebugMode || User.hidecdg == 0;

                return SafeArea(
                  child: ProgressHUD(
                    inAsyncCall: state.isloading,
                    child: RefreshIndicator(
                      onRefresh: _onRefresh,
                      child: Padding(
                        padding: const EdgeInsets.only(
                            left: 16, right: 16, top: 10, bottom: 60),
                        child: isVisible && devices.isNotEmpty
                            ? Column(
                                children: [
                                  Expanded(
                                    child: ListView.builder(
                                      itemCount: devices.length,
                                      itemBuilder: (context, index) {
                                        final device = devices[index];
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 10),
                                          child: Container(
                                            padding: const EdgeInsets.all(16),
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              color: CustomColor
                                                  .hubContainerBgColor,
                                            ),
                                            child: Column(
                                              children: [
                                                if ((device.image2 ?? device.image ?? '').isNotEmpty)
                                                  Image.network(
                                                    device.image2 ?? device.image!,
                                                    height: 100,
                                                    errorBuilder: (_, __, ___) =>
                                                        const SizedBox.shrink(),
                                                  ),
                                                Padding(
                                                  padding: const EdgeInsets
                                                      .symmetric(vertical: 8),
                                                  child: Text(
                                                    device.type ?? 'CDG USDC',
                                                    textAlign: TextAlign.center,
                                                    style: GoogleFonts.inter(
                                                      color: CustomColor.black,
                                                      fontSize: 25,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                ),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 8,
                                                      vertical: 4),
                                                  decoration: BoxDecoration(
                                                    color: CustomColor
                                                        .stakingSmallContainerColor,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            16),
                                                    border: Border.all(
                                                      color: CustomColor
                                                          .dashboardProfileBorderColor,
                                                    ),
                                                  ),
                                                  child: RichText(
                                                    textAlign: TextAlign.center,
                                                    text: TextSpan(
                                                      text:
                                                          'Guaranteed earnings ',
                                                      style: GoogleFonts.inter(
                                                        color: CustomColor.black
                                                            .withValues(alpha: 0.7),
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                      children: [
                                                        TextSpan(
                                                          text:
                                                              'up to ${device.labelProfit ?? device.userProfitUsdc ?? '--'}',
                                                          style:
                                                              GoogleFonts.inter(
                                                            color: CustomColor
                                                                .black
                                                                .withValues(alpha: 
                                                                    0.7),
                                                            fontSize: 13,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                          ),
                                                        ),
                                                        TextSpan(
                                                          text: ' per day',
                                                          style:
                                                              GoogleFonts.inter(
                                                            color: CustomColor
                                                                .black
                                                                .withValues(alpha: 
                                                                    0.7),
                                                            fontSize: 13,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 10),
                                                Column(
                                                  children: [
                                                    ..._buildInfoRows(device),
                                                  ],
                                                ),
                                                const SizedBox(height: 10),
                                                // Image.asset(
                                                //   StaticAssets.cdgCurrencyIcon,
                                                //   height: 57,
                                                // ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  PrimaryButtonWidget(
                                    onPressed: () {
                                      Navigator.pushNamedAndRemoveUntil(
                                        context,
                                        'cdgUsdcMasternodeDashboardScreen',
                                        (route) => false,
                                      );
                                    },
                                    buttonText: 'Dashboard',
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
              })),
      floatingActionButton: CustomFloatingActionButton(),
    );
  }

  Widget _bulletRow(String text) {
    return Row(
      children: [
        const Icon(Icons.check_circle_outline, color: Colors.green, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.inter(
              color: CustomColor.primaryTextHintColor,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildInfoRows(CdguDatum device) {
    final rows = <String>[];
    final dailyProfit = device.labelProfit ?? device.userProfitUsdc ?? '--';
    final minimumPayout = _normalizeUsdcAmount(device.endUserProfitUsdc);

    rows.add(
      'Profit currency: USDC. Daily profit $dailyProfit. Minimum payout $minimumPayout/day.',
    );

    if ((device.activationFeeUsdc ?? '').toString().isNotEmpty) {
      rows.add('Activation fee: ${device.activationFeeUsdc} USDC (free when 0.00).');
    }

    if ((device.contractLabel ?? '').toString().isNotEmpty) {
      rows.add('Contract plan: ${device.contractLabel}');
    }

    if ((device.labelProfitPhase1 ?? '').toString().isNotEmpty) {
      rows.add('Phase 1: ${device.labelProfitPhase1}');
    }

    if ((device.labelProfitPhase2 ?? '').toString().isNotEmpty) {
      rows.add('Phase 2: ${device.labelProfitPhase2}');
    }

    if ((device.totalContractRevenue ?? '').toString().isNotEmpty) {
      rows.add('Total contract revenue: ${device.totalContractRevenue}');
    }

    final widgets = <Widget>[];
    for (var i = 0; i < rows.length; i++) {
      widgets.add(_bulletRow(rows[i]));
      if (i != rows.length - 1) {
        widgets.add(const SizedBox(height: 5));
      }
    }
    return widgets;
  }

  String _normalizeUsdcAmount(String? value) {
    final raw = (value ?? '').trim();
    if (raw.isEmpty) return '-- USDC';

    if (raw.contains(r'$')) {
      final cleaned = raw.replaceAll(r'$', '').trim();
      return '$cleaned USDC';
    }

    if (raw.toUpperCase().contains('USDC')) {
      return raw;
    }

    return '$raw USDC';
  }
}
