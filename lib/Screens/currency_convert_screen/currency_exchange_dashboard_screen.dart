import 'dart:async';
import 'dart:io';

import 'package:gptbanqbusiness/Models/convert/convert_currency_list_model.dart';
import 'package:gptbanqbusiness/Screens/currency_convert_screen/bloc/converter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Config/locale_cubit.dart';
import '../../keys/User.dart';
import '../../translation/dyn_text.dart';
import '../../translation/dynamic_translator.dart';
import '../../utils/assets.dart';
import '../../utils/custom_style.dart';
import '../../utils/input_fields/custom_color.dart';
import '../../widgets/buttons/primary_button_widget.dart';
import '../../widgets/custom_image_widget.dart';
import '../../widgets/custom_keyboard.dart';
import '../../widgets/custom_loading/cutom_progress_bar.dart';
import '../../widgets/input_fields/exchange_input_field_widget.dart';
import '../../widgets/toast/custom_dialog_widget.dart';
import '../../widgets/toast/custom_toast.dart';
import 'package:gptbanqbusiness/l10n/app_localizations.dart'; // ✅ i18n

class CurrencyExchangeDashboardScreen extends StatefulWidget {
  final String buyCurrency;

  const CurrencyExchangeDashboardScreen({
    super.key,
    required this.buyCurrency,
  });

  @override
  State<CurrencyExchangeDashboardScreen> createState() =>
      _CurrencyExchangeDashboardScreenState();
}

