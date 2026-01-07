import 'package:gptbanqbusiness/Screens/card_section/widgets/card_limit_sheet_widget.dart';
import 'package:gptbanqbusiness/utils/user_data_manager.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../keys/User.dart';
import '../../l10n/app_localizations.dart';
import '../../translation/dyn_text.dart';
import '../../utils/assets.dart';
import '../../utils/input_fields/custom_color.dart';
import '../../widgets/buttons/default_back_button_widget.dart';
import '../../widgets/buttons/primary_button_widget.dart';
import '../../widgets/custom_image_widget.dart';
import '../../widgets/custom_loading/cutom_progress_bar.dart';
import '../../widgets/input_fields/input_textform.dart';
import '../../widgets/main/card_transaction_details_widget.dart';
import '../../widgets/main_logo_widget.dart';
import '../../widgets/toast/custom_dialog_widget.dart';
import '../../widgets/toast/custom_toast.dart';
import '../dashboard/bloc/dashboard_bloc.dart';

class CardSettingsScreen extends StatefulWidget {
  const CardSettingsScreen({super.key});

  @override
  State<CardSettingsScreen> createState() => _CardSettingsScreenState();
}

class _CardSettingsScreenState extends State<CardSettingsScreen> {
  bool active = false;
  int? onlinePayment;
  int? recurringPayments;
  int? contactless;
  int? pinBlockUnblock;
  String? blockCardMessage;
  String symbol = "";

  String? isVirtual;
  String? provider;

  // NEW state for rules
  String limitid = "";
  String trxType = "";
  String period = "";
  String currency = "";
  String maxAmount = "";
  String maxAttempts = "";
  String cardLimitId = "";

  final DashboardBloc _cardSettingBloc = DashboardBloc();

  Future<void> _onRefresh() async {
    debugPrint('_onRefresh');

    _cardSettingBloc.add(CardDetailsEvent());
    _cardSettingBloc.add(CardLimitDefaultTypeEvent());
  }

