import 'package:gptbanqbusiness/Screens/investment/bloc/investment_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:gptbanqbusiness/cutom_weidget/cutom_progress_bar.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../utils/input_fields/custom_color.dart';
import '../../../widgets/buttons/default_back_button_widget.dart';
import '../../../widgets/toast/custom_toast.dart';

class CdguMasternodeLogDetailsScreen extends StatefulWidget {
  const CdguMasternodeLogDetailsScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<CdguMasternodeLogDetailsScreen> createState() =>
      _CdguMasternodeLogDetailsScreenState();
}

class _CdguMasternodeLogDetailsScreenState
    extends State<CdguMasternodeLogDetailsScreen> {
  final InvestmentBloc _investmentBloc = InvestmentBloc();
  bool isDailyRewards = true;

  Future<void> _onRefresh() async {
    _investmentBloc.add(CdgUsdcProfitLogEvent(orderId: widget.orderId));
  }

  @override
  void initState() {
    super.initState();
    _investmentBloc.add(CdgUsdcProfitLogEvent(orderId: widget.orderId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: BlocListener(
        bloc: _investmentBloc,
        listener: (context, InvestmentState state) {
          if (state.cdguProfitLogModel?.status == 0) {
            CustomToast.showError(
                context, "Sorry!", state.cdguProfitLogModel?.message ?? 'Failed');
          }
        },
        child: BlocBuilder(
          bloc: _investmentBloc,
          builder: (context, InvestmentState state) {
            final model = state.cdguProfitLogModel;
            final logs = model?.logs ?? const [];
            return SafeArea(
              child: ProgressHUD(
                inAsyncCall: state.isloading,
                child: RefreshIndicator(
                  onRefresh: _onRefresh,
                  child: Container(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _appBarSection(context),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 68,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 10),
                                decoration: BoxDecoration(
                                  borderRadius: const BorderRadius.all(
                                    Radius.circular(10),
                                  ),
                                  border: Border.all(
                                      color:
                                          Colors.grey.withValues(alpha: 0.2)),
                                  color: CustomColor.dashboardProfileBorderColor,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Serial Number",
                                          style: GoogleFonts.inter(
                                              color: CustomColor.black,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w500),
                                        ),
                                        SizedBox(
                                          width: 100,
                                          child: Text(
                                            (model?.serialNumber ?? '').isNotEmpty
                                                ? model!.serialNumber!
                                                : "Pending",
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.inter(
                                                color: CustomColor.black,
                                                fontSize: 10,
                                                fontWeight: FontWeight.w500),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if ((model?.deviceStatus ?? '').isNotEmpty)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                            color: Colors.indigo,
                                            borderRadius:
                                                BorderRadius.circular(16),
                                            border: Border.all(
                                              color: const Color(0xff37E01A),
                                            )),
                                        child: Text(
                                          model?.deviceStatus ?? '',
                                          textAlign: TextAlign.center,
                                          style: GoogleFonts.inter(
                                            color: CustomColor.whiteColor,
                                            fontSize: 8,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      )
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Container(
                                height: 68,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 10),
                                decoration: BoxDecoration(
                                  borderRadius: const BorderRadius.all(
                                    Radius.circular(10),
                                  ),
                                  border: Border.all(
                                      color:
                                          Colors.grey.withValues(alpha: 0.2)),
                                  color: CustomColor.dashboardProfileBorderColor,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Text(
                                      "Total Paid",
                                      style: GoogleFonts.inter(
                                          color: CustomColor.black,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500),
                                    ),
                                    if ((model?.totalEnduserProfit ?? '')
                                        .isNotEmpty)
                                      Text(
                                        model?.totalEnduserProfit ?? '',
                                        style: GoogleFonts.inter(
                                            color: CustomColor.black,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Container(
                          margin: const EdgeInsets.symmetric(vertical: 10),
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            color: CustomColor.currencyCustomSelectorColor,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  onTap: () {
                                    setState(() {
                                      isDailyRewards = true;
                                    });
                                  },
                                  child: Container(
                                    height: 41,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(24),
                                      color: isDailyRewards
                                          ? Colors.indigo
                                          : CustomColor
                                              .currencyCustomSelectorColor,
                                    ),
                                    child: Text(
                                      'Daily Rewards',
                                      style: GoogleFonts.inter(
                                          color: isDailyRewards
                                              ? CustomColor.whiteColor
                                              : Colors.grey
                                                  .withValues(alpha: 0.6),
                                          fontSize: 13,
                                          fontWeight: FontWeight.w400),
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: InkWell(
                                  onTap: () {
                                    setState(() {
                                      isDailyRewards = false;
                                    });
                                  },
                                  child: Container(
                                    height: 41,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(24),
                                      color: isDailyRewards
                                          ? CustomColor
                                              .currencyCustomSelectorColor
                                          : Colors.indigo,
                                    ),
                                    child: Text(
                                      'Online Hours',
                                      style: GoogleFonts.inter(
                                          color: isDailyRewards
                                              ? Colors.grey
                                              : CustomColor.whiteColor,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w400),
                                    ),
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            itemCount: logs.length,
                            itemBuilder: (context, index) {
                              final log = logs[index];
                              final year = model?.year ?? '';
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (index == 0 && year.isNotEmpty)
                                    Container(
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 0),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 0),
                                      child: Text(
                                        year,
                                        style: GoogleFonts.inter(
                                          color: Colors.grey,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  Container(
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 2),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                    decoration: const BoxDecoration(
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(16),
                                      ),
                                      color: CustomColor.whiteColor,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            log.paidDate ?? '',
                                            style: GoogleFonts.inter(
                                              color: CustomColor.black,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          isDailyRewards
                                              ? (log.labelProfit?.isNotEmpty ==
                                                      true
                                                  ? log.labelProfit!
                                                  : '${log.profit ?? ''} USDC')
                                              : (log.hours ?? '--'),
                                          style: GoogleFonts.inter(
                                            color: CustomColor.black,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                ],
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

  Padding _appBarSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 30, top: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          DefaultBackButtonWidget(onTap: () {
            Navigator.pop(context);
          }),
          Text(
            'Details',
            style: GoogleFonts.inter(
                color: CustomColor.black,
                fontSize: 18,
                fontWeight: FontWeight.w500),
          ),
          const SizedBox(width: 20)
        ],
      ),
    );
  }
}
