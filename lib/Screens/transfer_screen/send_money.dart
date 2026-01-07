import 'package:gptbanqbusiness/Screens/transfer_screen/transfer_confirmation_screen.dart';
import 'package:gptbanqbusiness/keys/User.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:gptbanqbusiness/Screens/transfer_screen/bloc/transfer_bloc.dart';
import 'package:gptbanqbusiness/widgets/custom_loading/cutom_progress_bar.dart';
import 'package:gptbanqbusiness/utils/validator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:page_transition/page_transition.dart';

import 'package:dropdown_textfield/dropdown_textfield.dart';
import 'package:seon_sdk_flutter_plugin/seon_sdk_flutter_plugin.dart';

import '../../Config/locale_cubit.dart';
import '../../l10n/app_localizations.dart';
import '../../translation/dyn_text.dart';
import '../../translation/dynamic_translator.dart';
import '../../utils/custom_style.dart';
import '../../widgets/buttons/default_back_button_widget.dart';
import '../../widgets/buttons/primary_button_widget.dart';
import '../../widgets/input_fields/amount_input_field_widget.dart';
import '../../widgets/input_fields/defult_input_field_with_title_widget.dart';
import '../../widgets/main/purpose_drodown_widget.dart';
import '../../widgets/main/transaction_user_data_widget.dart';
import '../../widgets/toast/custom_toast.dart';

class SendMoneyScreen extends StatefulWidget {
  String? image, name, account, accountType, symbol;
  String id;

  SendMoneyScreen(
      {super.key,
        this.account,
        required this.id,
        this.image,
        this.name,
        this.accountType,
        this.symbol});

  @override
  State<SendMoneyScreen> createState() => _SendMoneyScreenState();
}

class _SendMoneyScreenState extends State<SendMoneyScreen> {
  final TransferBloc _transferBloc = TransferBloc();
  String _seonSession = 'Unknown';
  final _seonSdkFlutterPlugin = SeonSdkFlutterPlugin();

  bool sharedCost = false;
  bool instant = false;
  bool showPaymentCode = false;
  final _formKey = GlobalKey<FormState>();
  bool active = false;
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _purposeController = TextEditingController();
  final TextEditingController _refrence = TextEditingController(text: '');

  final SingleValueDropDownController _iban = SingleValueDropDownController();

  bool bordershoww = false;
  String? ibanid;
  String? paymentCode;

  bool isToggled = false;
  bool showSepaOption = false;

  String _selectAccountHintTr = '';
  String? _lastLocaleTag;
  bool _loadingHint = false;


  Uint8List? bytes;

  Future<void> getimage() async {
    bytes = (await NetworkAssetBundle(Uri.parse(User.profileimage!))
        .load(User.profileimage!))
        .buffer
        .asUint8List();
  }

