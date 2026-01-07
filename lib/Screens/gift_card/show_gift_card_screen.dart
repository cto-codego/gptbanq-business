import 'package:gptbanqbusiness/Screens/dashboard/bloc/dashboard_bloc.dart';
import 'package:gptbanqbusiness/keys/User.dart';
import 'package:gptbanqbusiness/utils/assets.dart';
import 'package:gptbanqbusiness/widgets/custom_image_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../translation/dyn_text.dart';
import '../../widgets/custom_loading/cutom_progress_bar.dart';
import '../../widgets/flip_card_widget.dart';
import '../../utils/input_fields/custom_color.dart';
import '../../widgets/buttons/default_back_button_widget.dart';
import '../../widgets/buttons/primary_button_widget.dart';
import '../../widgets/input_fields/defult_input_field_with_title_widget.dart';
import '../../widgets/toast/custom_dialog_widget.dart';
import '../../widgets/toast/custom_toast.dart';

// ⬇️ add localization
import '../../l10n/app_localizations.dart';

class ShowGiftCardScreen extends StatefulWidget {
  const ShowGiftCardScreen({super.key});

  @override
  State<ShowGiftCardScreen> createState() => _ShowGiftCardScreenState();
}

class _ShowGiftCardScreenState extends State<ShowGiftCardScreen> {
  late final List<CreditCardDetails> creditCards;

  final DashboardBloc _giftCardDetailsBloc = DashboardBloc();

  bool flap = false;
  bool showDetails = false;

