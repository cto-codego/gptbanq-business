import 'dart:async';
import 'dart:io';

import 'package:gptbanqbusiness/Models/Crypto_coins_model.dart';
import 'package:gptbanqbusiness/Screens/crypto_screen/Euro_screen.dart';
import 'package:gptbanqbusiness/Screens/crypto_screen/bloc/crypto_bloc.dart';
import 'package:gptbanqbusiness/Screens/crypto_screen/coin_details.dart';
import 'package:gptbanqbusiness/Screens/crypto_screen/push/crypto_push_notification_section.dart';
import 'package:gptbanqbusiness/constant_string/User.dart';
import 'package:gptbanqbusiness/cutom_weidget/cutom_progress_bar.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:page_transition/page_transition.dart';

import '../../widgets/buttons/custom_floating_action_button.dart';
import '../../widgets/input_fields/crypto_search_input_field.dart';
import '../../widgets/toast/custom_toast.dart';

class CryptoScreen extends StatefulWidget {
  const CryptoScreen({super.key, required this.isCryptoCall});

  final bool? isCryptoCall;

  @override
  State<CryptoScreen> createState() => _CryptoScreenState();
}

class _CryptoScreenState extends State<CryptoScreen> {
  final CryptoBloc _cryptoBloc = CryptoBloc();
  final TextEditingController _search = TextEditingController();
  bool cashPortfolio = true;
  CryptoPushNotificationSection? _cryptoPushNotificationSection;

  List<Coin>? Eurocoin = [
    Coin(image: '', currencyName: '', currencySymbol: '', fiatBalance: '')
  ];

  Future<void> _onRefresh() async {
    // Clear search and refetch coins
    _search.clear();
    FocusScope.of(context).unfocus();
    setState(() {}); // update visible text field
    _cryptoBloc.add(GetcoinsEvent());
  }

  @override
  void initState() {
    super.initState();

    User.Screen = 'Crypto';

    if (widget.isCryptoCall == true) {
      _cryptoBloc.add(SwiftTermsEvent(
          type: "crypto", deviceType: Platform.isAndroid ? "android" : "ios"));
    }

    _cryptoPushNotificationSection = CryptoPushNotificationSection(
      context: context,
      cryptoBloc: _cryptoBloc,
      isMounted: () => mounted,
    );
    _cryptoPushNotificationSection!.initialize();

    _cryptoBloc.add(GetcoinsEvent());
  }

