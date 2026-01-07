import 'package:gptbanqbusiness/Screens/transfer_screen/bloc/transfer_bloc.dart';
import 'package:gptbanqbusiness/keys/User.dart';
import 'package:gptbanqbusiness/widgets/custom_loading/cutom_progress_bar.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../l10n/app_localizations.dart';
import '../../translation/dyn_text.dart';
import '../../widgets/buttons/default_back_button_widget.dart';
import '../../widgets/main/transaction_card_widget.dart';
import '../../widgets/toast/custom_toast.dart';

class BeneficiaryUserDetailsScreen extends StatefulWidget {
  const BeneficiaryUserDetailsScreen({
    super.key,
    required this.userId,
  });

  final String userId;

  @override
  State<BeneficiaryUserDetailsScreen> createState() =>
      _BeneficiaryUserDetailsScreenState();
}

class _BeneficiaryUserDetailsScreenState
    extends State<BeneficiaryUserDetailsScreen>
    with SingleTickerProviderStateMixin {
  final TransferBloc _transferBloc = TransferBloc();
  bool details = true;

  @override
  void initState() {
    super.initState();
    User.Screen = 'Notification Screen';
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!; // <-- added

    return Scaffold(
      backgroundColor: CustomColor.notificationBgColor,
      body: BlocListener(
          bloc: _transferBloc,
          listener: (context, TransferState state) async {
            if (state.statusModel?.status == 0) {
              CustomToast.showError(context, t.commonSorryBang,
                  state.statusModel!.message!); // was "Sorry!"
            }
          },
          child: BlocBuilder(
              bloc: _transferBloc,
              builder: (context, TransferState state) {
                return SafeArea(
                  child: ProgressHUD(
                    inAsyncCall: state.isloading,
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 20),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Column(
                            children: [
                              appBarSection(context, state),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 5),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    // Replace placeholder name with a localized label next to dynamic value if/when you bind real data:
                                    DynText(t.beneficiaryDetailsNamePlaceholder,
                                        // was "Ranjit Sing"
                                        style: GoogleFonts.inter(
                                          color: CustomColor.black,
                                          fontWeight: FontWeight.w500,
                                          fontSize: 20,
                                        )),
                                    Container(
                                      width: 30,
                                      height: 30,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        image: DecorationImage(
                                          image: NetworkImage(
                                            "https://icons.veryicon.com/png/o/miscellaneous/icon-icon-of-ai-intelligent-dispensing/login-user-name-1.png",
                                          ),
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                              Container(
                                margin:
                                    const EdgeInsets.symmetric(vertical: 10),
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(24),
                                  color:
                                      CustomColor.currencyCustomSelectorColor,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: InkWell(
                                        onTap: () =>
                                            setState(() => details = true),
                                        child: Container(
                                          height: 41,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(24),
                                            color: details
                                                ? CustomColor.whiteColor
                                                : CustomColor
                                                    .currencyCustomSelectorColor,
                                            boxShadow: details
                                                ? const [
                                                    BoxShadow(
                                                      color: Color(0x0D000000),
                                                      offset: Offset(0, 2),
                                                      blurRadius: 4,
                                                      spreadRadius: 0,
                                                    ),
                                                  ]
                                                : [],
                                          ),
                                          child: DynText(
                                            t.tabDetails, // was 'Details'
                                            style: GoogleFonts.inter(
                                              color: details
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
                                        onTap: () =>
                                            setState(() => details = false),
                                        child: Container(
                                          height: 41,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(24),
                                            color: details
                                                ? CustomColor
                                                    .currencyCustomSelectorColor
                                                : CustomColor.whiteColor,
                                            boxShadow: details
                                                ? []
                                                : const [
                                                    BoxShadow(
                                                      color: Color(0x0D000000),
                                                      offset: Offset(0, 2),
                                                      blurRadius: 4,
                                                      spreadRadius: 0,
                                                    ),
                                                  ],
                                          ),
                                          child: DynText(
                                            t.tabTransactions,
                                            // was 'Transactions'
                                            style: GoogleFonts.inter(
                                              color: details
                                                  ? CustomColor.black
                                                      .withValues(alpha: 0.6)
                                                  : CustomColor.black,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                              details
                                  ? Column(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(16),
                                          margin: const EdgeInsets.symmetric(
                                              vertical: 10),
                                          decoration: BoxDecoration(
                                              color: CustomColor.whiteColor,
                                              borderRadius:
                                                  BorderRadius.circular(16)),
                                          child: Column(
                                            children: [
                                              BeneficiaryInfoWidget(
                                                label: t.totalSentLabel,
                                                // was "Total sent"
                                                title: "00",
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.all(16),
                                          decoration: BoxDecoration(
                                              color: CustomColor.whiteColor,
                                              borderRadius:
                                                  BorderRadius.circular(16)),
                                          child: Column(
                                            children: [
                                              BeneficiaryInfoWidget(
                                                label: t.ibanLabel, // "IBAN"
                                                title: "asdfaskjdfjhh",
                                              ),
                                              BeneficiaryInfoWidget(
                                                label: t
                                                    .bicSwiftLabel, // "BIC/Swift"
                                                title: "asdfaskjdfjhh",
                                              ),
                                              BeneficiaryInfoWidget(
                                                label: t.countryRegionLabel,
                                                // "Country/region"
                                                title: "asdfaskjdfjhh",
                                              ),
                                              BeneficiaryInfoWidget(
                                                label: t
                                                    .currencyLabel, // "Currency"
                                                title: "asdfaskjdfjhh",
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.all(16),
                                          margin: const EdgeInsets.symmetric(
                                              vertical: 10),
                                          width:
                                              MediaQuery.of(context).size.width,
                                          decoration: BoxDecoration(
                                              color: CustomColor.whiteColor,
                                              borderRadius:
                                                  BorderRadius.circular(16)),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              DynText(
                                                t.addressLabel, // "Address"
                                                style: GoogleFonts.inter(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 14,
                                                  color: CustomColor
                                                      .touchIdSubtitleTextColor,
                                                ),
                                              ),
                                              DynText(
                                                t.addressPlaceholderMultiline,
                                                // placeholder text block
                                                style: GoogleFonts.inter(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 15,
                                                  color: CustomColor
                                                      .transactionDetailsTextColor
                                                      .withValues(alpha: 0.7),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    )
                                  : Expanded(
                                      child: ListView.builder(
                                        itemCount: 10,
                                        shrinkWrap: true,
                                        physics:
                                            const AlwaysScrollableScrollPhysics(),
                                        itemBuilder:
                                            (BuildContext context, int index) {
                                          // Placeholder demo items
                                          return TransactionCardWidget(
                                            uniqueId: "user id",
                                            image: "laskdjfjl",
                                            beneficiaryName:
                                                t.sampleBeneficiaryName,
                                            reasonPayment:
                                                t.sampleReasonPayment,
                                            created: "20/12/2024",
                                            amount: "200",
                                            status: "sent",
                                            type: "Credit",
                                            onTap: () {},
                                          );
                                        },
                                      ),
                                    )
                            ],
                          ),
                          if (details == false)
                            Positioned(
                              bottom: 0,
                              child: InkWell(
                                onTap: () {
                                  Navigator.pushNamedAndRemoveUntil(context,
                                      'addBeneficiaryScreen', (route) => false);
                                },
                                child: Container(
                                  alignment: Alignment.center,
                                  width:
                                      MediaQuery.of(context).size.width * 0.85,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 16),
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 20),
                                  decoration: BoxDecoration(
                                    color: CustomColor.primaryColor,
                                    borderRadius: BorderRadius.circular(48),
                                  ),
                                  child: DynText(
                                    t.commonSend, // was "Send"
                                    style: GoogleFonts.inter(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 14,
                                      color: CustomColor.whiteColor,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              })),
    );
  }

  Container appBarSection(BuildContext context, state) {
    // Title is empty in your original; leaving it empty.
    return Container(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          DefaultBackButtonWidget(
            onTap: () => Navigator.pop(context),
          ),
          DynText(
            '',
            style: GoogleFonts.inter(
              color: CustomColor.black,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          Container(width: 20),
        ],
      ),
    );
  }
}

void copyToClipboard(BuildContext context, String textToCopy) {
  final t = AppLocalizations.of(context)!; // <-- added
  Clipboard.setData(ClipboardData(text: textToCopy)).then((_) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: DynText(t.copiedToClipboard), // was 'Copied to clipboard!'
        duration: const Duration(seconds: 2),
      ),
    );
  });
}

class BeneficiaryInfoWidget extends StatelessWidget {
  final String label;
  final String? title;

  const BeneficiaryInfoWidget({
    super.key,
    required this.label,
    this.title = "",
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          DynText(
            label,
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w500,
              fontSize: 14,
              color: CustomColor.touchIdSubtitleTextColor,
            ),
          ),
          DynText(
            title ?? "",
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w500,
              fontSize: 15,
              color: CustomColor.transactionDetailsTextColor
                  .withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}