  @override
  void initState() {
    User.Screen = 'show gift card';
    super.initState();
    _giftCardDetailsBloc.add(GiftCardGetDetailsEvent());
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      body: BlocListener(
        bloc: _giftCardDetailsBloc,
        listener: (context, DashboardState state) {
          if (state.giftCardShareModel?.status == 0) {
            CustomToast.showError(
              context,
              t.toastSorry,
              state.giftCardShareModel!.message!,
            );
          } else if (state.giftCardShareModel?.status == 1) {
            ScaffoldMessenger.of(context).removeCurrentSnackBar();
            CustomToast.showSuccess(
              context,
              t.toastHey,
              state.giftCardShareModel!.message!,
            );
          }
        },
        child: BlocBuilder(
          bloc: _giftCardDetailsBloc,
          builder: (context, DashboardState state) {
            return ProgressHUD(
              inAsyncCall: state.isloading,
              child: SafeArea(
                child: Container(
                  margin: const EdgeInsets.only(right: 16, left: 16, top: 20),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            DefaultBackButtonWidget(onTap: () {
                              Navigator.pushNamedAndRemoveUntil(
                                context,
                                'buyGiftCardScreen',
                                (route) => false,
                              );
                            }),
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
                      ),
                      Image.network(
                        state.giftCardDetailsModel!.image!.toString(),
                        height: 188,
                        width: MediaQuery.of(context).size.width,
                        loadingBuilder: (BuildContext context, Widget child,
                            ImageChunkEvent? loadingProgress) {
                          if (loadingProgress == null) {
                            return child;
                          } else {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                        },
                        errorBuilder: (BuildContext context, Object error,
                            StackTrace? stackTrace) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        },
                      ),
                      const SizedBox(height: 5),
                      Center(
                        child: Column(
                          children: [
                            DynText(
                              t.currentBalance,
                              style: GoogleFonts.inter(
                                color: CustomColor.black.withValues(alpha: 0.7),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            DynText(
                              "€${state.giftCardDetailsModel!.card!.balance!.toString()}",
                              style: GoogleFonts.inter(
                                color: Colors.black,
                                fontSize: 50,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _detailsWidget(
                        context,
                        state.giftCardDetailsModel!.card!.cardNumber.toString(),
                        state.giftCardDetailsModel!.card!.expiryDate.toString(),
                        state.giftCardDetailsModel!.card!.cvv.toString(),
                      ),
                      const SizedBox(height: 10),
                      _transactionTitleWidget(context),
                      Expanded(
                        flex: 1,
                        child: state.giftCardDetailsModel!.card!.trx!.isEmpty
                            ? Container(
                                alignment: Alignment.center,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 20),
                                child: Column(
                                  children: [
                                    CustomImageWidget(
                                      imagePath: StaticAssets.noTransaction,
                                      imageType: 'svg',
                                      height: 130,
                                    ),
                                    DynText(
                                      t.noTransactions,
                                      style: GoogleFonts.inter(
                                        color: CustomColor.black
                                            .withValues(alpha: 0.6),
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                itemCount: 5,
                                shrinkWrap: true,
                                physics: const ScrollPhysics(),
                                itemBuilder: (BuildContext context, int index) {
                                  if (index >=
                                      state.giftCardDetailsModel!.card!.trx!
                                          .length) {
                                    return Container();
                                  }
                                  return InkWell(
                                    onTap: () {
                                      showModalBottomSheet(
                                        useSafeArea: true,
                                        context: context,
                                        isScrollControlled: true,
                                        backgroundColor: CustomColor.whiteColor,
                                        barrierColor:
                                            Colors.black.withValues(alpha: 0.2),
                                        builder: (context) {
                                          return Container(
                                            height: MediaQuery.of(context)
                                                    .size
                                                    .height *
                                                0.8,
                                            padding: EdgeInsets.only(
                                              top: 20,
                                              right: 16,
                                              left: 16,
                                              bottom: MediaQuery.of(context)
                                                  .viewInsets
                                                  .bottom,
                                            ),
                                            child: Column(
                                              children: [
                                                Container(
                                                  alignment: Alignment.topLeft,
                                                  child: InkWell(
                                                    onTap: () {
                                                      Navigator.pop(context);
                                                    },
                                                    child: CustomImageWidget(
                                                      imagePath:
                                                          StaticAssets.xClose,
                                                      imageType: 'svg',
                                                      height: 24,
                                                    ),
                                                  ),
                                                ),
                                                Center(
                                                  child: DynText(
                                                    "€${state.giftCardDetailsModel!.card!.trx![index].amount.toString()}",
                                                    style: GoogleFonts.inter(
                                                      color: Colors.black,
                                                      fontSize: 50,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                                Container(
                                                  margin: const EdgeInsets
                                                      .symmetric(vertical: 10),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    children: [
                                                      DynText(
                                                        t.transactionTypeLabel,
                                                        style:
                                                            GoogleFonts.inter(
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: const Color(
                                                              0xff2C2C2C),
                                                        ),
                                                      ),
                                                      Expanded(
                                                        child: Container(
                                                          alignment: Alignment
                                                              .centerRight,
                                                          child: DynText(
                                                            state
                                                                .giftCardDetailsModel!
                                                                .card!
                                                                .trx![index]
                                                                .type
                                                                .toString(),
                                                            style: GoogleFonts
                                                                .inter(
                                                              fontSize: 12,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              color: state
                                                                          .giftCardDetailsModel!
                                                                          .card!
                                                                          .trx![
                                                                              index]
                                                                          .type
                                                                          .toString() ==
                                                                      "Debit"
                                                                  ? Colors.red
                                                                  : Colors
                                                                      .green,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                state.giftCardDetailsModel!
                                                        .card!.trx![index].trxid
                                                        .toString()
                                                        .isEmpty
                                                    ? Container()
                                                    : Container(
                                                        margin: const EdgeInsets
                                                            .symmetric(
                                                            vertical: 10),
                                                        child: Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .center,
                                                          children: [
                                                            DynText(
                                                              t.transactionIdLabel,
                                                              style: GoogleFonts
                                                                  .inter(
                                                                fontSize: 14,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                color: const Color(
                                                                    0xff2C2C2C),
                                                              ),
                                                            ),
                                                            Expanded(
                                                              child: Container(
                                                                alignment: Alignment
                                                                    .centerRight,
                                                                child: DynText(
                                                                  state
                                                                      .giftCardDetailsModel!
                                                                      .card!
                                                                      .trx![
                                                                          index]
                                                                      .trxid
                                                                      .toString(),
                                                                  maxLines: 2,
                                                                  textAlign:
                                                                      TextAlign
                                                                          .right,
                                                                  style:
                                                                      GoogleFonts
                                                                          .inter(
                                                                    fontSize:
                                                                        12,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                    color: const Color(
                                                                        0xffC4C4C4),
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                state
                                                        .giftCardDetailsModel!
                                                        .card!
                                                        .trx![index]
                                                        .transactionDate
                                                        .toString()
                                                        .isEmpty
                                                    ? Container()
                                                    : Container(
                                                        margin: const EdgeInsets
                                                            .symmetric(
                                                            vertical: 10),
                                                        child: Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .center,
                                                          children: [
                                                            DynText(
                                                              t.transactionDateLabel,
                                                              style: GoogleFonts
                                                                  .inter(
                                                                fontSize: 14,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                color: const Color(
                                                                    0xff2C2C2C),
                                                              ),
                                                            ),
                                                            Expanded(
                                                              child: Container(
                                                                alignment: Alignment
                                                                    .centerRight,
                                                                child: DynText(
                                                                  state
                                                                      .giftCardDetailsModel!
                                                                      .card!
                                                                      .trx![
                                                                          index]
                                                                      .transactionDate
                                                                      .toString(),
                                                                  maxLines: 2,
                                                                  textAlign:
                                                                      TextAlign
                                                                          .right,
                                                                  style:
                                                                      GoogleFonts
                                                                          .inter(
                                                                    fontSize:
                                                                        12,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                    color: const Color(
                                                                        0xffC4C4C4),
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                state
                                                        .giftCardDetailsModel!
                                                        .card!
                                                        .trx![index]
                                                        .merchant
                                                        .toString()
                                                        .isEmpty
                                                    ? Container()
                                                    : Container(
                                                        margin: const EdgeInsets
                                                            .symmetric(
                                                            vertical: 10),
                                                        child: Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .center,
                                                          children: [
                                                            Padding(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .only(
                                                                      right:
                                                                          30),
                                                              child: DynText(
                                                                t.merchantLabel,
                                                                style:
                                                                    GoogleFonts
                                                                        .inter(
                                                                  fontSize: 14,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                  color: const Color(
                                                                      0xff2C2C2C),
                                                                ),
                                                              ),
                                                            ),
                                                            Expanded(
                                                              child: Container(
                                                                alignment: Alignment
                                                                    .centerRight,
                                                                child: DynText(
                                                                  state
                                                                      .giftCardDetailsModel!
                                                                      .card!
                                                                      .trx![
                                                                          index]
                                                                      .merchant
                                                                      .toString(),
                                                                  maxLines: 2,
                                                                  textAlign:
                                                                      TextAlign
                                                                          .right,
                                                                  style:
                                                                      GoogleFonts
                                                                          .inter(
                                                                    fontSize:
                                                                        12,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                    color: const Color(
                                                                        0xffC4C4C4),
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                state
                                                        .giftCardDetailsModel!
                                                        .card!
                                                        .trx![index]
                                                        .merchantName
                                                        .toString()
                                                        .isEmpty
                                                    ? Container()
                                                    : Container(
                                                        margin: const EdgeInsets
                                                            .symmetric(
                                                            vertical: 10),
                                                        child: Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .center,
                                                          children: [
                                                            DynText(
                                                              t.merchantNameLabel,
                                                              style: GoogleFonts
                                                                  .inter(
                                                                fontSize: 14,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                color: const Color(
                                                                    0xff2C2C2C),
                                                              ),
                                                            ),
                                                            Expanded(
                                                              child: Container(
                                                                alignment: Alignment
                                                                    .centerRight,
                                                                child: DynText(
                                                                  state
                                                                      .giftCardDetailsModel!
                                                                      .card!
                                                                      .trx![
                                                                          index]
                                                                      .merchantName
                                                                      .toString(),
                                                                  maxLines: 2,
                                                                  textAlign:
                                                                      TextAlign
                                                                          .right,
                                                                  style:
                                                                      GoogleFonts
                                                                          .inter(
                                                                    fontSize:
                                                                        12,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                    color: const Color(
                                                                        0xffC4C4C4),
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                state
                                                        .giftCardDetailsModel!
                                                        .card!
                                                        .trx![index]
                                                        .merchantCity
                                                        .toString()
                                                        .isEmpty
                                                    ? Container()
                                                    : Container(
                                                        margin: const EdgeInsets
                                                            .symmetric(
                                                            vertical: 10),
                                                        child: Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .center,
                                                          children: [
                                                            DynText(
                                                              t.merchantCityLabel,
                                                              style: GoogleFonts
                                                                  .inter(
                                                                fontSize: 14,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                color: const Color(
                                                                    0xff2C2C2C),
                                                              ),
                                                            ),
                                                            Expanded(
                                                              child: Container(
                                                                alignment: Alignment
                                                                    .centerRight,
                                                                child: DynText(
                                                                  state
                                                                      .giftCardDetailsModel!
                                                                      .card!
                                                                      .trx![
                                                                          index]
                                                                      .merchantCity
                                                                      .toString(),
                                                                  maxLines: 2,
                                                                  textAlign:
                                                                      TextAlign
                                                                          .right,
                                                                  style:
                                                                      GoogleFonts
                                                                          .inter(
                                                                    fontSize:
                                                                        12,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                    color: const Color(
                                                                        0xffC4C4C4),
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                state
                                                        .giftCardDetailsModel!
                                                        .card!
                                                        .trx![index]
                                                        .merchantCountry
                                                        .toString()
                                                        .isEmpty
                                                    ? Container()
                                                    : Container(
                                                        margin: const EdgeInsets
                                                            .symmetric(
                                                            vertical: 10),
                                                        child: Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .center,
                                                          children: [
                                                            DynText(
                                                              t.merchantCountryLabel,
                                                              style: GoogleFonts
                                                                  .inter(
                                                                fontSize: 14,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                color: const Color(
                                                                    0xff2C2C2C),
                                                              ),
                                                            ),
                                                            Expanded(
                                                              child: Container(
                                                                alignment: Alignment
                                                                    .centerRight,
                                                                child: DynText(
                                                                  state
                                                                      .giftCardDetailsModel!
                                                                      .card!
                                                                      .trx![
                                                                          index]
                                                                      .merchantCountry
                                                                      .toString(),
                                                                  maxLines: 2,
                                                                  textAlign:
                                                                      TextAlign
                                                                          .right,
                                                                  style:
                                                                      GoogleFonts
                                                                          .inter(
                                                                    fontSize:
                                                                        12,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                    color: const Color(
                                                                        0xffC4C4C4),
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                state
                                                        .giftCardDetailsModel!
                                                        .card!
                                                        .trx![index]
                                                        .description
                                                        .toString()
                                                        .isEmpty
                                                    ? Container()
                                                    : Container(
                                                        margin: const EdgeInsets
                                                            .symmetric(
                                                            vertical: 10),
                                                        child: Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .center,
                                                          children: [
                                                            Padding(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .only(
                                                                      right:
                                                                          40),
                                                              child: DynText(
                                                                t.descriptionLabel,
                                                                style:
                                                                    GoogleFonts
                                                                        .inter(
                                                                  fontSize: 14,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                  color: const Color(
                                                                      0xff2C2C2C),
                                                                ),
                                                              ),
                                                            ),
                                                            Expanded(
                                                              child: Container(
                                                                alignment: Alignment
                                                                    .centerRight,
                                                                child: DynText(
                                                                  state
                                                                      .giftCardDetailsModel!
                                                                      .card!
                                                                      .trx![
                                                                          index]
                                                                      .description
                                                                      .toString(),
                                                                  maxLines: 4,
                                                                  overflow:
                                                                      TextOverflow
                                                                          .ellipsis,
                                                                  textAlign:
                                                                      TextAlign
                                                                          .right,
                                                                  style:
                                                                      GoogleFonts
                                                                          .inter(
                                                                    fontSize:
                                                                        12,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                    color: const Color(
                                                                        0xffC4C4C4),
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                const SizedBox(height: 15),
                                              ],
                                            ),
                                          );
                                        },
                                      );
                                    },
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 6),
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: CustomColor
                                            .cryptoListContainerColor,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Expanded(
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                Container(
                                                  height: 55,
                                                  width: 55,
                                                  alignment: Alignment.center,
                                                  decoration:
                                                      const BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color:
                                                        CustomColor.whiteColor,
                                                  ),
                                                  child: Image.network(
                                                    state.giftCardDetailsModel!
                                                        .card!.trx![index].image
                                                        .toString(),
                                                    height: 30,
                                                    width: 30,
                                                    loadingBuilder: (context,
                                                        child, progress) {
                                                      if (progress == null) {
                                                        return child;
                                                      }
                                                      return Image.asset(
                                                        'images/master_card_logo.png',
                                                        height: 30,
                                                        width: 30,
                                                      );
                                                    },
                                                    errorBuilder: (context,
                                                        error, stack) {
                                                      return Image.asset(
                                                        'images/master_card_logo.png',
                                                        height: 30,
                                                        width: 30,
                                                      );
                                                    },
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      DynText(
                                                        state
                                                            .giftCardDetailsModel!
                                                            .card!
                                                            .trx![index]
                                                            .merchantName
                                                            .toString(),
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style:
                                                            GoogleFonts.inter(
                                                          fontSize: 13,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          color: Colors.black,
                                                        ),
                                                      ),
                                                      DynText(
                                                        "${t.dateLabel}: ${state.giftCardDetailsModel!.card!.trx![index].transactionDate.toString()}",
                                                        style:
                                                            GoogleFonts.inter(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          color: const Color(
                                                              0xffC4C4C4),
                                                        ),
                                                      ),
                                                      Row(
                                                        children: [
                                                          DynText(
                                                            "${t.statusLabel}: ",
                                                            style: GoogleFonts
                                                                .inter(
                                                              fontSize: 12,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                              color: const Color(
                                                                  0xffC4C4C4),
                                                            ),
                                                          ),
                                                          DynText(
                                                            state
                                                                .giftCardDetailsModel!
                                                                .card!
                                                                .trx![index]
                                                                .status
                                                                .toString(),
                                                            style: GoogleFonts
                                                                .inter(
                                                              fontSize: 12,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                              color: state
                                                                          .giftCardDetailsModel!
                                                                          .card!
                                                                          .trx![
                                                                              index]
                                                                          .status
                                                                          .toString() ==
                                                                      "declined"
                                                                  ? Colors.red
                                                                  : Colors
                                                                      .green,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              DynText(
                                                "${state.giftCardDetailsModel!.card!.trx![index].symbol.toString()}${state.giftCardDetailsModel!.card!.trx![index].amount.toString()}",
                                                style: GoogleFonts.inter(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w500,
                                                  color: state
                                                              .giftCardDetailsModel!
                                                              .card!
                                                              .trx![index]
                                                              .type
                                                              .toString() ==
                                                          "Debit"
                                                      ? Colors.red
                                                      : Colors.green,
                                                ),
                                              ),
                                              DynText(
                                                state.giftCardDetailsModel!
                                                    .card!.trx![index].type
                                                    .toString(),
                                                style: GoogleFonts.inter(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w500,
                                                  color: state
                                                              .giftCardDetailsModel!
                                                              .card!
                                                              .trx![index]
                                                              .type
                                                              .toString() ==
                                                          "Debit"
                                                      ? Colors.red
                                                      : Colors.green,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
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
    );
  }

  Padding _detailsWidget(
    BuildContext context,
    String cardNumber,
    String expiryDate,
    String cvv,
  ) {
    final t = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Show Details
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: IconButton(
              icon: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CustomImageWidget(
                    imagePath: StaticAssets.showDetails,
                    imageType: 'svg',
                    height: 24,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: DynText(
                      t.detailsShow,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        color: const Color.fromRGBO(51, 51, 51, 1),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        height: 1,
                      ),
                    ),
                  ),
                ],
              ),
              onPressed: () {
                showModalBottomSheet(
                  useSafeArea: true,
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: CustomColor.whiteColor,
                  barrierColor: Colors.black.withValues(alpha: 0.2),
                  builder: (context) {
                    return Container(
                      height: MediaQuery.of(context).size.height * 0.5,
                      padding: EdgeInsets.only(
                        top: 20,
                        right: 16,
                        left: 16,
                        bottom: MediaQuery.of(context).viewInsets.bottom,
                      ),
                      child: Column(
                        children: [
                          Container(
                            alignment: Alignment.topLeft,
                            margin: const EdgeInsets.symmetric(vertical: 10),
                            child: InkWell(
                              onTap: () {
                                Navigator.pop(context);
                              },
                              child: CustomImageWidget(
                                imagePath: StaticAssets.xClose,
                                imageType: 'svg',
                                height: 24,
                              ),
                            ),
                          ),
                          _detailsRow(t.cardNumberLabel, cardNumber),
                          _detailsRow(t.expiryDateLabel, expiryDate),
                          _detailsRow(t.cvvLabel, cvv),
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: PrimaryButtonWidget(
                              onPressed: () {
                                Clipboard.setData(
                                  ClipboardData(
                                    text: "$cardNumber\n$expiryDate\n$cvv",
                                  ),
                                ).then((value) {
                                  CustomToast.showSuccess(
                                    context,
                                    t.toastHey,
                                    t.copiedToClipboard,
                                  );
                                });
                              },
                              buttonText: t.copy,
                            ),
                          ),
                          const SizedBox(height: 15),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
          // Share
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: IconButton(
              icon: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CustomImageWidget(
                    imagePath: StaticAssets.share,
                    imageType: 'svg',
                    height: 24,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: DynText(
                      t.share,
                      style: GoogleFonts.inter(
                        color: const Color.fromRGBO(51, 51, 51, 1),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        height: 1,
                      ),
                    ),
                  ),
                ],
              ),
              onPressed: () {
                final GlobalKey<FormState> formKey = GlobalKey<FormState>();
                final TextEditingController emailController =
                    TextEditingController();
                final TextEditingController nameController =
                    TextEditingController();

                showModalBottomSheet(
                  useSafeArea: true,
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: CustomColor.whiteColor,
                  barrierColor: Colors.black.withValues(alpha: 0.2),
                  builder: (context) {
                    return Container(
                      height: MediaQuery.of(context).size.height * 0.8,
                      padding: EdgeInsets.only(
                        top: 20,
                        right: 16,
                        left: 16,
                        bottom: MediaQuery.of(context).viewInsets.bottom,
                      ),
                      child: ListView(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                alignment: Alignment.topLeft,
                                margin:
                                    const EdgeInsets.symmetric(vertical: 10),
                                child: InkWell(
                                  onTap: () {
                                    Navigator.pop(context);
                                  },
                                  child: CustomImageWidget(
                                    imagePath: StaticAssets.xClose,
                                    imageType: 'svg',
                                    height: 24,
                                  ),
                                ),
                              ),
                              DynText(
                                t.shareYourGiftCardTitle,
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: CustomColor.black,
                                ),
                              ),
                              const SizedBox(width: 20),
                            ],
                          ),
                          DefaultInputFieldWithTitleWidget(
                            controller: nameController,
                            title: t.nameLabel,
                            hint: t.enterNameHint,
                            isEmail: false,
                            keyboardType: TextInputType.name,
                            autofocus: true,
                            isPassword: false,
                          ),
                          DefaultInputFieldWithTitleWidget(
                            controller: emailController,
                            title: t.emailLabel,
                            hint: t.enterEmailHint,
                            isEmail: true,
                            keyboardType: TextInputType.name,
                            autofocus: true,
                            isPassword: false,
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: PrimaryButtonWidget(
                              onPressed: () {
                                if (formKey.currentState?.validate() ?? false) {
                                  _giftCardDetailsBloc
                                      .add(GiftCardShareEvent());
                                } else {
                                  debugPrint('cant do');
                                }
                              },
                              buttonText: t.share,
                            ),
                          ),
                          const SizedBox(height: 15),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
          // Delete
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: IconButton(
              icon: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CustomImageWidget(
                    imagePath: StaticAssets.delete,
                    imageType: 'svg',
                    height: 24,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: DynText(
                      t.delete,
                      style: GoogleFonts.inter(
                        color: CustomColor.errorColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              onPressed: () {
                final t = AppLocalizations.of(context)!;

                CustomDialogWidget.showWarningDialog(
                  context: context,
                  title: t.giftCardTitle,
                  subTitle: t.areYouSure,
                  dismissOnTouchOutside: false,
                  btnCancelText: t.cancel,
                  btnOkText: t.delete,
                  btnCancelOnPress: () {},
                  btnOkOnPress: () {
                    _giftCardDetailsBloc.add(GiftCardDeleteEvent());
                    Navigator.pushNamed(context, 'buyGiftCardScreen');
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailsRow(String label, String value) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          DynText(
            label,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: const Color(0xff2C2C2C),
            ),
          ),
          Expanded(
            child: Container(
              alignment: Alignment.centerRight,
              child: DynText(
                value,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xffC4C4C4),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Container _transactionTitleWidget(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Container(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      margin: const EdgeInsets.only(top: 10, bottom: 5),
      child: DynText(
        t.transactionLogsTitle,
        style: GoogleFonts.inter(
          color: CustomColor.black,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
