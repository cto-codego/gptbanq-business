import 'dart:ui';

import 'package:gptbanqbusiness/utils/assets.dart';
import 'package:gptbanqbusiness/utils/user_data_manager.dart';
import 'package:gptbanqbusiness/widgets/custom_image_widget.dart';
import 'package:dropdown_textfield/dropdown_textfield.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Models/card/card_iban_get_custom_account_model.dart';
import '../../keys/User.dart';
import '../../l10n/app_localizations.dart';
import '../../translation/dyn_text.dart';
import '../../utils/custom_scroll_behavior.dart';
import '../../utils/input_fields/custom_color.dart';
import '../../widgets/buttons/custom_floating_action_button.dart';
import '../../widgets/buttons/primary_button_widget.dart';
import '../../widgets/card_country_widget.dart';
import '../../widgets/custom_loading/cutom_progress_bar.dart';
import '../../widgets/input_fields/input_textform.dart';
import '../../widgets/main/default_dropdown_field_with_title_widget.dart';
import '../../widgets/main_logo_widget.dart';
import '../../widgets/toast/custom_toast.dart';
import '../dashboard/bloc/dashboard_bloc.dart';

class CardScreen extends StatefulWidget {
  const CardScreen({super.key});

  @override
  State<CardScreen> createState() => _CardScreenState();
}

class _CardScreenState extends State<CardScreen> {
  bool active = false;
  bool isInstant = false;
  int iframe = 0;
  String iframeUrl = "";

  bool shownotification = true;
  final DashboardBloc _cardListBloc = DashboardBloc();

  Future<void> _onRefresh() async {
    debugPrint('_onRefresh');
    _cardListBloc.add(CardListEvent());
    _cardListBloc.add(DashboarddataEvent());
  }

  @override
  void initState() {
    super.initState();
    User.Screen = 'card screen';

    _cardListBloc.add(CardListEvent());
    _cardListBloc.add(DashboarddataEvent());
  }

  @override
  void dispose() {
    _cardListBloc.close();
    super.dispose();
  }