  @override
  void initState() {
    super.initState();
    User.Screen = 'card Settings Screen';

    _cardSettingBloc.add(CardDetailsEvent());
    _cardSettingBloc.add(CardLimitDefaultTypeEvent());
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!; // ✅ add this

    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      body: BlocListener(
        bloc: _cardSettingBloc,
        listener: (context, DashboardState state) {
          if (state.statusModel?.status == 0) {
            CustomToast.showError(context, t.sorry, state.statusModel!.message!);
          }

          if (state.userCardDetailsModel?.status == 1) {
            onlinePayment = int.parse(state.userCardDetailsModel!.userCardDetails!
                .cardSetting!.online
                .toString());
            pinBlockUnblock = int.parse(state.userCardDetailsModel!.userCardDetails!
                .cardSetting!.atmlBlock
                .toString());
            recurringPayments = int.parse(state.userCardDetailsModel!.userCardDetails!
                .cardSetting!.recurring
                .toString());
            contactless = int.parse(state.userCardDetailsModel!.userCardDetails!
                .cardSetting!.contactless
                .toString());

            blockCardMessage = state.userCardDetailsModel!.userCardDetails!
                .cardSetting!.blockCardMessage
                .toString();

            isVirtual =
                state.userCardDetailsModel!.userCardDetails!.cardMaterial.toString();
            provider =
                state.userCardDetailsModel!.userCardDetails!.provider!.toString();

            debugPrint("----------check-----------");
            debugPrint(onlinePayment.toString());
            debugPrint(recurringPayments.toString());
            debugPrint(contactless.toString());
            debugPrint(pinBlockUnblock.toString());
            debugPrint("----------check-----------");

            symbol = state.userCardDetailsModel!.userCardDetails!.symbol.toString();
          }

          if (state.cardBlockUnblockModel?.status == 1) {
            CustomToast.showSuccess(
                context, t.success, state.cardBlockUnblockModel!.message!);
            Navigator.pushNamedAndRemoveUntil(
                context, 'cardScreen', (route) => false);
          }

          if (state.cardReplaceModel?.status == 1) {
            CustomToast.showSuccess(
                context, t.success, state.cardReplaceModel!.message!);
          }

          if (state.cardLimitDefaultTypeModel?.status == 1) {
            final cardLimitList = state.cardLimitDefaultTypeModel?.cardLimit ?? [];

            if (cardLimitList.isNotEmpty) {
              setState(() {
                limitid = cardLimitList.first.limitId.toString();
                trxType = cardLimitList.first.type.toString();
                period = cardLimitList.first.period.toString();
                currency = cardLimitList.first.currency.toString();
                maxAmount = cardLimitList.first.maxAmount.toString();
                maxAttempts = cardLimitList.first.maxAttempts.toString();
                cardLimitId = cardLimitList.first.limitId ?? "";
              });
            }
          } else if (state.cardLimitDefaultTypeModel?.status == 0) {
            CustomToast.showError(
                context, t.sorry, state.cardLimitDefaultTypeModel!.message!);
          }

          if (state.statusModel?.status == 1) {
            CustomToast.showSuccess(
                context, t.success, state.statusModel!.message!);
          } else if (state.statusModel?.status == 0) {
            CustomToast.showError(context, t.sorry, state.statusModel!.message!);
          }

          if (state.deleteCardLimitModel?.status == 1) {
            Navigator.pushNamedAndRemoveUntil(
                context, 'cardSettingsScreen', (route) => true);
          } else if (state.deleteCardLimitModel?.status == 0) {
            CustomToast.showError(
                context, t.sorry, state.deleteCardLimitModel!.message!);
          }
        },
        child: BlocBuilder(
          bloc: _cardSettingBloc,
          builder: (context, DashboardState state) {
            return SafeArea(
              child: ProgressHUD(
                inAsyncCall: state.isloading,
                child: RefreshIndicator(
                  onRefresh: _onRefresh,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: ListView(
                      children: [
                        appBarSection(context, state),
                        cardSection(context, state),
                        settingSection(context, state),
                        settingsOptions(context, state),
                        if (provider == "quicko")
                          if (trxType.isNotEmpty)
                            defaultCardLimits(context, state)
                          else
                            defaultCardLimitsAdd(context, state),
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


  Container appBarSection(BuildContext context, state) {
    final t = AppLocalizations.of(context)!; // ✅ add this

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          DefaultBackButtonWidget(onTap: () {
            Navigator.pushNamedAndRemoveUntil(
                context, 'debitCardScreen', (route) => false);
          }),
          DynText(
            t.cardSettingTitle, // was: 'Card Setting'
            style: GoogleFonts.inter(
              color: CustomColor.black,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 20),
        ],
      ),
    );
  }

  Center cardSection(BuildContext context, state) {
    return Center(
      child: Image.network(
        state.userCardDetailsModel!.userCardDetails!.cardImage.toString(),
        width: MediaQuery.of(context).size.width,
        loadingBuilder: (BuildContext context, Widget child,
            ImageChunkEvent? loadingProgress) {
          if (loadingProgress == null) {
            return child;
          } else {
            return const Center(
              child: MainLogoWidget(height: 200),
            );
          }
        },
        errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) {
          debugPrint('Error loading image: $error');
          return const MainLogoWidget(height: 200);
        },
      ),
    );
  }


  Container settingSection(BuildContext context, state) {
    final t = AppLocalizations.of(context)!; // ✅ add this

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          /* _isVirtual == "virtual"
            ? Container()
            : GestureDetector(
                onTap: () {
                  CustomDialogWidget.showWarningDialog(
                      context: context,
                      title: t.replaceCardTitle, // was: "Replace Card"
                      subTitle: t.replaceCardConfirm, // was: "Do you want to replace card?"
                      btnOkText: t.yes, // was: "Yes"
                      btnCancelText: t.no, // was: "No"
                      btnOkOnPress: () {
                        _cardSettingBloc.add(CardReplaceEvent());
                      },
                      btnCancelOnPress: () {});
                },
                child: Container(
                  alignment: Alignment.center,
                  height: 44,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(1000),
                    color: CustomColor.primaryColor,
                  ),
                  child: Row(
                    children: [
                      CustomImageWidget(
                        imagePath: StaticAssets.replaceCard,
                        imageType: 'svg',
                        height: 14,
                      ),
                      const SizedBox(width: 8),
                      DynText(
                        t.replaceCard, // was: 'Replace Card'
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          color: CustomColor.whiteColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),*/
          Expanded(
            child: GestureDetector(
              onTap: () {
                CustomDialogWidget.showWarningDialog(
                  context: context,
                  title: t.changePinTitle, // was: "Change Pin"
                  subTitle: t.changePinConfirm, // was: "Do you want to change pin?"
                  btnOkText: t.yes, // was: "Yes"
                  btnCancelText: t.cancel, // was: "Cancel"
                  btnOkOnPress: () {
                    Navigator.pushNamedAndRemoveUntil(
                        context, 'cardChangePinScreen', (route) => false);
                  },
                  btnCancelOnPress: () {},
                );
              },
              child: Container(
                alignment: Alignment.center,
                height: 44,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(1000),
                  color: CustomColor.green.withValues(alpha:0.1),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.lock,
                      color: CustomColor.green,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    DynText(
                      t.changePin, // was: 'Change Pin'
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        color: CustomColor.green,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: GestureDetector(
              onTap: () {
                CustomDialogWidget.showWarningDialog(
                  context: context,
                  title: t.blockCardTitle, // was: "Block Card"
                  subTitle: state.userCardDetailsModel!.userCardDetails!
                      .cardSetting!.blockCardMessage!
                      .toString(),
                  btnOkText: t.block, // was: "Block"
                  btnCancelText: t.cancel, // was: "Cancel"
                  btnOkOnPress: () {
                    UserDataManager().cardBlockUnblockStatusSave("block");
                    _cardSettingBloc.add(CardBlockUnblockEvent());
                  },
                  btnCancelOnPress: () {},
                );
              },
              child: Container(
                alignment: Alignment.center,
                height: 44,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(1000),
                  color: CustomColor.errorColor.withValues(alpha:0.1),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomImageWidget(
                      imagePath: StaticAssets.blockCard,
                      imageType: 'svg',
                      height: 14,
                    ),
                    const SizedBox(width: 8),
                    DynText(
                      t.blockCard, // was: 'Block Card'
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        color: CustomColor.errorColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Column settingsOptions(BuildContext context, state) {
    return Column(
      children: [
        /*  if (_isVirtual != "virtual")
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 5),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  DynText(
                    t.posDailyLimit, // was: 'POS Daily Limit'
                    style: GoogleFonts.inter(
                        color: Colors.black,
                        fontSize: 14,
                        fontWeight: FontWeight.w500),
                  ),
                ],
              ),
              InkWell(
                onTap: () {
                  showModalBottomSheet(
                        useSafeArea: true,
                    context: context,
                    elevation: 5,
                    isScrollControlled: true,
                    builder: (context) {
                      return const DailyLimitWidget();
                    },
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DynText(
                          symbol,
                          style: GoogleFonts.inter(
                            color: CustomColor.black,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        DynText(
                          state.userCardDetailsModel!.userCardDetails!
                              .cardSetting!.dailyLimit
                              .toString(),
                          style: GoogleFonts.inter(
                            color: CustomColor.black,
                            fontSize: 17,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              )
            ],
          ),
        ),*/
        /* ... (rest of your commented sections unchanged) ... */
      ],
    );
  }


  Widget defaultCardLimitsAdd(BuildContext context, DashboardState state) {
    final t = AppLocalizations.of(context)!; // ✅ add this

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: CustomColor.black.withValues(alpha:0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header + Add
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  DynText(
                    t.cardLimitsTitle, // was: 'Card Limits'
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: CustomColor.primaryColor,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                        useSafeArea: true,
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) {
                          return FractionallySizedBox(
                            heightFactor: 0.7, // 70% height
                            child: CardLimitSheetWidget(
                              editType: "add",
                              trxType: trxType,
                              period: period,
                              currency: currency,
                              maxAmount: maxAmount,
                              maxAttempts: maxAttempts,
                              cardLimitId: limitid,
                            ),
                          );
                        },
                      );
                    },
                    child: Container(
                      alignment: Alignment.center,
                      height: 44,
                      width: 100,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(1000),
                        color: CustomColor.green.withValues(alpha:0.1),
                      ),
                      child: DynText(
                        t.add, // was: 'Add'
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: CustomColor.green,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget defaultCardLimits(BuildContext context, DashboardState state) {
    final t = AppLocalizations.of(context)!; // ✅ add this

    return Column(
      children: [
        const SizedBox(height: 12),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: CustomColor.black.withValues(alpha:0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header + Edit
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  DynText(
                    t.cardLimitsTitle, // was: 'Card Limits'
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: CustomColor.black,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                        useSafeArea: true,
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) {
                          return FractionallySizedBox(
                            heightFactor: 0.7, // 70% height
                            child: CardLimitSheetWidget(
                              editType: "edit",
                              trxType: trxType,
                              period: period,
                              currency: currency,
                              maxAmount: maxAmount,
                              maxAttempts: maxAttempts,
                              cardLimitId: limitid,
                            ),
                          );
                        },
                      );
                    },
                    child: Container(
                      alignment: Alignment.center,
                      height: 44,
                      width: 100,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(1000),
                        color: CustomColor.green.withValues(alpha:0.1),
                      ),
                      child: DynText(
                        t.edit, // was: 'Edit'
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: CustomColor.green,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Summary rows (read-only)
              TransactionTextRowWidget(
                label: t.typeLabel, // was: 'Type'
                value: trxType.isNotEmpty ? trxType : t.notSelectedYet,
              ),
              const SizedBox(height: 8),
              TransactionTextRowWidget(
                label: t.maxAmountLabel, // was: 'Max Amount'
                value:
                '${maxAmount.isNotEmpty ? maxAmount : 0} ${currency.toUpperCase()}',
              ),
              const SizedBox(height: 8),
              TransactionTextRowWidget(
                label: t.maxAttemptsLabel, // was: 'Max Attempts'
                value: maxAttempts.isNotEmpty ? maxAttempts : "0",
              ),
              const SizedBox(height: 8),
              TransactionTextRowWidget(
                label: t.periodLabel, // was: 'Period'
                value: period.isNotEmpty ? period : t.notSelectedYet,
              ),
              const SizedBox(height: 8),
              TransactionTextRowWidget(
                label: t.currencyLabel, // was: 'Currency'
                value: currency.isNotEmpty ? currency.toUpperCase() : t.notSelectedYet,
              ),

              if (trxType.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: GestureDetector(
                    onTap: () {
                      CustomDialogWidget.showWarningDialog(
                        context: context,
                        title: t.cardLimitTitle, // was: "Card Limit"
                        subTitle: t.deleteCardLimitConfirm, // was: "Do you want to delete your card limit?"
                        btnOkText: t.yes, // was: "Yes"
                        btnCancelText: t.no, // was: "No"
                        btnOkOnPress: () {
                          _cardSettingBloc.add(
                            DeleteCardLimitTypeEvent(limitId: limitid),
                          );
                        },
                        btnCancelOnPress: () {},
                      );
                    },
                    child: Container(
                      alignment: Alignment.center,
                      height: 44,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(1000),
                        color: CustomColor.errorColor.withValues(alpha:0.1),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          DynText(
                            t.delete, // was: 'Delete'
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              color: CustomColor.errorColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

}

class _SwitchWidget extends StatefulWidget {
  final bool initialValue;
  final ValueChanged<bool> onChanged;

  const _SwitchWidget({
    required this.initialValue,
    required this.onChanged,
  });

  @override
  _SwitchWidgetState createState() => _SwitchWidgetState();
}

class _SwitchWidgetState extends State<_SwitchWidget> {
  late bool _value;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoSwitch(
      value: _value,
      onChanged: (value) {
        setState(() {
          _value = value;
        });
        widget.onChanged(value);
      },
    );
  }
}

class DailyLimitWidget extends StatefulWidget {
  const DailyLimitWidget({super.key});

  @override
  State<DailyLimitWidget> createState() => _DailyLimitWidgetState();
}

class _DailyLimitWidgetState extends State<DailyLimitWidget> {
  final DashboardBloc _cardSettingBloc = DashboardBloc();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _dailyLimitAmountController =
  TextEditingController();
  final TextEditingController _contactlassLimitAmountController =
  TextEditingController();

  @override
  void initState() {
    super.initState();
    _cardSettingBloc.add(CardDetailsEvent());
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!; // ✅ add this

    return BlocListener(
      bloc: _cardSettingBloc,
      listener: (context, DashboardState state) {
        if (state.statusModel?.status == 0) {
          CustomToast.showError(context, t.sorryTitle, state.statusModel!.message!);
        }

        if (state.cardSettingsModel?.status == 1) {
          UserDataManager().cardNumberShowSave("false");
          Navigator.pushNamedAndRemoveUntil(
              context, 'cardSettingsScreen', (route) => true);
        }
      },
      child: BlocBuilder(
          bloc: _cardSettingBloc,
          builder: (context, DashboardState state) {
            _dailyLimitAmountController.text = state
                .userCardDetailsModel!.userCardDetails!.cardSetting!.dailyLimit
                .toString();
            _contactlassLimitAmountController.text = state.userCardDetailsModel!
                .userCardDetails!.cardSetting!.contactlessLimit
                .toString();
            return Container(
              height: MediaQuery.of(context).size.height * 0.8,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              decoration: const BoxDecoration(
                color: CustomColor.scaffoldBg,
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(20),
                  topLeft: Radius.circular(20),
                ),
              ),
              child: ProgressHUD(
                inAsyncCall: state.isloading,
                child: Form(
                  key: _formKey,
                  child: ListView(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            alignment: Alignment.topLeft,
                            child: GestureDetector(
                                onTap: () {
                                  Navigator.pop(context);
                                },
                                child: CustomImageWidget(
                                  imagePath: StaticAssets.xClose,
                                  imageType: 'svg',
                                  height: 24,
                                )),
                          ),
                          Container(
                            alignment: Alignment.center,
                            child: GestureDetector(
                              onTap: () {
                                Navigator.pop(context);
                              },
                              child: DynText(
                                t.limitsTitle,
                                style: GoogleFonts.inter(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w500,
                                    color: CustomColor.black),
                              ),
                            ),
                          ),
                          const SizedBox(width: 40),
                        ],
                      ),
                      const SizedBox(height: 20),
                      InputTextCustom(
                          controller: _dailyLimitAmountController,
                          hint: t.dailyLimitHint,
                          label: t.posDailyLimitLabel,
                          isEmail: false,
                          isPassword: false,
                          onChanged: () {}),
                      InputTextCustom(
                          controller: _contactlassLimitAmountController,
                          hint: t.contactlessLimitHint,
                          label: t.contactlessLimitLabel,
                          isEmail: false,
                          isPassword: false,
                          onChanged: () {}),
                      const SizedBox(height: 10),
                      PrimaryButtonWidget(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            // All fields are valid, continue with the action
                            UserDataManager().cardDailyLimitSave(
                                _dailyLimitAmountController.text);
                            UserDataManager().cardContactlessLimitSave(
                                _contactlassLimitAmountController.text);

                            _cardSettingBloc.add(CardSettingsEvent());
                          }
                        },
                        buttonText: t.continueText,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
    );
  }
}

class VirtualDailyLimitWidget extends StatefulWidget {
  const VirtualDailyLimitWidget({super.key});

  @override
  State<VirtualDailyLimitWidget> createState() =>
      _VirtualDailyLimitWidgetState();
}

class _VirtualDailyLimitWidgetState extends State<VirtualDailyLimitWidget> {
  final DashboardBloc _cardSettingBloc = DashboardBloc();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _contactlassLimitAmountController =
  TextEditingController();

  @override
  void initState() {
    super.initState();
    _cardSettingBloc.add(CardDetailsEvent());
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!; // ✅ add this

    return BlocListener(
      bloc: _cardSettingBloc,
      listener: (context, DashboardState state) {
        if (state.statusModel?.status == 0) {
          CustomToast.showError(context, t.sorryTitle, state.statusModel!.message!);
        }

        if (state.cardSettingsModel?.status == 1) {
          UserDataManager().cardNumberShowSave("false");
          Navigator.pushNamedAndRemoveUntil(
              context, 'cardSettingsScreen', (route) => true);
        }
      },
      child: BlocBuilder(
          bloc: _cardSettingBloc,
          builder: (context, DashboardState state) {
            _contactlassLimitAmountController.text = state.userCardDetailsModel!
                .userCardDetails!.cardSetting!.contactlessLimit
                .toString();
            return Container(
              height: MediaQuery.of(context).size.height * 0.8,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              decoration: BoxDecoration(
                color: CustomColor.scaffoldBg,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(20),
                  topLeft: Radius.circular(20),
                ),
              ),
              child: ProgressHUD(
                inAsyncCall: state.isloading,
                child: Form(
                  key: _formKey,
                  child: ListView(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            alignment: Alignment.topLeft,
                            child: GestureDetector(
                                onTap: () {
                                  Navigator.pop(context);
                                },
                                child: CustomImageWidget(
                                  imagePath: StaticAssets.xClose,
                                  imageType: 'svg',
                                  height: 24,
                                )),
                          ),
                          Container(
                            alignment: Alignment.center,
                            child: GestureDetector(
                              onTap: () {
                                Navigator.pop(context);
                              },
                              child: DynText(
                                t.limitsTitle,
                                style: GoogleFonts.inter(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w500,
                                    color: CustomColor.black),
                              ),
                            ),
                          ),
                          const SizedBox(
                            width: 45,
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      InputTextCustom(
                          controller: _contactlassLimitAmountController,
                          hint: t.contactlessLimitHint,
                          label: t.contactlessLimitLabel,
                          isEmail: false,
                          isPassword: false,
                          onChanged: () {}),
                      const SizedBox(
                        height: 10,
                      ),
                      PrimaryButtonWidget(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            // All fields are valid, continue with the action
                            UserDataManager().cardDailyLimitSave("");
                            UserDataManager().cardContactlessLimitSave(
                                _contactlassLimitAmountController.text);

                            _cardSettingBloc.add(CardSettingsEvent());
                          }
                        },
                        buttonText: t.continueText,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
    );
  }
}