  @override
  void initState() {
    super.initState();
    _transferBloc.add(SepatypesEvent());
    _transferBloc.add(GetSwiftPaymentCodeEvent(id: widget.id));

    User.Screen = 'send money';
    _transferBloc.add(getibanlistEvent(beneficiaryId: widget.id));
    _amount.addListener(_updateButtonState);

    try {
      _seonSdkFlutterPlugin.setGeolocationEnabled(true);
      _seonSdkFlutterPlugin.setGeolocationTimeout(500);
      getFingerprint();
    } catch (e) {
      print('$e');
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final localeTag = context.watch<LocaleCubit>().state.toLanguageTag();
    if (_lastLocaleTag != localeTag) {
      _lastLocaleTag = localeTag;
      _loadSelectAccountHint(localeTag);
    }
  }

  Future<void> _loadSelectAccountHint(String localeTag) async {
    if (_loadingHint) return;
    _loadingHint = true;

    try {
      final translator = context.read<DynamicTranslator>();
      await translator.predownloadTargetModel(localeTag);

      final out = await translator.translateTo(
        'Select Account',
        localeTag,
        detectSource: false,
        sourceBcp47: 'en',
      );

      if (!mounted) return;
      setState(() => _selectAccountHintTr = out);
    } catch (_) {
      if (!mounted) return;
      setState(() => _selectAccountHintTr = 'Select Account');
    } finally {
      _loadingHint = false;
    }
  }



  @override
  void dispose() {
    _amount.removeListener(_updateButtonState);
    _amount.dispose();
    super.dispose();
  }

  void _updateButtonState() {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() {
        active = _formKey.currentState!.validate();
      });
    }
  }

  // Method to get fingerprint
  Future<void> getFingerprint() async {
    String fingerprint;
    try {
      fingerprint = await _seonSdkFlutterPlugin
          .getFingerprint("User-seon-session-data") ??
          'Error getting fingerprint';
    } catch (e) {
      fingerprint = 'Failed to get fingerprint $e';
    }

    if (!mounted) return;

    setState(() {
      _seonSession = fingerprint;
    });
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LocaleCubit>(); // ✅ force rebuild on locale change

    final t = AppLocalizations.of(context)!;

    return BlocListener(
      bloc: _transferBloc,
      listener: (context, TransferState state) {
        if (state.sendmoneyModel?.status == 0) {
          CustomToast.showError(
              context, t.commonSorryBang, state.sendmoneyModel!.message!);
        } else if (state.sendmoneyModel?.status == 1) {
          Navigator.push(
              context,
              PageTransition(
                child: TransferConfirmationScreen(
                  provider: "",
                  isSwift: false,
                  amount: state.sendmoneyModel!.amount!,
                  bic: state.sendmoneyModel!.bic!,
                  commision: state.sendmoneyModel!.commission!,
                  date: state.sendmoneyModel!.date!,
                  iban: state.sendmoneyModel!.iban!,
                  name: state.sendmoneyModel!.name!,
                  refesnce: state.sendmoneyModel!.referncepayment!,
                  type: state.sendmoneyModel!.paymentoption!,
                  id: state.sendmoneyModel!.uniqueid!,
                  image: widget.image!,
                  ifsc: '',
                  aba: '',
                  bankCode: '',
                  bsbCode: '',
                  clabe: '',
                  cnaps: '',
                  institutionNo: '',
                  sortCode: '',
                  accountNumber: '',
                  exchangeFee: '',
                  exchangeRate: '',
                  trxFee: '',
                  trxLabel: t.transactionFeesLabel, // localized label
                  exchangeAmount: '',
                  totalPay: '',
                  conversionAmount: '',
                  branchCode: "",
                ),
                type: PageTransitionType.bottomToTop,
                alignment: Alignment.center,
                duration: const Duration(milliseconds: 300),
                reverseDuration: const Duration(milliseconds: 200),
              ));
        }

        if (state.swiftPaymentModel?.status == 0) {
          CustomToast.showError(
              context, t.commonSorryBang, state.swiftPaymentModel!.message!);
        } else if (state.swiftPaymentModel?.status == 1) {
          Navigator.push(
              context,
              PageTransition(
                child: TransferConfirmationScreen(
                  isSwift: true,
                  amount: state.swiftPaymentModel!.amount!,
                  bic: state.swiftPaymentModel!.bicSwift!,
                  provider: state.swiftPaymentModel!.provider!,
                  commision: "",
                  date: state.swiftPaymentModel!.date!,
                  iban: "",
                  name: state.swiftPaymentModel!.name!,
                  refesnce: state.swiftPaymentModel!.referncePayment!,
                  type: state.swiftPaymentModel!.paymentType!,
                  id: state.swiftPaymentModel!.uniqueId!,
                  exchangeRate: state.swiftPaymentModel!.exchangeRate!,
                  exchangeFee: state.swiftPaymentModel!.exchangeFee!,
                  trxFee: state.swiftPaymentModel!.internationalFee!,
                  trxLabel: state.swiftPaymentModel!.feeLabel!,
                  totalPay: state.swiftPaymentModel!.yourTotal!,
                  exchangeAmount: state.swiftPaymentModel!.exchangeAmount!,
                  ifsc: state.swiftPaymentModel!.ifsc!,
                  aba: state.swiftPaymentModel!.aba!,
                  bsbCode: state.swiftPaymentModel!.bsbCode!,
                  bankCode: state.swiftPaymentModel!.bankCode!,
                  image: state.swiftPaymentModel!.flag ?? widget.image!,
                  clabe: state.swiftPaymentModel!.clabe!,
                  cnaps: state.swiftPaymentModel!.cnaps!,
                  institutionNo: state.swiftPaymentModel!.institutionNo!,
                  sortCode: state.swiftPaymentModel!.sortCode!,
                  accountNumber: state.swiftPaymentModel!.accountNumber!,
                  conversionAmount: state.swiftPaymentModel!.exchangeFee!,
                  branchCode: state.swiftPaymentModel!.branchCode!,
                ),
                type: PageTransitionType.bottomToTop,
                alignment: Alignment.center,
                duration: const Duration(milliseconds: 300),
                reverseDuration: const Duration(milliseconds: 200),
              ));
        }

        if (state.swiftSendMoneyUserModel?.status == 1) {
          setState(() {
            showPaymentCode = true;
          });
        }
      },
      child: BlocBuilder(
        bloc: _transferBloc,
        builder: (context, TransferState state) {
          final selectAccountText =
          _selectAccountHintTr.isNotEmpty ? _selectAccountHintTr : 'Select Account';


          return ProgressHUD(
            inAsyncCall: state.isloading,
            child: Scaffold(
              resizeToAvoidBottomInset: false,
              backgroundColor: CustomColor.whiteColor,
              body: SafeArea(
                  child: Container(
                    margin:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding:
                                  const EdgeInsets.only(bottom: 30, top: 10),
                                  child: Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      DefaultBackButtonWidget(onTap: () {
                                        Navigator.pushNamedAndRemoveUntil(
                                            context,
                                            'beneficiaryListScreen',
                                                (route) => false);
                                      }),
                                      DynText(
                                        '',
                                        style: GoogleFonts.inter(
                                            color: CustomColor.black,
                                            fontSize: 18,
                                            fontWeight: FontWeight.w500),
                                      ),
                                      Container(
                                        width: 20,
                                      )
                                    ],
                                  ),
                                ),
                                TransactionUserDataWidget(
                                  name: widget.name!,
                                  iban: widget.account!,
                                  accountType: widget.accountType!,
                                  image: widget.image!,
                                ),
                                Form(
                                  key: _formKey,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      AmountInputField(
                                          controller: _amount,
                                          label: t.sendAmountLabel, // (was "Transfer Amount")
                                          currencySymbol: widget.symbol!,
                                          autofocus: true,
                                          minAmount: 0,
                                          onChanged: (value) {
                                            _updateButtonState();
                                          }),
                                      const SizedBox(
                                        height: 20,
                                      ),
                                      DefaultInputFieldWithTitleWidget(
                                          controller: _refrence,
                                          title: t.referenceTitle, // (was 'Reference')
                                          hint: t.referenceHint,   // (was 'Reference')
                                          isEmail: false,
                                          keyboardType: TextInputType.name,
                                          isPassword: false,
                                          onChanged: (value) {
                                            _updateButtonState();
                                          }),
                                      if (showPaymentCode == true &&
                                          (state.swiftSendMoneyUserModel?.pc
                                              ?.isNotEmpty ??
                                              false))
                                        Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            PurposeDropdownWidget(
                                              controller: _purposeController,
                                              label: t.purposePaymentLabel, // (was "Purpose of Payment")
                                              hint: t.purposePaymentHint,   // (was "Select your purpose")
                                              dataLList: state
                                                  .swiftSendMoneyUserModel!.pc!,
                                              onChanged: (value) {
                                                paymentCode = value;
                                              },
                                            )
                                          ],
                                        ),
                                      if (state.ibanlistModel!.ibaninfo!.isNotEmpty)
                                        Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                  top: 10, bottom: 5),
                                              child: DynText(
                                                t.selectAccountLabel, // (was "Select Account")
                                                style: GoogleFonts.inter(
                                                  color: CustomColor
                                                      .inputFieldTitleTextColor,
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                            DropDownTextField(
                                              controller: _iban,
                                              clearOption: false,
                                              validator: (value) {
                                                return Validator.validateValues(
                                                    value: value, context: context,);
                                              },
                                              readOnly: true,
                                              dropDownIconProperty: IconProperty(
                                                icon: Icons.keyboard_arrow_down,
                                                color: CustomColor.black,
                                              ),
                                              textFieldDecoration: InputDecoration(
                                                filled: true,
                                                fillColor: bordershoww
                                                    ? CustomColor.whiteColor
                                                    : CustomColor
                                                    .primaryInputHintColor,
                                                contentPadding:
                                                const EdgeInsets.symmetric(
                                                    horizontal: 20),
                                                hintText: selectAccountText, // (was 'Select Account')
                                                hintStyle: CustomStyle
                                                    .loginInputTextHintStyle,
                                                enabledBorder: OutlineInputBorder(
                                                  borderSide: BorderSide(
                                                    color: bordershoww
                                                        ? CustomColor.primaryColor
                                                        : CustomColor
                                                        .primaryInputHintBorderColor,
                                                    width: 1,
                                                  ),
                                                  borderRadius:
                                                  BorderRadius.circular(11),
                                                ),
                                                errorBorder: OutlineInputBorder(
                                                  borderSide: const BorderSide(
                                                      color: CustomColor.errorColor,
                                                      width: 1),
                                                  borderRadius:
                                                  BorderRadius.circular(11),
                                                ),
                                                focusedErrorBorder:
                                                OutlineInputBorder(
                                                  borderSide: const BorderSide(
                                                      color: CustomColor.errorColor,
                                                      width: 1),
                                                  borderRadius:
                                                  BorderRadius.circular(11),
                                                ),
                                                focusedBorder: OutlineInputBorder(
                                                  borderSide: const BorderSide(
                                                      color: CustomColor
                                                          .primaryInputHintBorderColor,
                                                      width: 1),
                                                  borderRadius:
                                                  BorderRadius.circular(11),
                                                ),
                                                border: OutlineInputBorder(
                                                  borderSide: const BorderSide(
                                                      color: CustomColor
                                                          .primaryInputHintBorderColor,
                                                      width: 1),
                                                  borderRadius:
                                                  BorderRadius.circular(11),
                                                ),
                                                disabledBorder: OutlineInputBorder(
                                                  borderSide: const BorderSide(
                                                      color: CustomColor
                                                          .primaryInputHintBorderColor,
                                                      width: 1),
                                                  borderRadius:
                                                  BorderRadius.circular(11),
                                                ),
                                                enabled: true,
                                              ),
                                              textStyle: GoogleFonts.inter(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                                color: CustomColor.black,
                                              ),
                                              autovalidateMode: AutovalidateMode
                                                  .onUserInteraction,
                                              dropDownItemCount: state
                                                  .ibanlistModel!.ibaninfo!.length,
                                              dropDownList: state
                                                  .ibanlistModel!.ibaninfo!
                                                  .map((ibanInfo) {
                                                return DropDownValueModel(
                                                  name:
                                                  "${ibanInfo.label} (${ibanInfo.balance} ${ibanInfo.currency})",
                                                  value: ibanInfo.ibanId,
                                                );
                                              }).toList(),
                                              onChanged: (val) {
                                                print(val.value);
                                                _updateButtonState();

                                                setState(() {
                                                  ibanid = val.value.toString();

                                                  var selectedIbanInfo = state
                                                      .ibanlistModel!.ibaninfo!
                                                      .firstWhere(
                                                        (iban) => iban.ibanId == ibanid,
                                                  );

                                                  String provider = selectedIbanInfo.provider!;
                                                  if (provider == 'pvnt') {
                                                    showSepaOption = true;
                                                  } else {
                                                    showSepaOption = false;
                                                  }
                                                  bordershoww = val != null;
                                                                                                });
                                              },
                                            ),
                                          ],
                                        )
                                    ],
                                  ),
                                ),
                                const SizedBox(
                                  height: 20,
                                ),
                                if (widget.accountType == "sepa" &&
                                    showSepaOption == true)
                                  SizedBox(
                                    height: 41,
                                    child: Row(
                                      children: [
                                        state.sepatypesmodel!.types!.instant == ''
                                            ? Container()
                                            : SelectableButton(
                                          title: state.sepatypesmodel!.types!
                                              .instant!,
                                          isSelected: instant,
                                          onTap: () {
                                            _updateButtonState();
                                            setState(() {
                                              instant = true;
                                            });
                                          },
                                        ),
                                        SizedBox(
                                          width: 5,
                                        ),
                                        state.sepatypesmodel!.types!.sepa == ''
                                            ? Container()
                                            : SelectableButton(
                                          title: state
                                              .sepatypesmodel!.types!.sepa!,
                                          isSelected: !instant,
                                          onTap: () {
                                            _updateButtonState();
                                            setState(() {
                                              instant = false;
                                            });
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                if (widget.accountType == "swift")
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: DynText(
                                      t.sharedCostLabel, // (was "Shared cost")
                                      style: GoogleFonts.inter(
                                        color: CustomColor.black,
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                if (widget.accountType == "swift")
                                  SizedBox(
                                    height: 41,
                                    child: Row(
                                      children: [
                                        SelectableButton(
                                          title: t.yesLabel, // (was "Yes")
                                          isSelected: sharedCost,
                                          onTap: () {
                                            _updateButtonState();
                                            setState(() {
                                              sharedCost = true;
                                            });
                                          },
                                        ),
                                        SizedBox(
                                          width: 5,
                                        ),
                                        SelectableButton(
                                          title: t.noLabel, // (was "No")
                                          isSelected: !sharedCost,
                                          onTap: () {
                                            _updateButtonState();
                                            setState(() {
                                              sharedCost = false;
                                            });
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                const SizedBox(
                                  height: 40,
                                ),
                              ],
                            ),
                          ),
                        ),
                        PrimaryButtonWidget(
                          onPressed: active
                              ? () {
                            if (_formKey.currentState!.validate()) {
                              active = false;

                              if (widget.accountType == "swift" ||
                                  widget.accountType == "local faster") {
                                _transferBloc.add(SwiftSendmoneyEvent(
                                    amount: _amount.text,
                                    paymentoption: widget.accountType,
                                    refrence: _refrence.text,
                                    uniquid: widget.id,
                                    iban: ibanid,
                                    swiftShared: sharedCost ? 1 : 0,
                                    sendNotification: "",
                                    seOnSession: _seonSession,
                                    paymentCode: paymentCode ?? ""));
                              } else {
                                if (showSepaOption == true) {
                                  _transferBloc.add(SendmoneyEvent(
                                      amount: _amount.text,
                                      paymentoption: instant
                                          ? 'sepa instant'
                                          : 'sepa normal',
                                      refrence: _refrence.text,
                                      uniquid: widget.id,
                                      iban: ibanid));
                                } else {
                                  _transferBloc.add(SendmoneyEvent(
                                      amount: _amount.text,
                                      paymentoption: 'sepa normal',
                                      refrence: _refrence.text,
                                      uniquid: widget.id,
                                      iban: ibanid));
                                }
                              }
                            }
                          }
                              : null,
                          buttonText: t.nextButton, // (was 'Next')
                        ),
                      ],
                    ),
                  )),
            ),
          );
        },
      ),
    );
  }
}

class SelectableButton extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const SelectableButton({
    super.key,
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: isSelected
                ? CustomColor.primaryColor
                : CustomColor.transactionFromContainerColor,
            border: Border.all(
              color: isSelected
                  ? Color(0xff007AFF)
                  : CustomColor.transactionFromContainerColor,
              width: 2,
            ),
          ),
          child: Text(
            title,
            style: GoogleFonts.inter(
              color: isSelected
                  ? CustomColor.whiteColor
                  : CustomColor.inputFieldTitleTextColor,
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}

// Helper Method for Borders
OutlineInputBorder _getInputBorder(bool isFocused) {
  return OutlineInputBorder(
    borderSide: BorderSide(
      color: isFocused
          ? CustomColor.primaryColor
          : CustomColor.primaryInputHintBorderColor,
      width: 1,
    ),
    borderRadius: BorderRadius.circular(11),
  );
}
