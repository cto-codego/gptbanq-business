import 'package:dropdown_textfield/dropdown_textfield.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../cutom_weidget/cutom_progress_bar.dart';
import '../../../utils/input_fields/custom_color.dart';
import '../../../widgets/buttons/primary_button_widget.dart';
import '../../../widgets/input_fields/defult_input_field_with_title_widget.dart';
import '../../../widgets/main/default_dropdown_field_with_title_widget.dart';
import '../../../widgets/toast/custom_toast.dart';
import '../../Dashboard_screen/bloc/dashboard_bloc.dart';

class CardLimitSheetWidget extends StatefulWidget {
  CardLimitSheetWidget({
    super.key,
    required this.editType,
    required this.trxType, // lock Type if non-empty
    required this.currency, // stays editable
    required this.period, // lock Period if non-empty
    required this.maxAmount, // NEW: prefill
    required this.maxAttempts, // NEW: prefill
    this.cardLimitId,
  });

  String editType;
  String trxType;
  String period;
  String currency;
  String maxAmount;
  String maxAttempts;
  String? cardLimitId;

  @override
  State<CardLimitSheetWidget> createState() => _CardLimitSheetWidgetState();
}

class _CardLimitSheetWidgetState extends State<CardLimitSheetWidget> {
  String _trxType = '';
  String _period = '';
  String _currency = '';
  String _cardLimitId = '';

  final TextEditingController _maxAmountCtrl = TextEditingController();
  final TextEditingController _maxAttemptsCtrl = TextEditingController();

  final SingleValueDropDownController _typeCtrl =
      SingleValueDropDownController();
  final SingleValueDropDownController _periodCtrl =
      SingleValueDropDownController();
  final SingleValueDropDownController _currencyCtrl =
      SingleValueDropDownController();

  List<DropDownValueModel> ddlType = [];
  List<DropDownValueModel> ddlPeriod = [];
  List<DropDownValueModel> ddlCurrency = [];

  final DashboardBloc _bloc = DashboardBloc();

  bool get _canEditType => widget.trxType.trim().isEmpty;

  bool get _canEditPeriod => widget.period.trim().isEmpty;

  bool get _canEditCurrency => widget.currency.trim().isEmpty;