class _CurrencyExchangeDashboardScreenState
    extends State<CurrencyExchangeDashboardScreen>
    with SingleTickerProviderStateMixin {
  final ConverterBloc _converterBloc = ConverterBloc();
  bool active = true;
  bool callCurrencyList = true;
  final _formKey = GlobalKey<FormState>();

  String convertRate = "0.00";
  String convertLabel = "";

  late TargetPlatform? platform;

  final TextEditingController _fromCurrencyController = TextEditingController();
  final TextEditingController _toCurrencyController = TextEditingController();
  final TextEditingController sellCurrencyIbanId = TextEditingController();
  final TextEditingController buyCurrencyIbanId = TextEditingController();
  final TextEditingController sellCurrencySymbolController =
      TextEditingController();
  final TextEditingController buyCurrencySymbolController =
      TextEditingController();
  final TextEditingController sellBalanceCheckController =
      TextEditingController();
  final TextEditingController buyBalanceCheckController =
      TextEditingController();

  String message = "";
  double sellUserBalance1 = 0.00;
  double convertBalance = 0.00;
  bool _isTimerRunning = false;

  final FocusNode _amountFocusNode = FocusNode();
  final FocusNode _convertedAmountFocusNode = FocusNode();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _convertedAmountController =
      TextEditingController();

  Timer? _updateRateTimer;

  Future<void> _onRefresh() async {
    debugPrint('_onRefresh');
  }

  @override
  void initState() {
    super.initState();
    User.Screen = 'converter screen';

    debugPrint(widget.buyCurrency);
    if (callCurrencyList == true) {
      _converterBloc
          .add(ConvertCurrencyListEvent(buyCurrency: widget.buyCurrency));
    }

    if (Platform.isAndroid) {
      platform = TargetPlatform.android;
    } else {
      platform = TargetPlatform.iOS;
    }

    _amountFocusNode.addListener(_focusListener);
    _convertedAmountFocusNode.addListener(_focusListener);

    _startUpdateRateTimer();
  }

  void _focusListener() {
    setState(() {});
  }

  @override
  void dispose() {
    _amountFocusNode.removeListener(_focusListener);
    _convertedAmountFocusNode.removeListener(_focusListener);
    _amountController.dispose();
    _convertedAmountController.dispose();
    _amountFocusNode.dispose();
    _convertedAmountFocusNode.dispose();
    _stopUpdateRateTimer();
    super.dispose();
  }

  void _startUpdateRateTimer() {
    if (_isTimerRunning) return;

    _updateRateTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (sellCurrencyIbanId.text.isNotEmpty &&
          buyCurrencyIbanId.text.isNotEmpty) {
        updateCurrencyRate();
      }
    });

    _isTimerRunning = true;
  }

  void _stopUpdateRateTimer() {
    if (_updateRateTimer != null) {
      _updateRateTimer!.cancel();
      _updateRateTimer = null;
      _isTimerRunning = false;
    }
  }

  void updateCurrencyRate() {
    _converterBloc.add(CurrencyRateNoLoadingEvent(
      sellCurrency: sellCurrencyIbanId.text,
      buyCurrency: buyCurrencyIbanId.text,
    ));
  }

  void _onAmountChanged(String value, String conversionRate) {
    final double amount = double.tryParse(value) ?? 0.0;
    final double rate = double.tryParse(conversionRate) ?? 1.0;
    final double convertedAmount = amount * rate;

    _convertedAmountController.text = convertedAmount.toStringAsFixed(2);

    if (value.isNotEmpty) {
      checkBalanceFn(
        sellUserBalance:
            sellBalanceCheckController.text.replaceAll(RegExp(r'[^0-9.]'), ''),
        amountConvertBalance:
            _amountController.text.replaceAll(RegExp(r'[^0-9.]'), ''),
      );
    }
  }

  void _onConvertedAmountChanged(String value, String conversionRate) {
    final double convertedAmount = double.tryParse(value) ?? 0.0;
    final double rate = double.tryParse(conversionRate) ?? 1.0;
    final double amount = convertedAmount / rate;

    _amountController.text = amount.toStringAsFixed(2);

    if (_amountController.text.isNotEmpty) {
      debugPrint(
          "check--------- ${sellBalanceCheckController.text} > amount ${_amountController.text}");
      checkBalanceFn(
        sellUserBalance:
            sellBalanceCheckController.text.replaceAll(RegExp(r'[^0-9.]'), ''),
        amountConvertBalance:
            _amountController.text.replaceAll(RegExp(r'[^0-9.]'), ''),
      );
    }
  }

  void checkBalanceFn({
    required String sellUserBalance,
    required String amountConvertBalance,
  }) {
    final t = AppLocalizations.of(context)!; // ✅ i18n here (State has context)

    sellUserBalance = sellUserBalance.replaceAll(RegExp(r'[^0-9.]'), '');
    amountConvertBalance =
        amountConvertBalance.replaceAll(RegExp(r'[^0-9.]'), '');

    sellUserBalance1 = double.parse(sellUserBalance);
    convertBalance = double.parse(amountConvertBalance);

    if (sellUserBalance1 < convertBalance) {
      message = t.convertMaxNotice(sellBalanceCheckController.text);
    } else {
      message = "";
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!; // ✅

    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      body: BlocListener(
        bloc: _converterBloc,
        listener: (context, ConverterState state) async {
          final t = AppLocalizations.of(context)!; // ✅

          if (state.statusModel?.status == 0) {
            CustomDialogWidget.showErrorDialog(
              context: context,
              title: t.sorryTitle, // "Sorry"
              subTitle: state.statusModel!.message!,
              btnOkText: t.okButton, // "Ok"
            );
          }

          if (callCurrencyList == true) {
            if (state.convertCurrencyListModel!.status == 1) {
              convertRate = state.convertCurrencyListModel!.rate!;
              convertLabel = state.convertCurrencyListModel!.rateLabel!;
              callCurrencyList = false;
            }
          }

          if (state.currencyRateModel!.status == 1) {
            convertRate = state.currencyRateModel!.rate!;
            convertLabel = state.currencyRateModel!.rateLabel!;
            message = "";
            if (_amountController.text.isNotEmpty) {
              _onAmountChanged(_amountController.text, convertRate);
            }
          } else if (state.currencyRateModel!.status == 0) {
            message = state.currencyRateModel!.message!;
          }

          if (state.convertCurrencyListModel?.status == 0) {
            message = state.convertCurrencyListModel!.message!;
          }

          if (state.convertConfirmModel?.status == 1) {
            CustomToast.showSuccess(
                context, t.heyTitle, state.convertConfirmModel!.message!);
            active = true;
            Navigator.pushNamedAndRemoveUntil(
                context, 'dashboard', (route) => false);
          } else if (state.convertConfirmModel?.status == 0) {
            CustomToast.showError(
                context, t.sorryTitle, state.convertConfirmModel!.message!);
            active = true;
          }
        },
        child: BlocBuilder(
          bloc: _converterBloc,
          builder: (context, ConverterState state) {
            return SafeArea(
              child: ProgressHUD(
                inAsyncCall: state.isLoading,
                child: RefreshIndicator(
                  onRefresh: _onRefresh,
                  child: Container(
                    padding: const EdgeInsets.only(top: 16),
                    child: Column(
                      children: [
                        _appBarTextSectionWidget(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 40),
                          child: Row(
                            children: [
                              const CustomImageWidget(
                                imagePath: StaticAssets.rateIcon,
                                imageType: 'svg',
                                height: 10,
                                width: 10,
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                child: Text(
                                  convertLabel,
                                  style: GoogleFonts.inter(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 12,
                                      color: CustomColor.black),
                                ),
                              )
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 16),
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            children: [
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  Column(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.only(
                                            left: 16,
                                            top: 8,
                                            right: 0,
                                            bottom: 20),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          border: Border.all(
                                              color: CustomColor.primaryColor,
                                              width: 0.5),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            if (state.convertCurrencyListModel!
                                                .sellCurrency!.isNotEmpty)
                                              CustomCurrencySelector(
                                                ibanController:
                                                    sellCurrencyIbanId,
                                                balanceController:
                                                    sellBalanceCheckController,
                                                currencySymbol:
                                                    sellCurrencySymbolController,
                                                onChanged: (value,
                                                    sellIbanId,
                                                    sellCurrencyBalance,
                                                    sellCurrencySymbol) {
                                                  _fromCurrencyController.text =
                                                      value;
                                                  sellCurrencyIbanId.text =
                                                      sellIbanId;
                                                  sellBalanceCheckController
                                                          .text =
                                                      sellCurrencyBalance;
                                                  sellCurrencySymbolController
                                                          .text =
                                                      sellCurrencySymbol;

                                                  _converterBloc
                                                      .add(CurrencyRateEvent(
                                                    sellCurrency:
                                                        sellCurrencyIbanId.text,
                                                    buyCurrency:
                                                        buyCurrencyIbanId.text,
                                                  ));

                                                  _amountController.clear();
                                                  _convertedAmountController
                                                      .clear();
                                                },
                                                currencyList: state
                                                    .convertCurrencyListModel!
                                                    .sellcurrencyList!,
                                                controller:
                                                    _fromCurrencyController,
                                                amountController:
                                                    _amountController,
                                                initialCurrency: state
                                                    .convertCurrencyListModel!
                                                    .sellCurrency!,
                                                focusNode: _amountFocusNode,
                                                textInputField:
                                                    ExchangeInputFieldWidget(
                                                        controller:
                                                            _amountController,
                                                        hint: '',
                                                        autofocus: true,
                                                        focusNode:
                                                            _amountFocusNode,
                                                        readOnly: false,
                                                        isEmail: false,
                                                        isPassword: false,
                                                        keyboardType:
                                                            TextInputType.none,
                                                        suffixText:
                                                            sellCurrencySymbolController
                                                                .text,
                                                        onChanged: (v) {
                                                          _onAmountChanged(
                                                              v,
                                                              state
                                                                  .convertCurrencyListModel!
                                                                  .rate!);
                                                        }),
                                              ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Container(
                                        padding: const EdgeInsets.only(
                                            left: 16,
                                            top: 8,
                                            right: 0,
                                            bottom: 20),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          border: Border.all(
                                              color: CustomColor.primaryColor,
                                              width: 0.5),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            if (state.convertCurrencyListModel!
                                                .buyCurrency!.isNotEmpty)
                                              CustomCurrencySelector(
                                                ibanController:
                                                    buyCurrencyIbanId,
                                                currencySymbol:
                                                    buyCurrencySymbolController,
                                                balanceController:
                                                    buyBalanceCheckController,
                                                onChanged: (value,
                                                    buyIbanId,
                                                    buyCurrencyBalance,
                                                    buyCurrencySymbol) {
                                                  buyCurrencyIbanId.text =
                                                      buyIbanId;
                                                  _toCurrencyController.text =
                                                      value;
                                                  buyBalanceCheckController
                                                          .text ==
                                                      buyCurrencyBalance;
                                                  buyCurrencySymbolController
                                                      .text = buyCurrencySymbol;

                                                  _converterBloc
                                                      .add(CurrencyRateEvent(
                                                    sellCurrency:
                                                        sellCurrencyIbanId.text,
                                                    buyCurrency:
                                                        buyCurrencyIbanId.text,
                                                  ));

                                                  _amountController.clear();
                                                  _convertedAmountController
                                                      .clear();
                                                },
                                                currencyList: state
                                                    .convertCurrencyListModel!
                                                    .buycurrencyList!,
                                                controller:
                                                    _toCurrencyController,
                                                amountController:
                                                    _convertedAmountController,
                                                initialCurrency: state
                                                    .convertCurrencyListModel!
                                                    .buyCurrency!,
                                                focusNode:
                                                    _convertedAmountFocusNode,
                                                textInputField:
                                                    ExchangeInputFieldWidget(
                                                        controller:
                                                            _convertedAmountController,
                                                        hint: '',
                                                        autofocus: true,
                                                        focusNode:
                                                            _convertedAmountFocusNode,
                                                        readOnly: false,
                                                        isEmail: false,
                                                        isPassword: false,
                                                        keyboardType:
                                                            TextInputType.none,
                                                        suffixText:
                                                            buyCurrencySymbolController
                                                                .text,
                                                        onChanged: (v) {
                                                          _onConvertedAmountChanged(
                                                              v,
                                                              state
                                                                  .convertCurrencyListModel!
                                                                  .rate!);
                                                        }),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: CustomColor.whiteColor,
                                      border: Border.all(
                                        color: CustomColor.primaryColor,
                                      ),
                                    ),
                                    padding: const EdgeInsets.all(8),
                                    child: Icon(
                                      Icons.arrow_downward_rounded,
                                      color: CustomColor.primaryColor,
                                      size: 24,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(
                              left: 16, right: 16, top: 10),
                          child: PrimaryButtonWidget(
                            onPressed: active &&
                                    _fromCurrencyController.text !=
                                        _toCurrencyController.text &&
                                    sellUserBalance1 >= convertBalance
                                ? () {
                                    active = false;
                                    _converterBloc
                                        .add(CurrencyConvertConfirmEvent(
                                      buyCurrencyId: buyCurrencyIbanId.text,
                                      sellCurrencyId: sellCurrencyIbanId.text,
                                      amount: _convertedAmountController.text,
                                    ));
                                  }
                                : null,
                            apiBackgroundColor: message.isNotEmpty
                                ? CustomColor.errorColor
                                : CustomColor.primaryColor,
                            disabledColor: message.isNotEmpty
                                ? CustomColor.errorColor
                                : CustomColor.primaryColor.withValues(alpha:0.3),
                            buttonText: message.isNotEmpty
                                ? message
                                : t.convertToButton(
                                    _toCurrencyController.text,
                                    _convertedAmountController.text,
                                  ),
                          ),
                        ),
                        if (_amountFocusNode.hasFocus)
                          Expanded(
                            child: Container(
                              color: const Color(0xffF7F9FD),
                              child: KeyPad2(
                                pinController: _amountController,
                                onChange: (String pin) {
                                  setState(() {
                                    _amountController.text = pin;
                                    _onAmountChanged(
                                        _amountController.text, convertRate);
                                  });
                                },
                              ),
                            ),
                          ),
                        if (_convertedAmountFocusNode.hasFocus)
                          Expanded(
                            child: Container(
                              color: const Color(0xffF7F9FD),
                              child: KeyPad2(
                                pinController: _convertedAmountController,
                                onChange: (String pin) {
                                  setState(() {
                                    _convertedAmountController.text = pin;
                                    _onConvertedAmountChanged(
                                        _convertedAmountController.text,
                                        convertRate);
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

  Container _appBarTextSectionWidget() {
    final t = AppLocalizations.of(context)!; // ✅
    return Container(
      padding: const EdgeInsets.only(top: 10, bottom: 16),
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkWell(
            onTap: () {
              _stopUpdateRateTimer();
              Navigator.pushNamedAndRemoveUntil(
                  context, 'dashboard', (route) => false);
            },
            child: const CustomImageWidget(
              imagePath: StaticAssets.arrowNarrowLeft,
              height: 24,
            ),
          ),
          Container(
            alignment: Alignment.center,
            child: DynText(
              t.exchangeTitle, // "Exchange"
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
  final List<CurrencyList> currencyList;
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
  late CurrencyList selectedCurrency;
  late String currencyIbanId;

  @override
  void initState() {
    super.initState();

    if (widget.currencyList.isNotEmpty) {
      if (widget.initialCurrency.isNotEmpty) {
        selectedCurrency = widget.currencyList.firstWhere(
          (currency) => currency.currency == widget.initialCurrency,
          orElse: () => widget.currencyList.first,
        );
      } else {
        selectedCurrency = widget.currencyList.first;
      }

      currencyIbanId = selectedCurrency.ibanId!;
      widget.ibanController!.text = currencyIbanId;
      widget.balanceController!.text = selectedCurrency.balance!;
      widget.currencySymbol!.text = selectedCurrency.symbol!;

      if (widget.controller != null) {
        widget.controller?.text = selectedCurrency.currency!;
        currencyIbanId = selectedCurrency.ibanId!;
        widget.ibanController!.text = currencyIbanId;
        widget.balanceController!.text = selectedCurrency.balance!;
        widget.currencySymbol!.text = selectedCurrency.symbol!;
        debugPrint("Currency list  ${widget.ibanController!.text}");
      }
    } else {
      // Fallback values if list is empty (unchanged logic)
      selectedCurrency =
          CurrencyList(currency: "Default Currency", flag: "default_flag_url");
      currencyIbanId = selectedCurrency.ibanId!;
      if (widget.controller != null) {
        widget.controller?.text = selectedCurrency.currency!;
        currencyIbanId = selectedCurrency.ibanId!;
        widget.ibanController!.text = currencyIbanId;
        widget.balanceController!.text = selectedCurrency.balance!;
        widget.currencySymbol!.text = selectedCurrency.symbol!;
        debugPrint(widget.ibanController!.text);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!; // ✅
    return InkWell(
      onTap: () =>
          _showCurrencyPicker(context, widget.onChanged, currencyIbanId),
      child: Container(
        decoration: const BoxDecoration(
          color: CustomColor.whiteColor,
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
                            image: NetworkImage(
                              selectedCurrency.flag!,
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          RegExp(r'^[^\(]+')
                                  .stringMatch(selectedCurrency.currency!) ??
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
                      const Icon(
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
                      "${t.balancePrefix} ${selectedCurrency.balance}",
                      // "Balance: ..."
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

  void _showCurrencyPicker(BuildContext context,
      Function(String, String, String, String)? onChanged, String currencyId) {
    final t = AppLocalizations.of(context)!; // ✅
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
                .where((currency) => currency.currency!
                    .toLowerCase()
                    .contains(searchQuery.toLowerCase()))
                .toList();

            return Container(
              padding: const EdgeInsets.all(16),
              height: MediaQuery.of(context).size.height * 0.8,
              child: Column(
                children: [
                  // Header with close button and title
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                      DynText(
                        titleTr, // "Select Currency"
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
                  // Search Bar
                  TextField(
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: searchHintTr,
                      hintStyle: CustomStyle.loginInputTextHintStyle,
                      filled: true,
                      fillColor: CustomColor.primaryInputHintColor,
                      enabledBorder: OutlineInputBorder(
                        borderSide: const BorderSide(
                          color: CustomColor.primaryInputHintBorderColor,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(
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
                  // Currency List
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
                                  selectedCurrency.toString(),
                                  currency.ibanId!,
                                  currency.balance!,
                                  currency.symbol!);
                              debugPrint("${currency.balance} money check");
                            }

                            if (widget.controller != null) {
                              currencyId = currency.ibanId!;
                              widget.controller?.text =
                                  selectedCurrency.currency!;
                              widget.balanceController!.text =
                                  currency.balance!;
                            }
                            Navigator.pop(context);
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              children: [
                                // Currency Flag
                                Container(
                                  height: 40,
                                  width: 40,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    image: DecorationImage(
                                      image: NetworkImage(currency.flag!),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                // Currency Name
                                Expanded(
                                  child: Text(
                                    currency.currency!,
                                    style: GoogleFonts.inter(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 18,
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
