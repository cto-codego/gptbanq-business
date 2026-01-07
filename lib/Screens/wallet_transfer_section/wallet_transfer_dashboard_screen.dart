import 'dart:async';
import 'package:gptbanqbusiness/Screens/wallet_transfer_section/bloc/wallet_transfer_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Config/locale_cubit.dart';
import '../../Models/wallet_transfer/wallet_transfer_iban_list_model.dart';
import '../../keys/User.dart';
import '../../translation/dyn_text.dart';
import '../../translation/dynamic_translator.dart';
import '../../widgets/custom_keyboard.dart';
import '../../widgets/custom_loading/cutom_progress_bar.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/assets.dart';
import '../../utils/custom_style.dart';
import '../../utils/input_fields/custom_color.dart';
import '../../widgets/buttons/primary_button_widget.dart';
import '../../widgets/custom_image_widget.dart';
import '../../widgets/input_fields/exchange_input_field_widget.dart';
import '../../widgets/toast/custom_toast.dart';

class WalletTransferDashboardScreen extends StatefulWidget {
  const WalletTransferDashboardScreen({super.key});

  @override
  State<WalletTransferDashboardScreen> createState() =>
      _WalletTransferDashboardScreenState();
}

class _WalletTransferDashboardScreenState
    extends State<WalletTransferDashboardScreen>
    with SingleTickerProviderStateMixin {
  final WalletTransferBloc _walletTransferBloc = WalletTransferBloc();
  bool active = true;

  String convertLabel = "";
  String senderIbanId = "";
  String senderIbanLabel = "";
  String senderIbanBalance = "";
  String senderIbanCurrency = "";

  late TargetPlatform? platform;

  final TextEditingController _receiverCurrencyController =
      TextEditingController();
  final TextEditingController receiverIbanId = TextEditingController();

  final TextEditingController receiverCurrencySymbolController =
      TextEditingController();
  final TextEditingController receiverBalanceCheckController =
      TextEditingController();

  String message = "";
  double fromIbanBalance = 0.00;
  double toIbanBalance = 0.00;

  final FocusNode _receiverAmountFocusNode = FocusNode();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _receiverAmountController =
      TextEditingController();

  Future<void> _onRefresh() async {
    debugPrint('_onRefresh');
  }

  @override
  void initState() {
    super.initState();
    User.Screen = 'wallet transfer screen';

    _walletTransferBloc.add(WalletTransferIbanListEvent(ibanId: User.ibanId));
    _receiverAmountFocusNode.addListener(() {
      if (_receiverAmountFocusNode.hasFocus) {
        debugPrint('Receiver amount field is focused');
      } else {
        debugPrint('Receiver amount field lost focus');
      }
    });
  }

  @override
  void dispose() {
    _receiverAmountFocusNode.dispose();
    super.dispose();
  }

  void checkBalanceFn({
    required String senderIbanBalance,
    required String receiverIbanBalance,
  }) {
    final t = AppLocalizations.of(context)!;
    try {
      final senderAmount =
          double.parse(senderIbanBalance.replaceAll(RegExp(r'[^0-9.]'), ''));
      final receiverAmount =
          double.parse(receiverIbanBalance.replaceAll(RegExp(r'[^0-9.]'), ''));

      setState(() {
        fromIbanBalance = senderAmount;
        toIbanBalance = receiverAmount;
        message = fromIbanBalance < toIbanBalance
            ? t.maxTransferMessage(
                fromIbanBalance.toStringAsFixed(2), senderIbanCurrency)
            : "";
      });
    } catch (e) {
      setState(() {
        message = t.balanceCheckError; // "Error checking balances"
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      body: BlocListener<WalletTransferBloc, WalletTransferState>(
        bloc: _walletTransferBloc,
        listener: (context, state) async {
          if (state.walletTransferIbanListModel?.status == 1) {
            senderIbanId =
                state.walletTransferIbanListModel!.senderIban!.first.ibanId!;
            senderIbanLabel =
                state.walletTransferIbanListModel!.senderIban!.first.label!;
            senderIbanBalance =
                state.walletTransferIbanListModel!.senderIban!.first.balance!;
            senderIbanCurrency =
                state.walletTransferIbanListModel!.senderIban!.first.currency!;
            fromIbanBalance = double.parse(
              state.walletTransferIbanListModel!.senderIban!.first.balance!,
            );
          }

          if (state.statusModel?.status == 1) {
            CustomToast.showSuccess(
                context, t.successTitle, state.statusModel!.message!);
            Navigator.pushNamedAndRemoveUntil(
                context, 'dashboard', (route) => false);
          } else if (state.statusModel?.status == 0) {
            CustomToast.showError(
                context, t.sorryTitle, state.statusModel!.message!);
          }
        },
        child: BlocBuilder<WalletTransferBloc, WalletTransferState>(
          bloc: _walletTransferBloc,
          builder: (context, state) {
            return SafeArea(
              child: ProgressHUD(
                inAsyncCall: state.isloading,
                child: RefreshIndicator(
                  onRefresh: _onRefresh,
                  child: Container(
                    padding: const EdgeInsets.only(top: 16),
                    child: Column(
                      children: [
                        _appBarTextSectionWidget(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 16),
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            children: [
                              if (senderIbanLabel.isNotEmpty)
                                Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 12, horizontal: 16),
                                  decoration: BoxDecoration(
                                    color: CustomColor
                                        .transactionFromContainerColor,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: CustomColor
                                          .dashboardProfileBorderColor,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          DynText(
                                            t.transferFrom, // "Transfer from"
                                            style: GoogleFonts.inter(
                                              color: CustomColor.black,
                                              fontWeight: FontWeight.w500,
                                              fontSize: 15,
                                            ),
                                          ),
                                          DynText(
                                            senderIbanLabel,
                                            style: GoogleFonts.inter(
                                              color: CustomColor
                                                  .touchIdSubtitleTextColor,
                                              fontWeight: FontWeight.w500,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              if (state.walletTransferIbanListModel!
                                  .receiverIban!.isNotEmpty)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    DynText(
                                      t.transferTo, // "Transfer to"
                                      style: GoogleFonts.inter(
                                        color: CustomColor.black,
                                        fontWeight: FontWeight.w500,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    if (state.walletTransferIbanListModel!
                                        .receiverIban!.isNotEmpty)
                                      Container(
                                        padding: const EdgeInsets.only(
                                          left: 16,
                                          top: 8,
                                          right: 0,
                                          bottom: 20,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          border: Border.all(
                                            color: CustomColor.primaryColor,
                                            width: 0.5,
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            CustomCurrencySelector(
                                              ibanController: receiverIbanId,
                                              currencySymbol:
                                                  receiverCurrencySymbolController,
                                              balanceController:
                                                  receiverBalanceCheckController,
                                              onChanged: (value,
                                                  receiveIbanId,
                                                  receiverCurrencyBalance,
                                                  receiverCurrencySymbol) {
                                                setState(() {
                                                  receiverIbanId.text =
                                                      receiveIbanId;
                                                  _receiverCurrencyController
                                                      .text = value;
                                                  receiverBalanceCheckController
                                                          .text =
                                                      receiverCurrencyBalance;
                                                  receiverCurrencySymbolController
                                                          .text =
                                                      receiverCurrencySymbol;
                                                });

                                                _amountController.clear();
                                                _receiverAmountController
                                                    .clear();
                                              },
                                              currencyList: state
                                                  .walletTransferIbanListModel!
                                                  .receiverIban!,
                                              controller:
                                                  _receiverCurrencyController,
                                              amountController:
                                                  _receiverAmountController,
                                              initialCurrency: state
                                                  .walletTransferIbanListModel!
                                                  .receiverIban!
                                                  .first
                                                  .currency!,
                                              focusNode:
                                                  _receiverAmountFocusNode,
                                              textInputField:
                                                  ExchangeInputFieldWidget(
                                                controller:
                                                    _receiverAmountController,
                                                hint: '',
                                                autofocus: true,
                                                focusNode:
                                                    _receiverAmountFocusNode,
                                                readOnly: false,
                                                isEmail: false,
                                                isPassword: false,
                                                keyboardType:
                                                    TextInputType.none,
                                                suffixText:
                                                    receiverCurrencySymbolController
                                                        .text,
                                                onChanged: (v) {
                                                  checkBalanceFn(
                                                    senderIbanBalance:
                                                        fromIbanBalance
                                                            .toString(),
                                                    receiverIbanBalance:
                                                        _receiverAmountController
                                                            .text,
                                                  );

                                                  if (_receiverAmountController
                                                      .text.isNotEmpty) {
                                                    setState(() {
                                                      toIbanBalance =
                                                          double.parse(
                                                        _receiverAmountController
                                                            .text,
                                                      );
                                                    });
                                                  }
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              if (message.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: DynText(
                                    message,
                                    style: GoogleFonts.inter(
                                      color: CustomColor.errorColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(
                              left: 16, right: 16, top: 10),
                          child: PrimaryButtonWidget(
                            onPressed: _receiverAmountController
                                        .text.isNotEmpty &&
                                    fromIbanBalance >= toIbanBalance
                                ? () {
                                    active = false;
                                    final senderAmount =
                                        double.tryParse(senderIbanBalance) ?? 0;
                                    final receiverAmount = double.tryParse(
                                            _receiverAmountController.text) ??
                                        0;
                                    if (senderAmount >= receiverAmount &&
                                        receiverAmount != 0) {
                                      _walletTransferBloc
                                          .add(WalletTransferMoveEvent(
                                        senderIbanId: senderIbanId,
                                        receiverIbanId: receiverIbanId.text,
                                        amount: _receiverAmountController.text,
                                      ));
                                    } else {
                                      CustomToast.showError(context,
                                          t.sorryTitle, t.insufficientBalance);
                                    }
                                  }
                                : null,
                            apiBackgroundColor: CustomColor.primaryColor,
                            disabledColor:
                                CustomColor.primaryColor.withValues(alpha:0.3),
                            buttonText: t.confirmTransferButton,
                          ),
                        ),
                        Expanded(
                          child: Container(
                            color: const Color(0xffF7F9FD),
                            child: KeyPad2(
                              pinController: _receiverAmountController,
                              onChange: (String pin) {
                                setState(() {
                                  _receiverAmountController.text = pin;
                                });
                              },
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
    );
  }

  Widget _appBarTextSectionWidget() {
    final t = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.only(top: 10, bottom: 16),
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkWell(
            onTap: () {
              Navigator.pushNamedAndRemoveUntil(
                  context, 'dashboard', (route) => false);
            },
            child: CustomImageWidget(
              imagePath: StaticAssets.arrowNarrowLeft,
              height: 24,
            ),
          ),
          Container(
            alignment: Alignment.center,
            child: DynText(
              t.walletTransferTitle, // "Wallet Transfer"
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w500,
                fontSize: 18,
                color: CustomColor.black,
              ),
            ),
          ),
          const SizedBox(width: 24, height: 24),
        ],
      ),
    );
  }
}

class Currency {
  final String flag;
  final String currency;

  Currency({required this.flag, required this.currency});

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! Currency) return false;
    return flag == other.flag && currency == other.currency;
  }

  @override
  int get hashCode => flag.hashCode ^ currency.hashCode;
}

class CustomCurrencySelector extends StatefulWidget {
  final List<ErIban> currencyList;
  final TextEditingController? controller;
  final TextEditingController? ibanController;
  final TextEditingController? balanceController;
  final TextEditingController? currencySymbol;
  final TextEditingController? amountController;
  final FocusNode? focusNode;
  final Function(String, String, String, String)? onChanged;
  final Widget? textInputField;
  final String initialCurrency;

  const CustomCurrencySelector({
    super.key,
    required this.currencyList,
    this.controller,
    required this.ibanController,
    required this.balanceController,
    this.amountController,
    required this.onChanged,
    this.focusNode,
    required this.initialCurrency,
    this.textInputField,
    this.currencySymbol,
  });

  @override
  _CustomCurrencySelectorState createState() => _CustomCurrencySelectorState();
}

class _CustomCurrencySelectorState extends State<CustomCurrencySelector> {
  late ErIban selectedCurrency;
  late String currencyIbanId;

  @override
  void initState() {
    super.initState();

    if (widget.currencyList.isNotEmpty) {
      if (widget.initialCurrency.isNotEmpty) {
        selectedCurrency = widget.currencyList.firstWhere(
          (currency) => currency.label == widget.initialCurrency,
          orElse: () => widget.currencyList.first,
        );
      } else {
        selectedCurrency = widget.currencyList.first;
      }

      currencyIbanId = selectedCurrency.ibanId!;
      widget.ibanController!.text = currencyIbanId;
      widget.balanceController!.text = selectedCurrency.balance!;
      widget.currencySymbol!.text = selectedCurrency.currency!;

      if (widget.controller != null) {
        widget.controller?.text = selectedCurrency.currency!;
        widget.ibanController!.text = currencyIbanId;
        widget.balanceController!.text = selectedCurrency.balance!;
        widget.currencySymbol!.text = selectedCurrency.currency!;
      }
    } else {
      // Fallback placeholder (shouldn't happen in normal flow)
      selectedCurrency = ErIban(currency: "CUR", label: "Currency");
      currencyIbanId = selectedCurrency.ibanId ?? '';
      if (widget.controller != null) {
        widget.controller?.text = selectedCurrency.currency ?? 'CUR';
        widget.ibanController?.text = currencyIbanId;
        widget.balanceController?.text = selectedCurrency.balance ?? '0.00';
        widget.currencySymbol?.text = selectedCurrency.currency ?? 'CUR';
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return InkWell(
      onTap: () =>
          _showCurrencyPicker(context, widget.onChanged, currencyIbanId),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
        ),
        padding: const EdgeInsets.only(top: 15, left: 5, right: 5, bottom: 5),
        margin: const EdgeInsets.only(right: 5),
        child: Row(
          children: [
            Flexible(
              flex: 3,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        height: 25,
                        width: 25,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          image: DecorationImage(
                            image: NetworkImage(selectedCurrency.image!),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          RegExp(r'^[^\(]+')
                                  .stringMatch(selectedCurrency.label!) ??
                              '',
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: CustomColor.black,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: CustomColor.black,
                        size: 24,
                      ),
                    ],
                  ),
                  Container(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(top: 5),
                    child: DynText(
                      // "Balance: {amount} {currency}"
                      t.balanceWithCurrency(
                        selectedCurrency.balance ?? '0.00',
                        selectedCurrency.currency ?? '',
                      ),
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w500,
                        fontSize: 10,
                        color: CustomColor.black.withValues(alpha:0.6),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              flex: 4,
              child: widget.textInputField!,
            ),
          ],
        ),
      ),
    );
  }

  void _showCurrencyPicker(
    BuildContext context,
    Function(String, String, String, String)? onChanged,
    String currencyId,
  ) {
    final t = AppLocalizations.of(context)!;

    showModalBottomSheet(useSafeArea: true,
      context: context,
      backgroundColor: CustomColor.whiteColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      isScrollControlled: true,
      builder: (context) {
        String searchQuery = '';

        // ✅ dynamic translated cached strings for this sheet
        String titleTr = 'Select Currency';
        String searchHintTr = 'Search Currency';
        String? lastLocaleTag;
        bool loading = false;

        Future<void> loadSheetTexts(StateSetter setSheetState) async {
          final localeTag = context.read<LocaleCubit>().state.toLanguageTag();
          if (loading || lastLocaleTag == localeTag) return;

          loading = true;
          lastLocaleTag = localeTag;

          try {
            final translator = context.read<DynamicTranslator>();
            await translator.predownloadTargetModel(localeTag);

            final t1 = await translator.translateTo(
              'Select Currency',
              localeTag,
              detectSource: false,
              sourceBcp47: 'en',
            );
            final t2 = await translator.translateTo(
              'Search Currency',
              localeTag,
              detectSource: false,
              sourceBcp47: 'en',
            );

            setSheetState(() {
              titleTr = t1;
              searchHintTr = t2;
            });
          } catch (_) {
            // keep defaults
          } finally {
            loading = false;
          }
        }

        return StatefulBuilder(
          builder: (context, setState) {
            loadSheetTexts(setState);

            final filteredCurrencies = widget.currencyList
                .where((currency) => currency.label!
                    .toLowerCase()
                    .contains(searchQuery.toLowerCase()))
                .toList();

            return Container(
              padding: const EdgeInsets.all(16),
              height: MediaQuery.of(context).size.height * 0.8,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                      DynText(
                        t.selectCurrencyTitle, // "Select Currency"
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                          color: CustomColor.black,
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: searchHintTr,
                      // "Search Currency"
                      hintStyle: CustomStyle.loginInputTextHintStyle,
                      filled: true,
                      fillColor: CustomColor.primaryInputHintColor,
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: CustomColor.primaryInputHintBorderColor,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: CustomColor.primaryInputHintBorderColor,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      suffixIcon: Padding(
                        padding: const EdgeInsets.all(14.0),
                        child: CustomImageWidget(
                          imagePath: StaticAssets.searchMd,
                          imageType: 'svg',
                          height: 18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView.builder(
                      itemCount: filteredCurrencies.length,
                      itemBuilder: (context, index) {
                        final currency = filteredCurrencies[index];
                        return InkWell(
                          onTap: () {
                            setState(() {
                              selectedCurrency = currency;
                              currencyId = currency.ibanId!;
                            });

                            if (onChanged != null) {
                              onChanged(
                                currency.label!,
                                currency.ibanId!,
                                currency.balance!,
                                currency.currency!,
                              );
                            }

                            if (widget.controller != null) {
                              widget.controller?.text = currency.label!;
                              widget.ibanController?.text = currency.ibanId!;
                              widget.balanceController?.text =
                                  currency.balance!;
                              widget.currencySymbol?.text = currency.currency!;
                            }
                            Navigator.pop(context);
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              children: [
                                Container(
                                  height: 30,
                                  width: 30,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    image: DecorationImage(
                                      image: NetworkImage(currency.image!),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    currency.label!,
                                    style: GoogleFonts.inter(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 14,
                                      color: CustomColor.black,
                                    ),
                                  ),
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
            );
          },
        );
      },
    );
  }
}