  Color _parseColor(String? hexColor, {Color fallback = Colors.white}) {
    if (hexColor == null || hexColor.isEmpty) return fallback;

    try {
      return Color(
        int.parse(hexColor.startsWith('0xff') ? hexColor : '0xff$hexColor'),
      );
    } catch (e) {
      return fallback;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!; // ✅ add this

    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: Stack(
        children: [
          BlocListener(
            bloc: _cardListBloc,
            listener: (context, DashboardState state) {
              if (state.statusModel?.status == 0) {
                CustomToast.showError(
                  context,
                  t.sorryTitle, // ✅ localized
                  state.statusModel!.message!,
                );
              }

              if (state.userCardDetailsModel?.status == 1) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  'debitCardScreen',
                      (route) => false,
                );
              }
            },
            child: BlocBuilder(
              bloc: _cardListBloc,
              builder: (context, DashboardState state) {
                final cards = state.cardListModel?.card ?? [];

                return SafeArea(
                  child: ProgressHUD(
                    inAsyncCall: state.isloading,
                    child: RefreshIndicator(
                      onRefresh: _onRefresh,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            appBarSection(context, state),
                            Expanded(
                              child: GridView.builder(
                                shrinkWrap: true,
                                physics: const ScrollPhysics(),
                                gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 8.0,
                                  mainAxisSpacing: 8.0,
                                  childAspectRatio: 1.5,
                                ),
                                itemCount: cards.length + 1,
                                itemBuilder: (context, index) {
                                  // ✅ card item
                                  if (index < cards.length) {
                                    final card = cards[index];

                                    return GestureDetector(
                                      onTap: () {
                                        UserDataManager().cardIdSave(
                                          card.cid.toString(),
                                        );

                                        if (["0", "1"].contains(card.status)) {
                                          // ✅ localized
                                          CustomToast.showError(
                                            context,
                                            t.sorryTitle,
                                            t.cardRequestedStatusMessage,
                                          );
                                          return;
                                        }

                                        _cardListBloc.add(CardDetailsEvent());
                                      },
                                      child: Container(
                                        alignment: Alignment.bottomLeft,
                                        decoration: BoxDecoration(
                                          color: Colors.transparent,
                                          borderRadius: BorderRadius.circular(10),
                                          image: DecorationImage(
                                            image: NetworkImage(
                                              card.cardImage.toString(),
                                            ),
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 15,
                                            vertical: 12,
                                          ),
                                          child: Column(
                                            mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                MainAxisAlignment.start,
                                                children: [
                                                  DynText(
                                                    card.balance.toString(),
                                                    style: GoogleFonts.inter(
                                                      fontSize: 16.0,
                                                      color: _parseColor(
                                                        card.textcolor,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Row(
                                                mainAxisAlignment:
                                                MainAxisAlignment.start,
                                                children: [
                                                  Padding(
                                                    padding: const EdgeInsets.only(
                                                      right: 5,
                                                    ),
                                                    child: DynText(
                                                      card.pan.toString(),
                                                      style: GoogleFonts.inter(
                                                        fontSize: 12.0,
                                                        color: _parseColor(
                                                          card.textcolor,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  // Virtual card label
                                                  (card.cardType.toString() ==
                                                      "virtual card")
                                                      ? DynText(
                                                    t.virtualCardLabel, // ✅ localized
                                                    style: GoogleFonts.inter(
                                                      fontSize: 12.0,
                                                      color: Colors.white,
                                                    ),
                                                  )
                                                      : const SizedBox.shrink(),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  }

                                  // ✅ add new card tile
                                  return GestureDetector(
                                    onTap: () {
                                      showModalBottomSheet(
                                        useSafeArea: true,
                                        context: context,
                                        elevation: 5,
                                        builder: (context) {
                                          return const BottomSheetContent();
                                        },
                                      );
                                    },
                                    child: Container(
                                      alignment: Alignment.center,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                        vertical: 8,
                                      ),
                                      child: CustomPaint(
                                        painter: DottedBorderPainter(),
                                        child: Container(
                                          alignment: Alignment.center,
                                          padding: const EdgeInsets.all(10),
                                          child: CustomImageWidget(
                                            imagePath: StaticAssets.cardAdd,
                                            imageType: 'svg',
                                            height: 20,
                                          ),
                                        ),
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
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: CustomFloatingActionButton(),
    );
  }

  Container appBarSection(BuildContext context, state) {
    final t = AppLocalizations.of(context)!; // ✅ add this

    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.only(bottom: 30, top: 10),
      child: DynText(
        t.cardDashboardTitle, // ✅ localized
        textAlign: TextAlign.center,
        style: GoogleFonts.inter(
          color: CustomColor.black,
          fontSize: 18,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  GridView cardSection(BuildContext context, DashboardState state) {
    final t = AppLocalizations.of(context)!; // ✅ add this

    final cards = state.cardListModel?.card ?? [];

    return GridView.builder(
      shrinkWrap: true,
      physics: const ScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8.0,
        mainAxisSpacing: 8.0,
        childAspectRatio: 1.5,
      ),
      itemCount: cards.length + 1,
      itemBuilder: (context, index) {
        if (index < cards.length) {
          final card = cards[index];

          return GestureDetector(
            onTap: () {
              if (["0", "1"].contains(card.status)) {
                CustomToast.showError(
                  context,
                  t.sorryTitle, // ✅ localized
                  t.cardRequestedStatusMessage, // ✅ localized
                );
              } else {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  'debitCardScreen',
                      (route) => false,
                );
              }
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                image: DecorationImage(
                  image: NetworkImage(card.cardImage.toString()),
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const SizedBox.shrink(),
                        DynText(
                          card.balance.toString(),
                          style: GoogleFonts.inter(
                            fontSize: 12.0,
                            color: _parseColor(card.textcolor),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        DynText(
                          card.pan.toString(),
                          style: GoogleFonts.inter(
                            fontSize: 12.0,
                            color: _parseColor(card.textcolor),
                          ),
                        ),
                        DynText(
                          t.virtualCardLabel, // ✅ localized (if you want always)
                          style: GoogleFonts.inter(
                            fontSize: 12.0,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return GestureDetector(
          onTap: () => _cardListBloc.add(CardOrderTypeEvent()),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE3E3E3)),
              image: const DecorationImage(
                image: AssetImage("images/add-square.png"),
                scale: 1,
              ),
            ),
          ),
        );
      },
    );
  }
}

class DottedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = CustomColor.primaryInputHintBorderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Dotted border pattern
    const double dashWidth = 7;
    const double dashSpace = 7;

    final Path path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          const Radius.circular(8),
        ),
      );

    PathMetrics pathMetrics = path.computeMetrics();
    for (PathMetric pathMetric in pathMetrics) {
      double distance = 0.0;
      while (distance < pathMetric.length) {
        Path dashPath = pathMetric.extractPath(
          distance,
          distance + dashWidth,
        );
        canvas.drawPath(dashPath, paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class BottomSheetContent extends StatefulWidget {
  const BottomSheetContent({super.key});

  @override
  _BottomSheetContentState createState() => _BottomSheetContentState();
}

class _BottomSheetContentState extends State<BottomSheetContent> {
  bool isInstant = false;

  bool? isPhysicalAvailable;
  bool? isVirtualAvailable;

  final DashboardBloc _cardOrderTypeBloc = DashboardBloc();

  @override
  void initState() {
    super.initState();
    _cardOrderTypeBloc.add(CardOrderTypeEvent());
    UserDataManager().cardTypeSave("virtual");
  }

  @override
  void dispose() {
    _cardOrderTypeBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!; // ✅ add this

    return BlocListener(
      bloc: _cardOrderTypeBloc,
      listener: (context, DashboardState state) {
        if (state.statusModel?.status == 0) {
          CustomToast.showError(context, t.sorryTitle, state.statusModel!.message!);
        }

        if (state.cardOrderTypeModel?.status == 1) {
          final cardTypeModel = state.cardOrderTypeModel?.cardtype;
          isPhysicalAvailable = cardTypeModel?.isPhysical == 1;
          isVirtualAvailable = cardTypeModel?.isVirtual == 1;
        }
      },
      child: BlocBuilder(
        bloc: _cardOrderTypeBloc,
        builder: (context, DashboardState state) {
          // ✅ safer references (avoid crash when null)
          final orderModel = state.cardOrderTypeModel;
          final debit = orderModel?.debit;
          final prepaid = orderModel?.prepaid;

          return Material(
            color: CustomColor.whiteColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Container(
              height: MediaQuery.of(context).size.height * 0.5,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              width: MediaQuery.of(context).size.width,
              child: ProgressHUD(
                inAsyncCall: state.isloading,
                child: ListView(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: CustomImageWidget(
                            imagePath: StaticAssets.closeBlack,
                            imageType: 'svg',
                            height: 20,
                          ),
                        ),
                        DynText(
                          t.chooseCardTitle, // ✅ localized
                          style: GoogleFonts.inter(
                            color: CustomColor.black,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 20),
                      ],
                    ),

                    Container(
                      height: 50,
                      margin: const EdgeInsets.only(top: 20),
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: CustomColor.selectContainerColor,
                      ),
                      child: Row(
                        children: [
                          if (isPhysicalAvailable == true)
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    isInstant = true;
                                    UserDataManager().cardTypeSave("plastic");
                                  });
                                },
                                child: Container(
                                  height: 42,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    color: isInstant
                                        ? CustomColor.whiteColor
                                        : CustomColor.selectContainerColor,
                                  ),
                                  child: DynText(
                                    t.physicalTab, // ✅ localized
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.inter(
                                      color: isInstant
                                          ? CustomColor.black
                                          : CustomColor.black.withValues(alpha:0.4),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          if (isVirtualAvailable == true)
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    isInstant = false;
                                    UserDataManager().cardTypeSave("virtual");
                                  });
                                },
                                child: Container(
                                  height: 42,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    color: isInstant
                                        ? CustomColor.selectContainerColor
                                        : CustomColor.whiteColor,
                                  ),
                                  child: DynText(
                                    t.virtualTab, // ✅ localized
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.inter(
                                      color: isInstant
                                          ? CustomColor.black.withValues(alpha:0.4)
                                          : CustomColor.black,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    // ✅ Debit card
                    (debit?.isDebitcard?.toString() == "0")
                        ? const SizedBox.shrink()
                        : GestureDetector(
                      onTap: () async {
                        UserDataManager().cardSave("debit");
                        UserDataManager().cardholderSave("0");
                        UserDataManager().userAddressSave("");
                        UserDataManager().userCitySave("");
                        UserDataManager().userPostalCodeSave("");
                        UserDataManager().userCountySave("");

                        final isVirtualCard = await UserDataManager().getCardType();

                        showModalBottomSheet(
                          useSafeArea: true,
                          context: context,
                          elevation: 5,
                          builder: (context) {
                            if (isVirtualCard == "virtual") {
                              return const BottomSheetContentStep4();
                            }
                            return const BottomSheetContentStep2();
                          },
                        );
                      },
                      child: Container(
                        height: 96,
                        margin: const EdgeInsets.only(top: 30),
                        decoration: BoxDecoration(
                          color: CustomColor.whiteColor,
                          borderRadius: BorderRadius.circular(9),
                          boxShadow: [
                            BoxShadow(
                              color: CustomColor.black.withValues(alpha:0.4),
                              offset: const Offset(0, 2),
                              blurRadius: 4,
                              spreadRadius: -2,
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Image.network(
                                debit?.image?.toString() ?? "",
                                loadingBuilder: (context, child, progress) {
                                  if (progress == null) return child;
                                  return const Center(
                                    child: MainLogoWidget(width: 40),
                                  );
                                },
                                errorBuilder: (context, error, stackTrace) {
                                  debugPrint('Error loading image: $error');
                                  return const Center(
                                    child: MainLogoWidget(width: 40),
                                  );
                                },
                                height: 40,
                                width: 64,
                              ),
                            ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                DynText(
                                  t.debitCardTitle, // ✅ localized
                                  style: GoogleFonts.inter(
                                    color: CustomColor.black,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                SizedBox(
                                  width: 230,
                                  child: DynText(
                                    orderModel?.tagLineForDebit ?? " ",
                                    textAlign: TextAlign.left,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 3,
                                    style: GoogleFonts.inter(
                                      color: CustomColor.black,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // ✅ Prepaid card
                    (prepaid?.isPrepaid?.toString() == "0")
                        ? const SizedBox.shrink()
                        : GestureDetector(
                      onTap: () async {
                        UserDataManager().cardSave("prepaid");
                        UserDataManager().cardholderSave("0");
                        UserDataManager().userAddressSave("");
                        UserDataManager().userCitySave("");
                        UserDataManager().userPostalCodeSave("");
                        UserDataManager().userCountySave("");

                        final isVirtualCard = await UserDataManager().getCardType();

                        showModalBottomSheet(
                          useSafeArea: true,
                          context: context,
                          elevation: 5,
                          builder: (context) {
                            if (isVirtualCard == "virtual") {
                              return const BottomSheetContentStep4();
                            }
                            return const BottomSheetContentStep2();
                          },
                        );
                      },
                      child: Container(
                        height: 96,
                        margin: const EdgeInsets.only(top: 10),
                        decoration: BoxDecoration(
                          color: CustomColor.whiteColor,
                          borderRadius: BorderRadius.circular(9),
                          boxShadow: [
                            BoxShadow(
                              color: CustomColor.black.withValues(alpha:0.4),
                              offset: const Offset(0, 2),
                              blurRadius: 4,
                              spreadRadius: -2,
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Image.network(
                                prepaid?.image?.toString() ?? "",
                                loadingBuilder: (context, child, progress) {
                                  if (progress == null) return child;
                                  return const Center(
                                    child: MainLogoWidget(width: 40),
                                  );
                                },
                                errorBuilder: (context, error, stackTrace) {
                                  debugPrint('Error loading image: $error');
                                  return const Center(
                                    child: MainLogoWidget(width: 40),
                                  );
                                },
                                height: 40,
                                width: 64,
                              ),
                            ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                DynText(
                                  t.prepaidCardTitle, // ✅ localized
                                  style: GoogleFonts.inter(
                                    color: CustomColor.black,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                SizedBox(
                                  width: 220,
                                  child: DynText(
                                    orderModel?.tagLineForPrepaid ?? " ",
                                    textAlign: TextAlign.left,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 3,
                                    style: GoogleFonts.inter(
                                      color: CustomColor.black,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/*----------------step 2----------------*/

class BottomSheetContentStep2 extends StatefulWidget {
  const BottomSheetContentStep2({super.key});

  @override
  State<BottomSheetContentStep2> createState() =>
      _BottomSheetContentStep2State();
}

class _BottomSheetContentStep2State extends State<BottomSheetContentStep2> {
  final DashboardBloc _cardOrderTypeBloc = DashboardBloc();

  @override
  void initState() {
    super.initState();
    _cardOrderTypeBloc.add(CardTypeEvent());
  }

  @override
  void dispose() {
    _cardOrderTypeBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!; // ✅ add this

    return BlocListener(
      bloc: _cardOrderTypeBloc,
      listener: (context, DashboardState state) {
        if (state.statusModel?.status == 0) {
          CustomToast.showError(context, t.sorryTitle, state.statusModel!.message!);
        }
      },
      child: BlocBuilder(
        bloc: _cardOrderTypeBloc,
        builder: (context, DashboardState state) {
          // ✅ safer (avoid crash while loading)
          final cardTypeModel = state.cardTypeModel;

          return Material(
            color: CustomColor.whiteColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Container(
              height: MediaQuery.of(context).size.height * 0.48,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              width: MediaQuery.of(context).size.width,
              child: ProgressHUD(
                inAsyncCall: state.isloading,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: CustomImageWidget(
                            imagePath: StaticAssets.closeBlack,
                            imageType: 'svg',
                            height: 20,
                          ),
                        ),
                        DynText(
                          t.cardDetailsTitle, // ✅ localized
                          style: GoogleFonts.inter(
                            color: CustomColor.black,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 20),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // ✅ Without card holder
                    if ((cardTypeModel?.cardWithoutCardHolder?.toString() ?? "") ==
                        "2")
                      GestureDetector(
                        onTap: () {
                          UserDataManager().cardholderSave("0");
                          showModalBottomSheet(
                            useSafeArea: true,
                            context: context,
                            elevation: 5,
                            isScrollControlled: true,
                            builder: (context) => const BottomSheetContentStep3(),
                          );
                        },
                        child: Container(
                          height: 96,
                          margin: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: CustomColor.whiteColor,
                            borderRadius: BorderRadius.circular(9),
                            boxShadow: [
                              BoxShadow(
                                color: CustomColor.black.withValues(alpha:0.4),
                                offset: const Offset(0, 2),
                                blurRadius: 4,
                                spreadRadius: -2,
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Image.network(
                                  cardTypeModel?.cardImage?.toString() ?? "",
                                  loadingBuilder: (context, child, progress) {
                                    if (progress == null) return child;
                                    return Center(
                                      child: Image.asset('images/card/card_demo.png'),
                                    );
                                  },
                                  errorBuilder: (context, error, stackTrace) {
                                    debugPrint('Error loading image: $error');
                                    return Image.asset('images/card/card_demo.png');
                                  },
                                  height: 40,
                                  width: 64,
                                ),
                              ),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  DynText(
                                    t.withoutCardHolderPrintedTitle, // ✅ localized
                                    textAlign: TextAlign.left,
                                    style: GoogleFonts.inter(
                                      color: CustomColor.black,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  SizedBox(
                                    width: 220,
                                    child: DynText(
                                      t.withoutCardHolderPrintedSubtitle, // ✅ localized
                                      textAlign: TextAlign.left,
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 3,
                                      style: GoogleFonts.inter(
                                        color: CustomColor.black,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                    // ✅ With card holder
                    if ((cardTypeModel?.cardWithCardHolder?.toString() ?? "") == "1")
                      GestureDetector(
                        onTap: () {
                          UserDataManager().cardholderSave("1");
                          showModalBottomSheet(
                            useSafeArea: true,
                            context: context,
                            elevation: 5,
                            builder: (context) => const BottomSheetContentStep3(),
                          );
                        },
                        child: Container(
                          height: 96,
                          margin: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: CustomColor.whiteColor,
                            borderRadius: BorderRadius.circular(9),
                            boxShadow: [
                              BoxShadow(
                                color: CustomColor.black.withValues(alpha:0.4),
                                offset: const Offset(0, 2),
                                blurRadius: 4,
                                spreadRadius: -2,
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Image.network(
                                  cardTypeModel?.cardImage?.toString() ?? "",
                                  loadingBuilder: (context, child, progress) {
                                    if (progress == null) return child;
                                    return const Center(
                                      child: CircularProgressIndicator(),
                                    );
                                  },
                                  errorBuilder: (context, error, stackTrace) {
                                    debugPrint('Error loading image: $error');
                                    return Image.asset('images/card/card_demo.png');
                                  },
                                  height: 40,
                                  width: 64,
                                ),
                              ),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  DynText(
                                    t.cardHolderPrintedTitle, // ✅ localized
                                    textAlign: TextAlign.left,
                                    style: GoogleFonts.inter(
                                      color: CustomColor.black,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  SizedBox(
                                    width: 220,
                                    child: DynText(
                                      t.cardHolderPrintedSubtitle, // ✅ localized
                                      textAlign: TextAlign.left,
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 3,
                                      style: GoogleFonts.inter(
                                        color: CustomColor.black,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/*----------------step 3----------------*/

class BottomSheetContentStep3 extends StatefulWidget {
  const BottomSheetContentStep3({super.key});

  @override
  State<BottomSheetContentStep3> createState() =>
      _BottomSheetContentStep3State();
}

class _BottomSheetContentStep3State extends State<BottomSheetContentStep3> {
  final DashboardBloc _cardOrderTypeBloc = DashboardBloc();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _address = TextEditingController();
  final TextEditingController _postalCode = TextEditingController();
  final TextEditingController _city = TextEditingController();
  final TextEditingController _country = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cardOrderTypeBloc.add(CardTypeEvent());
    _address.text = "address";
    _city.text = 'city';
    _postalCode.text = '000';
    // _country.text = "Select Country";
  }

  @override
  void dispose() {
    _address.dispose();
    _postalCode.dispose();
    _city.dispose();
    _country.dispose();
    _cardOrderTypeBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!; // ✅ add this

    return BlocListener(
      bloc: _cardOrderTypeBloc,
      listener: (context, DashboardState state) {
        if (state.statusModel?.status == 0) {
          CustomToast.showError(context, t.sorryTitle, state.statusModel!.message!);
        }

        if (state.cardOderDetailsModel?.status == 1) {
          showModalBottomSheet(
            useSafeArea: true,
            context: context,
            elevation: 5,
            builder: (context) {
              return const BottomSheetContentStep4();
            },
          );
        }
      },
      child: BlocBuilder(
        bloc: _cardOrderTypeBloc,
        builder: (context, DashboardState state) {
          // ✅ safer null checks while loading
          final shipping = state.cardTypeModel?.shipping;

          if (shipping != null) {
            _address.text = shipping.address?.toString() ?? "";
            _city.text = shipping.city?.toString() ?? "";
            _postalCode.text = shipping.postalcode?.toString() ?? "";
          }

          return Scaffold(
            backgroundColor: CustomColor.transparent,
            body: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              decoration: BoxDecoration(
                color: CustomColor.whiteColor,
                borderRadius:
                const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: ProgressHUD(
                inAsyncCall: state.isloading,
                child: Form(
                  key: _formKey,
                  child: ListView(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: CustomImageWidget(
                              imagePath: StaticAssets.closeBlack,
                              imageType: 'svg',
                              height: 20,
                            ),
                          ),
                          DynText(
                            t.cardShippingDetailsTitle, // ✅ localized
                            style: GoogleFonts.inter(
                              color: CustomColor.black,
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 20),
                        ],
                      ),
                      const SizedBox(height: 20),

                      InputTextCustom(
                        controller: _address,
                        hint: t.addressHint, // ✅ localized
                        label: t.addressLabel, // ✅ localized
                        isEmail: false,
                        isPassword: false,
                        onChanged: () {},
                      ),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            width: MediaQuery.of(context).size.width * 0.30,
                            margin: const EdgeInsets.only(right: 5),
                            child: InputTextCustom(
                              controller: _postalCode,
                              hint: t.postalCodeHint, // ✅ localized
                              label: t.postalCodeLabel, // ✅ localized
                              isEmail: false,
                              isPassword: false,
                              onChanged: () {},
                            ),
                          ),
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.57,
                            child: InputTextCustom(
                              controller: _city,
                              hint: t.cityHint, // ✅ localized
                              label: t.cityLabel, // ✅ localized
                              isEmail: false,
                              isPassword: false,
                              onChanged: () {},
                            ),
                          ),
                        ],
                      ),

                      CardCountryWidget(
                        controller: _country,
                        hint: t.selectCountryHint, // ✅ localized
                        label: t.countryLabel, // ✅ localized
                        nationality: true,
                        listitems: state.cardTypeModel!.shipping!.country,
                        selectString: t.selectCountryHint, // ✅ localized
                      ),

                      PrimaryButtonWidget(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            UserDataManager().userAddressSave(_address.text);
                            UserDataManager().userCitySave(_city.text);
                            UserDataManager().userPostalCodeSave(_postalCode.text);

                            _cardOrderTypeBloc.add(CardFeeEvent());
                          }
                        },
                        buttonText: t.continueText, // ✅ localized
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}


class BottomSheetContentStep4 extends StatefulWidget {
  const BottomSheetContentStep4({super.key});

  @override
  State<BottomSheetContentStep4> createState() =>
      _BottomSheetContentStep4State();
}

class _BottomSheetContentStep4State extends State<BottomSheetContentStep4> {
  final DashboardBloc _cardOrderDetailsBloc = DashboardBloc();

  final SingleValueDropDownController _ibanAccountDropDownController =
  SingleValueDropDownController();

  bool bordershoww = false;
  String selectedIban = '';
  String? ibanId;

  @override
  void initState() {
    super.initState();
    _cardOrderDetailsBloc.add(CardFeeEvent());
    _cardOrderDetailsBloc.add(CardIbanCallEvent());
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!; // ✅ add this

    return BlocListener(
      bloc: _cardOrderDetailsBloc,
      listener: (context, DashboardState state) {
        if (state.statusModel?.status == 0) {
          CustomToast.showError(context, t.sorryTitle, state.statusModel!.message!);
        }

        if (state.cardOrderConfirmModel?.status == 1) {
          Navigator.pushNamedAndRemoveUntil(
              context, 'cardScreen', (route) => false);
        }
      },
      child: BlocBuilder(
        bloc: _cardOrderDetailsBloc,
        builder: (context, DashboardState state) {
          // ✅ safer null handling (prevents crash while loading)
          final card = state.cardOderDetailsModel?.card;
          final symbol = state.cardOderDetailsModel?.symbol ?? "";

          final String cardFee = card?.fee?.toString() ?? "";
          final String shippingFee = card?.shippingCost?.toString() ?? "";
          final String totalFee = card?.total?.toString() ?? "";

          final ibanList =
              state.cardIbanGetCustomAccountsModel?.ibaninfo ?? const [];

          return Material(
            color: CustomColor.whiteColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Container(
              height: MediaQuery.of(context).size.height * 0.48,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              width: MediaQuery.of(context).size.width,
              child: ProgressHUD(
                inAsyncCall: state.isloading,
                child: ListView(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: CustomImageWidget(
                            imagePath: StaticAssets.closeBlack,
                            imageType: 'svg',
                            height: 20,
                          ),
                        ),
                        DynText(
                          t.confirmOrderTitle, // ✅ localized
                          style: GoogleFonts.inter(
                            color: CustomColor.black,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 20),
                      ],
                    ),
                    const SizedBox(height: 20),

                    /// ✅ IBAN dropdown
                    if (ibanList.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 0),
                        child: DefaultDropDownFieldWithTitleWidget(
                          controller: _ibanAccountDropDownController,
                          title: t.payWithTitle, // ✅ localized
                          hint: t.selectIbanHint, // ✅ localized
                          dropDownItemCount: ibanList.length,
                          dropDownList: ibanList
                              .map<DropDownValueModel>((Ibaninfo iban) {
                            return DropDownValueModel(
                              name:
                              "${iban.label} (${iban.balance} ${iban.currency})",
                              value: iban,
                            );
                          }).toList(),
                          onChanged: (val) {
                            setState(() {
                              selectedIban =
                                  (val as DropDownValueModel).value?.ibanId;
                              ibanId = val.value.ibanId;
                              bordershoww = true;
                            });
                          },
                        ),
                      ),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: CustomColor.hubContainerBgColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              DynText(
                                t.cardCostLabel, // ✅ localized
                                textAlign: TextAlign.left,
                                style: GoogleFonts.inter(
                                  color: CustomColor.black,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              DynText(
                                "$symbol $cardFee",
                                style: GoogleFonts.inter(
                                  color: CustomColor.black.withValues(alpha:0.7),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                ),
                              )
                            ],
                          ),

                          if (shippingFee != "0.00" &&
                              shippingFee != "null" &&
                              shippingFee.isNotEmpty)
                            const SizedBox(height: 10),

                          if (shippingFee != "0.00" &&
                              shippingFee != "null" &&
                              shippingFee.isNotEmpty)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                DynText(
                                  t.shippingCostLabel, // ✅ localized
                                  textAlign: TextAlign.left,
                                  style: GoogleFonts.inter(
                                    color: CustomColor.black,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                DynText(
                                  "$symbol $shippingFee",
                                  textAlign: TextAlign.left,
                                  style: GoogleFonts.inter(
                                    color: CustomColor.black.withValues(alpha:0.7),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                  ),
                                )
                              ],
                            ),

                          const SizedBox(height: 10),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              DynText(
                                t.totalCostLabel, // ✅ localized
                                textAlign: TextAlign.left,
                                style: GoogleFonts.inter(
                                  color: CustomColor.black,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              if (totalFee.isNotEmpty)
                                DynText(
                                  "$symbol $totalFee",
                                  textAlign: TextAlign.left,
                                  style: GoogleFonts.inter(
                                    color: CustomColor.black.withValues(alpha:0.7),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                  ),
                                )
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    PrimaryButtonWidget(
                      onPressed: () {
                        UserDataManager().cardShippingCostSave(shippingFee);

                        if (ibanId == null || ibanId!.isEmpty) {
                          CustomToast.showError(
                            context,
                            t.sorryTitle,
                            t.selectIbanValidation, // ✅ localized
                          );
                          return;
                        }

                        _cardOrderDetailsBloc
                            .add(CardOrderConfirmEvent(ibanId: ibanId!));
                      },
                      buttonText: t.nextText, // ✅ localized
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}


class TrxConfirmationSreen extends StatefulWidget {
  const TrxConfirmationSreen({super.key});

  @override
  State<TrxConfirmationSreen> createState() => _TrxConfirmationSreenState();
}

class _TrxConfirmationSreenState extends State<TrxConfirmationSreen> {
  final DashboardBloc _trxBloc = DashboardBloc();

  @override
  void initState() {
    super.initState();
    _trxBloc.add(TrxBiometricDetailsEvent(uniqueId: "123456789"));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!; // ✅ add this

    return BlocListener(
      bloc: _trxBloc,
      listener: (context, DashboardState state) {
        if (state.statusModel?.status == 0) {
          CustomToast.showError(
            context,
            t.sorryTitle, // ✅ localized
            state.statusModel!.message!,
          );
        }
      },
      child: BlocBuilder(
        bloc: _trxBloc,
        builder: (context, DashboardState state) {
          final data = state.trxBiometricConfirmationNotificationsModel?.data;

          final String body = data?.body?.toString() ?? "";
          final String image = data?.image?.toString() ?? "";
          final String title = data?.title?.toString() ?? "";

          return Material(
            color: Colors.white,
            child: Container(
              color: Colors.white,
              height: MediaQuery.of(context).size.height,
              width: MediaQuery.of(context).size.width,
              child: ProgressHUD(
                inAsyncCall: state.isloading,
                child: Column(
                  children: [
                    Expanded(
                      child: ScrollConfiguration(
                        behavior: CustomScrollBehavior(),
                        child: Padding(
                          padding: const EdgeInsets.only(left: 18, right: 18),
                          child: ListView(
                            children: [
                              const SizedBox(height: 20),

                              /// Title
                              DynText(
                                title,
                                style: GoogleFonts.inter(
                                  fontSize: 18,
                                  color: Colors.black,
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),

                              const SizedBox(height: 150),

                              Column(
                                children: [
                                  /// Image
                                  if (image.isNotEmpty)
                                    Image.network(
                                      image,
                                      height: 100,
                                      loadingBuilder: (BuildContext context,
                                          Widget child,
                                          ImageChunkEvent? loadingProgress) {
                                        if (loadingProgress == null) {
                                          return child;
                                        }
                                        return const Center(
                                          child: CircularProgressIndicator(),
                                        );
                                      },
                                      errorBuilder: (BuildContext context,
                                          Object error,
                                          StackTrace? stackTrace) {
                                        debugPrint('Error loading image: $error');
                                        return Image.asset(
                                          'images/bell.png',
                                          height: 100,
                                        );
                                      },
                                    )
                                  else
                                    Image.asset(
                                      'images/bell.png',
                                      height: 100,
                                    ),

                                  /// Body
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.center,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const SizedBox(height: 20),
                                        DynText(
                                          body,
                                          textAlign: TextAlign.center,
                                          style: GoogleFonts.inter(
                                            fontSize: 16,
                                            color: Colors.black,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              Column(
                                children: [
                                  const SizedBox(height: 100),

                                  /// Instruction text (localized)
                                  Container(
                                    alignment: Alignment.center,
                                    padding: const EdgeInsets.all(10),
                                    child: DynText(
                                      t.trxApproveInstruction, // ✅ localized
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        color: Colors.grey,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ),

                                  /// Approve button
                                  Container(
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 10),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(100),
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xff090B78),
                                          Color(0xff090B78)
                                        ],
                                      ),
                                    ),
                                    child: ElevatedButton(
                                      onPressed: () {
                                        Navigator.popUntil(
                                            context, (route) => route.isFirst);

                                        _trxBloc.add(
                                          TrxBiometricConfirmOrCancelEvent(
                                            uniqueId: "123456789",
                                            loginStatus: "APPROVED",
                                          ),
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                          BorderRadius.circular(15.0),
                                        ),
                                        backgroundColor: Colors.transparent,
                                        elevation: 0,
                                        shadowColor: Colors.transparent,
                                        minimumSize:
                                        const Size.fromHeight(50),
                                      ),
                                      child: DynText(
                                        t.approveText, // ✅ localized
                                        style: GoogleFonts.inter(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 30),

                                  /// Decline
                                  InkWell(
                                    onTap: () {
                                      Navigator.popUntil(
                                          context, (route) => route.isFirst);

                                      _trxBloc.add(
                                        TrxBiometricConfirmOrCancelEvent(
                                          uniqueId: "123456789",
                                          loginStatus: "DECLINED",
                                        ),
                                      );
                                    },
                                    child: SizedBox(
                                      width: double.infinity,
                                      height: 40,
                                      child: Center(
                                        child: DynText(
                                          t.declineText, // ✅ localized
                                          style: GoogleFonts.inter(
                                            color: Colors.black.withValues(alpha:0.7),
                                            fontSize: 16,
                                            decoration:
                                            TextDecoration.underline,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