  @override
  void dispose() {
    _cryptoPushNotificationSection?.dispose();
    _search.dispose();
    _cryptoBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      backgroundColor: CustomColor.notificationBgColor,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: BlocListener(
        bloc: _cryptoBloc,
        listener: (context, CryptoState state) async {
          if (state.coins?.status == 1) {
            // maintain Eurocoin
            Eurocoin = state.coins!.curruncylist!.where((element) {
              final title = element.currencyName!.toLowerCase();
              const searc = 'euro';
              return title.contains(searc);
            }).toList();

            // Reapply filter after data refresh based on current search text
            final q = _search.text.trim().toLowerCase();
            setState(() {
              if (q.isEmpty) {
                state.coins!.coin = state.coins!.curruncylist;
              } else {
                state.coins!.coin = state.coins!.curruncylist!.where((e) {
                  final title = e.currencyName?.toLowerCase() ?? '';
                  final symbol = e.currencySymbol?.toLowerCase() ?? '';
                  return title.contains(q) || symbol.contains(q);
                }).toList();
              }
            });
          }

          if (state.statusModel?.status == 0) {
            CustomToast.showError(
                context, "Sorry!", state.statusModel!.message!);
          }
        },
        child: BlocBuilder(
          bloc: _cryptoBloc,
          builder: (context, CryptoState state) {
            return SafeArea(
              child: ProgressHUD(
                inAsyncCall: state.isloading,
                child: RefreshIndicator(
                  onRefresh: _onRefresh,
                  child: Container(
                    margin: const EdgeInsets.only(top: 30, left: 16, right: 16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.only(bottom: 10),
                          alignment: Alignment.center,
                          child: Text(
                            'Currency',
                            style: GoogleFonts.inter(
                              color: CustomColor.black,
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),

                        Container(
                          margin: const EdgeInsets.only(top: 10, bottom: 10),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: CustomColor.whiteColor,
                            borderRadius: BorderRadius.circular(16.0),
                            boxShadow: [
                              BoxShadow(
                                color: CustomColor.black.withValues(alpha: 0.1),
                                offset: const Offset(0, 0.25),
                                blurRadius: 10,
                              ),
                              BoxShadow(
                                color: CustomColor.black.withValues(alpha: 0.2),
                                offset: const Offset(0, 0.25),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 5),
                                      child: Text(
                                        'YOUR PORTFOLIO CRYPTO',
                                        style: GoogleFonts.inter(
                                          color: CustomColor
                                              .inputFieldTitleTextColor,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                    RichText(
                                      text: TextSpan(
                                        children: [
                                          if (state.coins?.portfolio
                                                  ?.isNotEmpty ==
                                              true)
                                            TextSpan(
                                              text: state.coins!.portfolio!,
                                              style: GoogleFonts.inter(
                                                color: CustomColor.black,
                                                fontSize: 36,
                                                fontWeight: FontWeight.w500,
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
                                      cashPortfolio = true;
                                    });
                                  },
                                  child: Container(
                                    height: 41,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(24),
                                      color: cashPortfolio
                                          ? CustomColor.whiteColor
                                          : CustomColor
                                              .currencyCustomSelectorColor,
                                      boxShadow: cashPortfolio
                                          ? [
                                              const BoxShadow(
                                                color: Color(0x0D000000),
                                                offset: Offset(0, 2),
                                                blurRadius: 4,
                                              ),
                                            ]
                                          : [],
                                    ),
                                    child: Text(
                                      'Cash Portfolio',
                                      style: GoogleFonts.inter(
                                        color: cashPortfolio
                                            ? CustomColor.black
                                            : CustomColor.black
                                                .withValues(alpha: 0.6),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: InkWell(
                                  onTap: () {
                                    setState(() {
                                      cashPortfolio = false;
                                    });
                                  },
                                  child: Container(
                                    height: 41,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(24),
                                      color: cashPortfolio
                                          ? CustomColor
                                              .currencyCustomSelectorColor
                                          : CustomColor.whiteColor,
                                      boxShadow: cashPortfolio
                                          ? []
                                          : [
                                              const BoxShadow(
                                                color: Color(0x0D000000),
                                                offset: Offset(0, 2),
                                                blurRadius: 4,
                                              ),
                                            ],
                                    ),
                                    child: Text(
                                      'Crypto Portfolio',
                                      style: GoogleFonts.inter(
                                        color: cashPortfolio
                                            ? CustomColor.black
                                                .withValues(alpha: 0.6)
                                            : CustomColor.black,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // list section
                        cashPortfolio
                            ? _cashPortfolioWidget(context, state)
                            : Flexible(
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: CustomColor.whiteColor,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      width: 1,
                                      color: CustomColor.black
                                          .withValues(alpha: 0.1),
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 5),
                                        child: CryptoSearchInputWidget(
                                          controller: _search,
                                          onChanged: (String v) {
                                            if (v.isEmpty ||
                                                _search.text == '') {
                                              setState(() {
                                                state.coins!.coin =
                                                    state.coins!.curruncylist;
                                              });
                                            } else {
                                              final list2 = state
                                                  .coins!.curruncylist!
                                                  .where((element) {
                                                final title = element
                                                    .currencyName!
                                                    .toLowerCase();
                                                final symbol = element
                                                    .currencySymbol!
                                                    .toLowerCase();
                                                final searc = v.toLowerCase();
                                                return title.contains(searc) ||
                                                    symbol.contains(searc);
                                              }).toList();

                                              setState(() {
                                                state.coins!.coin = list2;
                                              });
                                            }
                                          },
                                        ),
                                      ),
                                      Expanded(
                                        child: CoinListView(
                                          coins: state.coins?.coin ?? const [],
                                        ),
                                      ),
                                    ],
                                  ),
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
      floatingActionButton:
          isKeyboardOpen ? null : CustomFloatingActionButton(),
    );
  }

  Container _cashPortfolioWidget(BuildContext context, CryptoState state) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CustomColor.whiteColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          width: 1,
          color: CustomColor.black.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: CryptoSearchInputWidget(
              controller: _search,
              onChanged: (String v) {
                if (v.isEmpty || _search.text == '') {
                  setState(() {
                    state.coins!.coin = state.coins!.curruncylist;
                  });
                } else {
                  final list2 = state.coins!.curruncylist!.where((element) {
                    final title = element.currencyName!.toLowerCase();
                    final symbol = element.currencySymbol!.toLowerCase();
                    final searc = v.toLowerCase();
                    return title.contains(searc) || symbol.contains(searc);
                  }).toList();

                  setState(() {
                    state.coins!.coin = list2;
                  });
                }
              },
            ),
          ),
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                PageTransition(
                  type: PageTransitionType.scale,
                  alignment: Alignment.center,
                  isIos: true,
                  duration: const Duration(microseconds: 500),
                  child: EuroScreen(symbol: Eurocoin![0].currencySymbol!),
                ),
              ).then((value) {
                _cryptoBloc.add(GetcoinsEvent());
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              margin: const EdgeInsets.only(top: 10),
              decoration: BoxDecoration(
                color: CustomColor.whiteColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: CustomColor.black.withValues(alpha: 0.1),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Eurocoin![0].image!.isEmpty
                          ? Container()
                          : Container(
                              width: 48,
                              height: 48,
                              margin: const EdgeInsets.only(right: 10),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                image: DecorationImage(
                                  image: NetworkImage(Eurocoin![0].image!),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            Eurocoin![0].currencyName!,
                            style: GoogleFonts.inter(
                              color: CustomColor.black,
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            Eurocoin![0].currencySymbol!.toUpperCase(),
                            style: GoogleFonts.inter(
                              color: CustomColor.black.withValues(alpha: 0.8),
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                            ),
                          )
                        ],
                      )
                    ],
                  ),
                  Text(
                    Eurocoin![0].fiatBalance!,
                    style: GoogleFonts.inter(
                      color: CustomColor.black,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

}

class CoinListView extends StatelessWidget {
  final List<Coin> coins;

  const CoinListView({super.key, required this.coins});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: coins.length,
      itemBuilder: (BuildContext context, int index) {
        if (coins[index].currencyName == 'EURO') {
          return Container(); // Skip EURO coins
        } else {
          return InkWell(
            onTap: () {
              Navigator.push(
                context,
                PageTransition(
                  type: PageTransitionType.scale,
                  alignment: Alignment.center,
                  isIos: true,
                  duration: const Duration(milliseconds: 500),
                  child: CoinDetails(
                    symbol: coins[index].currencySymbol!,
                    isMemoShow: coins[index].isMemo!,
                  ),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              margin: const EdgeInsets.only(top: 10),
              decoration: BoxDecoration(
                color: CustomColor.whiteColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: CustomColor.black.withValues(alpha: 0.1),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        coins[index].image!.isEmpty
                            ? Container()
                            : Container(
                                width: 48,
                                height: 48,
                                margin: const EdgeInsets.only(right: 10),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  image: DecorationImage(
                                    image: NetworkImage(coins[index].image!),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                coins[index].currencyName!,
                                style: GoogleFonts.inter(
                                  color: CustomColor.black,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                coins[index].currencySymbol!.toUpperCase(),
                                style: GoogleFonts.inter(
                                  color: CustomColor.black.withValues(alpha: 0.8),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        coins[index].cryptoBalance!,
                        style: GoogleFonts.inter(
                          color: CustomColor.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Text(
                        coins[index].fiatBalance!,
                        style: GoogleFonts.inter(
                          color: CustomColor.black,
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }
      },
    );
  }
}

