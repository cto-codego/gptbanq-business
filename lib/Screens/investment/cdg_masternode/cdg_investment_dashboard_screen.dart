import 'dart:io';

import 'package:gptbanqbusiness/Screens/investment/bloc/investment_bloc.dart';
import 'package:gptbanqbusiness/utils/assets.dart';
import 'package:gptbanqbusiness/widgets/custom_image_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:gptbanqbusiness/constant_string/User.dart';
import 'package:gptbanqbusiness/cutom_weidget/cutom_progress_bar.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../utils/input_fields/custom_color.dart';
import '../../../utils/strings.dart';
import '../../../widgets/buttons/custom_floating_action_button.dart';
import '../../../widgets/buttons/primary_button_widget.dart';
import '../../../widgets/toast/custom_toast.dart';

class CdgInvestmentDashboardScreen extends StatefulWidget {
  CdgInvestmentDashboardScreen({super.key, this.isTcInvestmentCall});

  bool? isTcInvestmentCall;

  @override
  State<CdgInvestmentDashboardScreen> createState() =>
      _CdgInvestmentDashboardScreenState();
}

class _CdgInvestmentDashboardScreenState
    extends State<CdgInvestmentDashboardScreen> {
  bool active = false;

  bool shownotification = true;
  final InvestmentBloc _investmentBloc = InvestmentBloc();

  Future<void> _onRefresh() async {
    debugPrint('_onRefresh');

    _investmentBloc.add(CdgDeviceListEvent());
  }

  @override
  void initState() {
    super.initState();

    _investmentBloc.add(CdgDeviceListEvent());

    if (widget.isTcInvestmentCall == true) {
      _investmentBloc.add(SwiftTermsEvent(
          type: "cdg", deviceType: Platform.isAndroid ? "android" : "ios"));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      appBar: AppBar(
        title: Text(
          '${Strings.coinName} Investment Dashboard',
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
        // leading: InkWell(
        //   onTap: () {
        //     Navigator.pop(context);
        //   },
        //   child: Padding(
        //     padding: const EdgeInsets.all(14.0),
        //     child: CustomImageWidget(
        //       imagePath: StaticAssets.arrowNarrowLeft,
        //       width: 15,
        //       height: 15,
        //     ),
        //   ),
        // ),
      ),
      body: BlocListener(
          bloc: _investmentBloc,
          listener: (context, InvestmentState state) {
            if (state.statusModel?.status == 0) {
              CustomToast.showError(
                  context, "Sorry!", state.statusModel!.message!);
            }

            if (state.cdgDeviceListModel?.status == 1) {
              User.isCdgShow = state.cdgDeviceListModel!.isCdg!;
            } else if (state.cdgDeviceListModel?.status == 0) {
              CustomToast.showError(
                  context, "Sorry!", state.cdgDeviceListModel!.message!);
            }
          },
          child: BlocBuilder(
              bloc: _investmentBloc,
              builder: (context, InvestmentState state) {
                // final isInvestVisible = kDebugMode || User.hidecdg == 0;

                return SafeArea(
                  child: ProgressHUD(
                    inAsyncCall: state.isloading,
                    child: RefreshIndicator(
                      onRefresh: _onRefresh,
                      child: Padding(
                        padding: EdgeInsets.only(
                            left: 16, right: 16, top: 10, bottom: 60),
                        child:  Column(
                          children: [
                            Expanded(
                              child: ListView.builder(
                                itemCount: state.cdgDeviceListModel!.data!.length,
                                itemBuilder: (context, index) {
                                  debugPrint(state.cdgDeviceListModel!.data!.length.toString());
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    child: InkWell(
                                      onTap: () {},
                                      child: Container(
                                        padding: const EdgeInsets.all(16),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(16),
                                          color: CustomColor.hubContainerBgColor,
                                        ),
                                        child: Column(
                                          children: [
                                            if (state.cdgDeviceListModel!.data![index].image!
                                                .isNotEmpty)
                                              Image.network(
                                                state.cdgDeviceListModel!.data![index].image!,
                                                height: 100,
                                              ),
                                            Padding(
                                              padding: const EdgeInsets.symmetric(vertical: 8),
                                              child: Text(
                                                state.cdgDeviceListModel!.data![index].type!,
                                                textAlign: TextAlign.center,
                                                style: GoogleFonts.inter(
                                                  color: CustomColor.black,
                                                  fontSize: 25,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 8, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: CustomColor.stakingSmallContainerColor,
                                                borderRadius: BorderRadius.circular(16),
                                                border: Border.all(
                                                  color: CustomColor.dashboardProfileBorderColor,
                                                ),
                                              ),
                                              child: RichText(
                                                textAlign: TextAlign.center,
                                                text: TextSpan(
                                                  text: 'Guaranteed earnings ',
                                                  style: GoogleFonts.inter(
                                                    color: CustomColor.black.withValues(alpha: 0.7),
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                  children: [
                                                    TextSpan(
                                                      text:
                                                      'up to ${state.cdgDeviceListModel!.data![index].labelProfit}',
                                                      style: GoogleFonts.inter(
                                                        color: CustomColor.black.withValues(alpha: 0.7),
                                                        fontSize: 13,
                                                        fontWeight: FontWeight.w700,
                                                      ),
                                                    ),
                                                    TextSpan(
                                                      text: ' per day',
                                                      style: GoogleFonts.inter(
                                                        color: CustomColor.black.withValues(alpha: 0.7),
                                                        fontSize: 13,
                                                        fontWeight: FontWeight.w400,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 10),
                                            Column(
                                              children: [
                                                Row(
                                                  children: [
                                                    const Icon(Icons.check_circle_outline,
                                                        color: Colors.green, size: 18),
                                                    const SizedBox(width: 10),
                                                    Expanded(
                                                      child: Text(
                                                        'Earn ${state.cdgDeviceListModel!.data![index].labelProfit} per day, with a minimum equivalent of ${state.cdgDeviceListModel!.data![index].labelEnduserProfit} daily.',
                                                        style: GoogleFonts.inter(
                                                          color: CustomColor.primaryTextHintColor,
                                                          fontSize: 14,
                                                          fontWeight: FontWeight.w400,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 5),
                                                Row(
                                                  children: [
                                                    const Icon(Icons.check_circle_outline,
                                                        color: Colors.green, size: 18),
                                                    const SizedBox(width: 10),
                                                    Expanded(
                                                      child: Text(
                                                        'Receive your CDG every 24 hours, with no delays',
                                                        style: GoogleFonts.inter(
                                                          color: CustomColor.primaryTextHintColor,
                                                          fontSize: 14,
                                                          fontWeight: FontWeight.w400,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 5),
                                                Row(
                                                  children: [
                                                    const Icon(Icons.check_circle_outline,
                                                        color: Colors.green, size: 18),
                                                    const SizedBox(width: 10),
                                                    Expanded(
                                                      child: Text(
                                                        'Your earnings are withdrawable at any time',
                                                        style: GoogleFonts.inter(
                                                          color: CustomColor.primaryTextHintColor,
                                                          fontSize: 14,
                                                          fontWeight: FontWeight.w400,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 5),
                                                Row(
                                                  children: [
                                                    const Icon(Icons.check_circle_outline,
                                                        color: Colors.green, size: 18),
                                                    const SizedBox(width: 10),
                                                    Expanded(
                                                      child: Text(
                                                        'Activate your masternode and enjoy passive income effortlessly.',
                                                        style: GoogleFonts.inter(
                                                          color: CustomColor.primaryTextHintColor,
                                                          fontSize: 14,
                                                          fontWeight: FontWeight.w400,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 10),
                                            Image.asset(
                                              StaticAssets.cdgCurrencyIcon,
                                              height: 57,
                                            ),
                                          ],
                                        ),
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
                                  'cdgMasternodeDashboardScreen',
                                      (route) => false,
                                );
                              },
                              buttonText: 'Dashboard',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              })),
      floatingActionButton: CustomFloatingActionButton(),
    );
  }

  Container appBarSection(BuildContext context, state) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.only(bottom: 20, top: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkWell(
            onTap: () {
              Navigator.pop(context);
            },
            child: CustomImageWidget(
              imagePath: StaticAssets.arrowNarrowLeft,
              width: 24,
              height: 24,
            ),
          ),
          Text(
            'Investment Dashboard',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
                color: CustomColor.black,
                fontSize: 18,
                fontWeight: FontWeight.w500),
          ),
          SizedBox(
            width: 24,
            height: 24,
          )
        ],
      ),
    );
  }
}
