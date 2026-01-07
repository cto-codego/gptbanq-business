import 'package:gptbanqbusiness/Screens/card_section/widgets/card_limit_sheet_widget.dart';
import 'package:gptbanqbusiness/utils/user_data_manager.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Models/card/card_limit_default_type_model.dart';
import '../../keys/User.dart';
import '../../l10n/app_localizations.dart';
import '../../translation/dyn_text.dart';
import '../../utils/assets.dart';
import '../../utils/input_fields/custom_color.dart';
import '../../widgets/buttons/custom_floating_action_button.dart';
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
  int? _onlinePayment;
  int? _recurringPayments;
  int? _contactless;
  int? _pinBlockUnblock;
  String? blockCardMessage;
  String symbol = "";

  String? isVirtual;
  String? provider;

  List<CardLimit> _limits = [];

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
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: BlocListener(
        bloc: _cardSettingBloc,
        listener: (context, DashboardState state) {
          if (state.statusModel?.status == 0) {
            CustomToast.showError(
              context,
              t.sorryTitle, // ✅ localized
              state.statusModel!.message!,
            );
          }

          if (state.userCardDetailsModel?.status == 1) {
            _onlinePayment = int.parse(state
                .userCardDetailsModel!.userCardDetails!.cardSetting!.online
                .toString());
            _pinBlockUnblock = int.parse(state
                .userCardDetailsModel!.userCardDetails!.cardSetting!.atmlBlock
                .toString());
            _recurringPayments = int.parse(state
                .userCardDetailsModel!.userCardDetails!.cardSetting!.recurring
                .toString());
            _contactless = int.parse(state
                .userCardDetailsModel!.userCardDetails!.cardSetting!.contactless
                .toString());

            blockCardMessage = state.userCardDetailsModel!.userCardDetails!
                .cardSetting!.blockCardMessage
                .toString();

            isVirtual = state
                .userCardDetailsModel!.userCardDetails!.cardMaterial
                .toString();
            provider = state.userCardDetailsModel!.userCardDetails!.provider!
                .toString();

            debugPrint("----------check-----------");
            debugPrint(_onlinePayment.toString());
            debugPrint(_recurringPayments.toString());
            debugPrint(_contactless.toString());
            debugPrint(_pinBlockUnblock.toString());
            debugPrint("----------check-----------");

            symbol =
                state.userCardDetailsModel!.userCardDetails!.symbol.toString();
          }

          if (state.cardBlockUnblockModel?.status == 1) {
            CustomToast.showSuccess(
              context,
              t.successTitle, // ✅ localized
              state.cardBlockUnblockModel!.message!,
            );
            Navigator.pushNamedAndRemoveUntil(
                context, 'cardScreen', (route) => false);
          }

          if (state.cardReplaceModel?.status == 1) {
            CustomToast.showSuccess(
              context,
              t.successTitle, // ✅ localized
              state.cardReplaceModel!.message!,
            );
          }

          if (state.cardLimitDefaultTypeModel?.status == 1) {
            final cardLimitList =
                state.cardLimitDefaultTypeModel?.cardLimit ?? [];
            setState(() {
              _limits = List<CardLimit>.from(cardLimitList);
            });
          } else if (state.cardLimitDefaultTypeModel?.status == 0) {
            CustomToast.showError(
              context,
              t.sorryTitle, // ✅ localized
              state.cardLimitDefaultTypeModel!.message!,
            );
          }

          if (state.statusModel?.status == 1) {
            CustomToast.showSuccess(
              context,
              t.successTitle, // ✅ localized
              state.statusModel!.message!,
            );
          } else if (state.statusModel?.status == 0) {
            CustomToast.showError(
              context,
              t.sorryTitle, // ✅ localized
              state.statusModel!.message!,
            );
          }

          if (state.deleteCardLimitModel?.status == 1) {
            Navigator.pushNamedAndRemoveUntil(
                context, 'cardSettingsScreen', (route) => true);
          } else if (state.deleteCardLimitModel?.status == 0) {
            CustomToast.showError(
              context,
              t.sorryTitle, // ✅ localized
              state.deleteCardLimitModel!.message!,
            );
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
                    margin: const EdgeInsets.only(
                        left: 16, right: 16, top: 10, bottom: 60),
                    child: ListView(
                      children: [
                        appBarSection(context, state, t), // ✅ pass t
                        cardSection(context, state, t), // ✅ pass t
                        settingSection(context, state, t), // ✅ pass t
                        if (provider == "quicko")
                          defaultCardLimitsAdd(context, state), // ✅ pass t
                        if (provider == "quicko" && _limits.isNotEmpty)
                          defaultCardLimits(context, state), // ✅ pass t
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
      floatingActionButton: CustomFloatingActionButton(),
    );
  }

  Container appBarSection(
    BuildContext context,
    state,
    AppLocalizations t,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          DefaultBackButtonWidget(
            onTap: () {
              Navigator.pushNamedAndRemoveUntil(
                context,
                'debitCardScreen',
                (route) => false,
              );
            },
          ),
          DynText(
            t.cardSettingTitle, // ✅ localized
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

  Center cardSection(BuildContext context, state, AppLocalizations t) {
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
        errorBuilder:
            (BuildContext context, Object error, StackTrace? stackTrace) {
          debugPrint('Error loading image: $error');
          return const MainLogoWidget(height: 200);
        },
      ),
    );
  }

  Container settingSection(BuildContext context, state, AppLocalizations t) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (provider == "quicko")
            Expanded(
              child: GestureDetector(
                onTap: () {
                  CustomDialogWidget.showWarningDialog(
                    context: context,
                    title: t.changePinTitle,
                    // ✅
                    subTitle: t.changePinConfirm,
                    // ✅
                    btnOkText: t.yes,
                    // ✅
                    btnCancelText: t.cancel,
                    // ✅
                    btnOkOnPress: () {
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        'cardChangePinScreen',
                        (route) => false,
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
                    color: CustomColor.green.withValues(alpha:0.1),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.lock, color: CustomColor.green, size: 18),
                      const SizedBox(width: 8),
                      DynText(
                        t.changePin, // ✅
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
          if (provider == "quicko") const SizedBox(width: 5),
          Expanded(
            child: GestureDetector(
              onTap: () {
                CustomDialogWidget.showWarningDialog(
                  context: context,
                  title: t.blockCardTitle,
                  // ✅
                  subTitle: state.userCardDetailsModel!.userCardDetails!
                          .cardSetting!.blockCardMessage
                          ?.toString() ??
                      t.blockCardSubtitleFallback,
                  // ✅ fallback
                  btnOkText: t.block,
                  // ✅
                  btnCancelText: t.cancel,
                  // ✅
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
                      t.blockCard, // ✅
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

// ======= LOCALIZED defaultCardLimitsAdd + defaultCardLimits =======
// NOTE: using your existing `t` localization keys style (like t.scanTouchId).
// If some keys don't exist yet, add them in your l10n json/arb as shown below.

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
          child: Row(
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
                    backgroundColor: Colors.white,
                    builder: (context) {
                      return FractionallySizedBox(
                        heightFactor: 0.8,
                        child: CardLimitSheetWidget(
                          editType: "add",
                          trxType: "",
                          period: "",
                          currency: "",
                          maxAmount: "",
                          maxAttempts: "",
                          cardLimitId: "",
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
        ),
      ],
    );
  }

  Widget defaultCardLimits(BuildContext context, DashboardState state) {
    final t = AppLocalizations.of(context)!; // ✅ add this

    return Column(
      children: [
        const SizedBox(height: 12),

        // Render each limit as its own card
        ListView.builder(
          itemCount: _limits.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (ctx, i) {
            final l = _limits[i];

            return Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: CustomColor.black.withValues(alpha:0.1)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with Edit
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      DynText(
                        // was: 'Card Limit ${i + 1}'
                        '${t.cardLimitTitle} ${i + 1}',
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
                            backgroundColor: Colors.white,
                            builder: (context) {
                              return FractionallySizedBox(
                                heightFactor: 0.7,
                                child: CardLimitSheetWidget(
                                  editType: "edit",
                                  trxType: l.type ?? "",
                                  period: l.period ?? "",
                                  currency: l.currency ?? "",
                                  maxAmount: l.maxAmount ?? "",
                                  maxAttempts: l.maxAttempts ?? "",
                                  cardLimitId: l.limitId ?? "",
                                ),
                              );
                            },
                          );
                        },
                        child: Container(
                          alignment: Alignment.center,
                          height: 36,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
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

                  // Fields
                  TransactionTextRowWidget(
                    label: t.typeLabel, // was: 'Type'
                    value: (l.type?.isNotEmpty ?? false)
                        ? l.type!
                        : t.notSelectedYet, // was: 'Not selected yet'
                  ),
                  const SizedBox(height: 8),
                  TransactionTextRowWidget(
                    label: t.maxAmountLabel, // was: 'Max Amount'
                    value:
                        '${l.maxAmount ?? '-'} ${(l.currency ?? '-').toUpperCase()}',
                  ),
                  const SizedBox(height: 8),
                  TransactionTextRowWidget(
                    label: t.maxAttemptsLabel, // was: 'Max Attempts'
                    value: l.maxAttempts ?? '-',
                  ),
                  const SizedBox(height: 8),
                  TransactionTextRowWidget(
                    label: t.periodLabel, // was: 'Period'
                    value: (l.period?.isNotEmpty ?? false)
                        ? l.period!
                        : t.notSelectedYet,
                  ),
                  const SizedBox(height: 8),
                  TransactionTextRowWidget(
                    label: t.currencyLabel, // was: 'Currency'
                    value: (l.currency?.isNotEmpty ?? false)
                        ? l.currency!.toUpperCase()
                        : t.notSelectedYet,
                  ),

                  // Delete button
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: GestureDetector(
                      onTap: () {
                        CustomDialogWidget.showWarningDialog(
                          context: context,
                          title: t.cardLimitTitle,
                          // was: "Card Limit"
                          subTitle: t.deleteCardLimitConfirm,
                          // was: "Do you want to delete this card limit?"
                          btnOkText: t.yes,
                          // was: "Yes"
                          btnCancelText: t.no,
                          // was: "No"
                          btnOkOnPress: () {
                            _cardSettingBloc.add(
                              DeleteCardLimitTypeEvent(
                                  limitId: l.limitId ?? ''),
                            );
                          },
                          btnCancelOnPress: () {},
                        );
                      },
                      child: Container(
                        alignment: Alignment.center,
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(1000),
                          color: CustomColor.errorColor.withValues(alpha:0.1),
                        ),
                        child: DynText(
                          t.delete, // was: 'Delete'
                          style: GoogleFonts.inter(
                            color: CustomColor.errorColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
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
    final t = AppLocalizations.of(context)!; // ✅ localization

    return BlocListener(
      bloc: _cardSettingBloc,
      listener: (context, DashboardState state) {
        if (state.statusModel?.status == 0) {
          CustomToast.showError(
            context,
            t.sorryTitle, // ✅ localized
            state.statusModel!.message!,
          );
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
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: CustomImageWidget(
                            imagePath: StaticAssets.xClose,
                            imageType: 'svg',
                            height: 24,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: DynText(
                            t.limitsTitle, // ✅ localized
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              color: CustomColor.black,
                            ),
                          ),
                        ),
                        const SizedBox(width: 40),
                      ],
                    ),
                    const SizedBox(height: 20),

                    /// POS Daily Limit
                    InputTextCustom(
                      controller: _dailyLimitAmountController,
                      hint: t.dailyLimitHint, // ✅ localized
                      label: t.posDailyLimitLabel, // ✅ localized
                      isEmail: false,
                      isPassword: false,
                      onChanged: () {},
                    ),

                    /// Contactless Limit
                    InputTextCustom(
                      controller: _contactlassLimitAmountController,
                      hint: t.contactlessLimitHint, // ✅ localized
                      label: t.contactlessLimitLabel, // ✅ localized
                      isEmail: false,
                      isPassword: false,
                      onChanged: () {},
                    ),

                    const SizedBox(height: 10),

                    PrimaryButtonWidget(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          UserDataManager().cardDailyLimitSave(
                              _dailyLimitAmountController.text);
                          UserDataManager().cardContactlessLimitSave(
                              _contactlassLimitAmountController.text);

                          _cardSettingBloc.add(CardSettingsEvent());
                        }
                      },
                      buttonText: t.continueText, // ✅ localized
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
          CustomToast.showError(
            context,
            t.sorryTitle, // ✅ localized
            state.statusModel!.message!,
          );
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
                            onTap: () => Navigator.pop(context),
                            child: CustomImageWidget(
                              imagePath: StaticAssets.xClose,
                              imageType: 'svg',
                              height: 24,
                            ),
                          ),
                        ),
                        Container(
                          alignment: Alignment.center,
                          child: GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: DynText(
                              t.limitsTitle, // ✅ localized
                              style: GoogleFonts.inter(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                                color: CustomColor.black,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 45),
                      ],
                    ),
                    const SizedBox(height: 20),
                    InputTextCustom(
                      controller: _contactlassLimitAmountController,
                      hint: t.contactlessLimitHint, // ✅ localized
                      label: t.contactlessLimitLabel, // ✅ localized
                      isEmail: false,
                      isPassword: false,
                      onChanged: () {},
                    ),
                    const SizedBox(height: 10),
                    PrimaryButtonWidget(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          UserDataManager().cardDailyLimitSave("");
                          UserDataManager().cardContactlessLimitSave(
                              _contactlassLimitAmountController.text);

                          _cardSettingBloc.add(CardSettingsEvent());
                        }
                      },
                      buttonText: t.continueText, // ✅ localized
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