  @override
  void initState() {
    super.initState();

    // seed from incoming props
    _trxType = widget.trxType.trim();
    _period = widget.period.trim(); // already string labels
    _currency = widget.currency.trim();

    if (widget.cardLimitId!.isNotEmpty) {
      _cardLimitId = widget.cardLimitId!.trim();
    }

    // NEW: prefill controllers
    _maxAmountCtrl.text = widget.maxAmount.trim();
    _maxAttemptsCtrl.text = widget.maxAttempts.trim();

    _bloc.add(CardLimitTypeEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DashboardBloc, DashboardState>(
      bloc: _bloc,
      listenWhen: (prev, curr) =>
          prev.statusModel?.status != curr.statusModel?.status ||
          prev.cardLimitTypeModel?.status != curr.cardLimitTypeModel?.status,
      listener: (context, state) {
        if (state.statusModel?.status == 1) {
          CustomToast.showSuccess(
              context, "Success", state.statusModel!.message!);
          Navigator.pushNamedAndRemoveUntil(
              context, 'cardSettingsScreen', (route) => true);
        } else if (state.statusModel?.status == 0) {
          CustomToast.showError(context, "Sorry", state.statusModel!.message!);
          Navigator.pop(context);
        }

        if (state.cardLimitTypeModel?.status == 1) {
          setState(() {
            ddlType = (state.cardLimitTypeModel?.type ?? [])
                .map((e) => DropDownValueModel(
                      name: (e.label ?? e.type ?? '').toString(),
                      value: (e.type ?? '').toString(),
                    ))
                .toList();

            ddlPeriod = (state.cardLimitTypeModel?.period ?? [])
                .map((p) => DropDownValueModel(name: p, value: p))
                .toList();

            ddlCurrency = (state.cardLimitTypeModel?.currency ?? [])
                .map((c) => DropDownValueModel(name: c, value: c))
                .toList();

            // TYPE
            if (ddlType.isNotEmpty) {
              final initType = _trxType.isNotEmpty
                  ? ddlType.firstWhere(
                      (d) => d.value == _trxType,
                      orElse: () => ddlType.first,
                    )
                  : ddlType.first;
              _trxType = initType.value.toString();
              _typeCtrl.setDropDown(initType);
            }

            // PERIOD
            if (ddlPeriod.isNotEmpty) {
              final initPeriod = _period.isNotEmpty
                  ? ddlPeriod.firstWhere(
                      (d) => d.value == _period,
                      orElse: () => ddlPeriod.first,
                    )
                  : ddlPeriod.first;
              _period = initPeriod.value.toString();
              _periodCtrl.setDropDown(initPeriod);
            }

            // CURRENCY
            if (ddlCurrency.isNotEmpty) {
              final initCurrency = _currency.isNotEmpty
                  ? ddlCurrency.firstWhere(
                      (d) => d.value == _currency,
                      orElse: () => ddlCurrency.first,
                    )
                  : ddlCurrency.first;
              _currency = initCurrency.value.toString();
              _currencyCtrl.setDropDown(initCurrency);
            }
          });
        } else if (state.cardLimitTypeModel?.status == 0) {
          CustomToast.showError(
              context, "Sorry", state.cardLimitTypeModel!.message!);
          Navigator.pop(context);
        }
      },
      builder: (context, state) {
        final bottomInset = MediaQuery.of(context).viewInsets.bottom;

        return SafeArea(
          top: false,
          child: ProgressHUD(
            inAsyncCall: state.isloading,
            child: SingleChildScrollView(
              child: Container(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 12,
                  bottom: bottomInset + 16, // room for keyboard
                ),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Handle
                    Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.black12,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          widget.editType == "add"
                              ? 'Add Card Limit'
                              : 'Update Card Limit',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: CustomColor.black,
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: Icon(Icons.close),
                        )
                      ],
                    ),
                    const SizedBox(height: 10),

                    // CURRENCY (editable)
                    if (_canEditCurrency)
                      DefaultDropDownFieldWithTitleWidget(
                        controller: _currencyCtrl,
                        title: 'Currency',
                        hint: 'Select currency',
                        dropDownList: ddlCurrency,
                        dropDownItemCount: ddlCurrency.length,
                        showBorder: true,
                        onChanged: (val) {
                          setState(() =>
                              _currency = val?.value.toString() ?? _currency);
                        },
                      ),

                    // TYPE (locked if provided)
                    if (_canEditType)
                      DefaultDropDownFieldWithTitleWidget(
                        controller: _typeCtrl,
                        title: 'Type',
                        hint: 'Select type',
                        dropDownList: ddlType,
                        dropDownItemCount: ddlType.length,
                        showBorder: true,
                        onChanged: (val) {
                          setState(() =>
                              _trxType = val?.value.toString() ?? _trxType);
                        },
                      ),

                    // PERIOD (locked if provided)
                    if (_canEditPeriod)
                      DefaultDropDownFieldWithTitleWidget(
                        controller: _periodCtrl,
                        title: 'Period',
                        hint: 'Select period',
                        dropDownList: ddlPeriod,
                        dropDownItemCount: ddlPeriod.length,
                        showBorder: true,
                        onChanged: (val) {
                          setState(
                              () => _period = val?.value.toString() ?? _period);
                        },
                      ),

                    // MAX AMOUNT (prefilled)
                    DefaultInputFieldWithTitleWidget(
                      title: 'Max Amount',
                      controller: _maxAmountCtrl,
                      hint: 'Max Amount',
                      isEmail: false,
                      keyboardType: TextInputType.number,
                      isPassword: false,
                    ),

                    // MAX ATTEMPTS (prefilled)
                    DefaultInputFieldWithTitleWidget(
                      title: 'Max Attempts',
                      controller: _maxAttemptsCtrl,
                      hint: 'Max Attempts',
                      isEmail: false,
                      keyboardType: TextInputType.number,
                      isPassword: false,
                    ),

                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: PrimaryButtonWidget(
                        onPressed: () {
                          if (widget.editType == "add") {
                            _bloc.add(AddCardLimitEvent(
                              editType: "add",
                              type: _trxType,
                              maxAmount: _maxAmountCtrl.text.trim(),
                              maxAttempts: _maxAttemptsCtrl.text.trim(),
                              period: _period,
                              currency: _currency,
                            ));
                          } else {
                            _bloc.add(UpdateCardLimitEvent(
                              maxAmount: _maxAmountCtrl.text.trim(),
                              maxAttempts: _maxAttemptsCtrl.text.trim(),
                              limitId: _cardLimitId,
                            ));
                          }
                        },
                        buttonText: widget.editType == "add" ? "Add" : 'Update',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _displayTypeLabel(String code, List<DropDownValueModel> options) {
    if (code.isEmpty) return '';
    final m = options.where((d) => d.value.toString() == code);
    return m.isNotEmpty ? m.first.name.toString() : code;
  }
}

class _ReadOnlyRow extends StatelessWidget {
  const _ReadOnlyRow({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 5),
          child: Text(
            title,
            style: GoogleFonts.inter(
              color: CustomColor.inputFieldTitleTextColor,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: CustomColor.primaryInputHintBorderColor),
          ),
          child: Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: CustomColor.black,
            ),
          ),
        ),
      ],
    );
  }
}
