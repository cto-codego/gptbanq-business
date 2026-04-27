import 'package:gptbanqbusiness/Models/cdg/cdgu_accounts_model.dart';
import 'package:gptbanqbusiness/Models/cdg/cdgu_device_list_model.dart';
import 'package:gptbanqbusiness/Screens/investment/bloc/investment_bloc.dart';
import 'package:gptbanqbusiness/Screens/investment/cdg_usdc/buy_cdgu_masternode_input_address_screen.dart';
import 'package:gptbanqbusiness/cutom_weidget/cutom_progress_bar.dart';
import 'package:gptbanqbusiness/utils/assets.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:gptbanqbusiness/widgets/buttons/primary_button_widget.dart';
import 'package:gptbanqbusiness/widgets/custom_image_widget.dart';
import 'package:gptbanqbusiness/widgets/main/default_dropdown_field_with_title_widget.dart';
import 'package:gptbanqbusiness/widgets/toast/custom_toast.dart';
import 'package:dropdown_textfield/dropdown_textfield.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:page_transition/page_transition.dart';
import 'package:url_launcher/url_launcher.dart';

class OrderCdgUsdcMasternodeSheet extends StatefulWidget {
  const OrderCdgUsdcMasternodeSheet({super.key});

  @override
  State<OrderCdgUsdcMasternodeSheet> createState() =>
      _OrderCdgUsdcMasternodeSheetState();
}

class _OrderCdgUsdcMasternodeSheetState
    extends State<OrderCdgUsdcMasternodeSheet> {
  final InvestmentBloc _investmentBloc = InvestmentBloc();
  final SingleValueDropDownController _ibanAccountDropDownController =
      SingleValueDropDownController();
  final TextEditingController payableAmountController = TextEditingController();

  late final GlobalKey<FormState> _formKey;

  CdguDatum? _selectedDevice;
  int _selectedValue = 1;
  bool _acceptTerms = false;
  String? ibanId;
  String selectedIbanCurrency = '';

  double totalCostUsdc = 0.0;
  double payableAmount = 0.0;
  double userAvailableBalance = 0.0;

  @override
  void initState() {
    super.initState();
    _formKey = GlobalKey<FormState>();
    _investmentBloc.add(CdgUsdcDeviceListEvent());
    _investmentBloc.add(CdgUsdcAccountsEvent());
  }

  double _numValue(String? value) {
    if (value == null || value.isEmpty) return 0.0;
    return double.tryParse(value.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
  }

  int _countDecimalPlaces(String? value) {
    if (value == null || value.isEmpty) return 2;
    final cleanVal = value.replaceAll(RegExp(r'[^0-9.]'), '');
    final parts = cleanVal.split('.');
    return parts.length > 1 ? parts[1].length : 0;
  }

  String _safeValue(String? value, {String fallback = '--'}) {
    if (value == null || value.trim().isEmpty) return fallback;
    return value;
  }

  String _displayValue(String? primary, String? fallbackRaw,
      {String suffix = ''}) {
    final val =
        (primary != null && primary.trim().isNotEmpty) ? primary : fallbackRaw;
    if (val == null || val.trim().isEmpty) return '--';
    if (suffix.isEmpty) return val;
    if (val.toUpperCase().contains(suffix.toUpperCase())) return val;
    return '$val $suffix';
  }

  void _syncTotals() {
    final quantity = _selectedValue;
    final baseCostUsdc = _numValue(_selectedDevice?.deviceCostUsdc);
    final shippingUsdc = _numValue(_selectedDevice?.shippingCostUsdc);
    totalCostUsdc = (baseCostUsdc * quantity) + shippingUsdc;

    final fxRate = _numValue(_selectedDevice?.fxRate);
    final fxDecimalPlaces = _countDecimalPlaces(_selectedDevice?.fxRate);
    final payCurrency = selectedIbanCurrency.toUpperCase();
    if (payCurrency == 'EUR' && fxRate > 0) {
      payableAmount = totalCostUsdc / fxRate;
      payableAmountController.text = payableAmount.toStringAsFixed(fxDecimalPlaces > 2 ? fxDecimalPlaces : 2);
    } else {
      payableAmount = totalCostUsdc;
      payableAmountController.text = payableAmount.toStringAsFixed(2);
    }
  }

  String _getConversionText() {
    final fxRate = _numValue(_selectedDevice?.fxRate);
    final fxDecimalPlaces = _countDecimalPlaces(_selectedDevice?.fxRate);
    final payCurrency = selectedIbanCurrency.toUpperCase();
    if (payCurrency == 'EUR' && fxRate > 0) {
      final displayDecimals = fxDecimalPlaces > 2 ? fxDecimalPlaces : 2;
      return '${totalCostUsdc.toStringAsFixed(2)} USDC = ${payableAmount.toStringAsFixed(displayDecimals)} EUR (FX Rate: ${fxRate.toStringAsFixed(fxDecimalPlaces)})';
    }
    return '';
  }

  bool get _isEurPayment => selectedIbanCurrency.toUpperCase() == 'EUR';

  @override
  Widget build(BuildContext context) {
    return BlocListener(
      bloc: _investmentBloc,
      listener: (context, InvestmentState state) {
        if (state.cdguDeviceListModel?.status == 0) {
          CustomToast.showError(
              context, 'Sorry!', state.cdguDeviceListModel?.message ?? 'Failed');
        }
        if (state.cdguAccountsModel?.status == 0) {
          CustomToast.showError(
              context, 'Sorry!', state.cdguAccountsModel?.message ?? 'Failed');
        }

        if (state.cdguDeviceListModel?.status == 1 &&
            state.cdguDeviceListModel?.data?.isNotEmpty == true &&
            _selectedDevice == null) {
          setState(() {
            _selectedDevice = state.cdguDeviceListModel!.data!.first;
            _syncTotals();
          });
        }
      },
      child: BlocBuilder(
        bloc: _investmentBloc,
        builder: (context, InvestmentState state) {
          final devices = state.cdguDeviceListModel?.data ?? const <CdguDatum>[];
          final accounts = state.cdguAccountsModel?.accounts ?? const <CdguAccount>[];
          final quantityList = state.cdguDeviceListModel?.quantity;
          final dropdownList = (quantityList != null && quantityList.isNotEmpty)
              ? quantityList
              : List<int>.generate(49, (index) => index + 1);

          return Material(
            color: CustomColor.whiteColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              width: MediaQuery.of(context).size.width,
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: ProgressHUD(
                inAsyncCall: state.isloading,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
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
                          Text(
                            'Buy CDG USDC',
                            style: GoogleFonts.inter(
                              color: CustomColor.black,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: devices.map((device) {
                              final selected = _selectedDevice?.id == device.id;
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedDevice = device;
                                    _syncTotals();
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 5),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: selected
                                          ? CustomColor.primaryColor
                                          : CustomColor
                                              .primaryInputHintBorderColor,
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Image.network(
                                    device.image2 ?? device.image ?? '',
                                    height: 100,
                                    width: 100,
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        height: 100,
                                        width: 100,
                                        color: Colors.grey[300],
                                        child: Icon(
                                          Icons.broken_image,
                                          color: Colors.grey[600],
                                          size: 50,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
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
                              children: [
                                Text(
                                  'Quantity?',
                                  style: GoogleFonts.inter(
                                    color: CustomColor.black,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                SizedBox(
                                  width: 80,
                                  child: DropdownButtonFormField<int>(
                                    initialValue: _selectedValue,
                                    decoration: InputDecoration(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 10.0, vertical: 5.0),
                                      border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(12.0),
                                        borderSide: const BorderSide(
                                            color: Colors.black, width: 1.0),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(12.0),
                                        borderSide: const BorderSide(
                                            color: Colors.black, width: 1.0),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(12.0),
                                        borderSide: const BorderSide(
                                            color: Colors.black, width: 1.5),
                                      ),
                                    ),
                                    onChanged: (int? newValue) {
                                      setState(() {
                                        _selectedValue = newValue ?? 1;
                                        _syncTotals();
                                      });
                                    },
                                    items: dropdownList
                                        .map<DropdownMenuItem<int>>((int value) {
                                      return DropdownMenuItem<int>(
                                        value: value,
                                        child: Text(value.toString()),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            _detailRow('Device Type',
                                _safeValue(_selectedDevice?.type, fallback: 'CDG USDC')),
                            if (_isEurPayment)
                              _detailRow(
                                  'Device Cost',
                                  _displayValue(_selectedDevice?.labelDeviceCostEur,
                                      _selectedDevice?.deviceCostEur,
                                      suffix: 'EUR')),
                            if (!_isEurPayment)
                              _detailRow(
                                  'Device Cost',
                                  _displayValue(_selectedDevice?.labelDeviceCostUsdc,
                                      _selectedDevice?.deviceCostUsdc,
                                      suffix: 'USDC')),
                            if (_isEurPayment)
                              _detailRow(
                                  'Shipping Cost',
                                  _displayValue(
                                      _selectedDevice?.labelShippingCostEur,
                                      _selectedDevice?.shippingCostEur,
                                      suffix: 'EUR')),
                            if (!_isEurPayment)
                              _detailRow(
                                  'Shipping Cost',
                                  _displayValue(
                                      _selectedDevice?.labelShippingCostUsdc,
                                      _selectedDevice?.shippingCostUsdc,
                                      suffix: 'USDC')),
                            if (_isEurPayment)
                              _detailRow('EUR -> USDC Rate',
                                  _safeValue(_selectedDevice?.fxRate)),
                            _detailRow(
                              'Activation Fee',
                                _displayValue(null, _selectedDevice?.activationFeeUsdc,
                                    suffix: 'USDC')),
                            _detailRow(
                              'User Profit',
                                _displayValue(_selectedDevice?.labelProfit,
                                    _selectedDevice?.userProfitUsdc,
                                    suffix: 'USDC')),
                            _detailRow(
                              'End-user Profit',
                                _displayValue(_selectedDevice?.labelEnduserProfitUsd,
                                    _selectedDevice?.endUserProfitUsdc,
                                    suffix: 'USDC')),
                            _detailRow(
                              'Total Cost',
                              _isEurPayment
                                  ? '${payableAmount.toStringAsFixed(_countDecimalPlaces(_selectedDevice?.fxRate) > 2 ? _countDecimalPlaces(_selectedDevice?.fxRate) : 2)} EUR'
                                  : '${totalCostUsdc.toStringAsFixed(2)} USDC',
                            ),
                          ],
                        ),
                      ),
                      if (accounts.isNotEmpty)
                        Form(
                          key: _formKey,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: DefaultDropDownFieldWithTitleWidget(
                              controller: _ibanAccountDropDownController,
                              title: 'Pay with',
                              hint: 'Select Wallet/IBAN',
                              dropDownItemCount: accounts.length,
                              dropDownList: accounts
                                  .map<DropDownValueModel>((CdguAccount account) {
                                final display = [
                                  account.label ?? '',
                                  account.labelBalance ??
                                      '${account.balance ?? '0.00'} ${account.currency ?? ''}'
                                ].where((e) => e.trim().isNotEmpty).join(' - ');
                                return DropDownValueModel(
                                  name: display,
                                  value: account,
                                );
                              }).toList(),
                              onChanged: (val) {
                                setState(() {
                                  final selected =
                                      (val as DropDownValueModel).value;
                                  ibanId = selected?.ibanId;
                                  selectedIbanCurrency = selected?.currency ?? '';
                                  userAvailableBalance = double.tryParse(
                                          (selected?.balance ?? '0').toString()) ??
                                      0.0;
                                  _syncTotals();
                                });
                              },
                            ),
                          ),
                        ),
                      if (_getConversionText().isNotEmpty)
                        Container(
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.only(bottom: 8, top: 8),
                          child: Text(
                            _getConversionText(),
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: CustomColor.black.withValues(alpha: 0.5),
                            ),
                          ),
                        ),
                      Container(
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.only(bottom: 10, top: 4),
                        child: Text(
                          'You Have to Pay: ${_isEurPayment ? payableAmount.toStringAsFixed(_countDecimalPlaces(_selectedDevice?.fxRate) > 2 ? _countDecimalPlaces(_selectedDevice?.fxRate) : 2) : payableAmount.toStringAsFixed(2)} ${selectedIbanCurrency.isEmpty ? 'USDC' : selectedIbanCurrency}',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: CustomColor.black.withValues(alpha: 0.4),
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _acceptTerms = !_acceptTerms;
                              });
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: _acceptTerms
                                    ? CustomColor.primaryColor
                                    : CustomColor.whiteColor,
                                border: Border.all(
                                  color: _acceptTerms
                                      ? CustomColor.primaryColor
                                      : const Color(0xFF798187),
                                  width: 1.5,
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              width: 18,
                              height: 18,
                              child: _acceptTerms
                                  ? const Icon(
                                      Icons.check,
                                      color: Colors.white,
                                      size: 14,
                                    )
                                  : null,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 5),
                            child: RichText(
                              text: TextSpan(
                                text: 'I have read the ',
                                style: GoogleFonts.inter(
                                    color: CustomColor.black.withValues(alpha: 0.6),
                                  fontSize: 14,
                                  fontWeight: FontWeight.normal,
                                  height: 1,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'terms and agreement',
                                    style: GoogleFonts.inter(
                                        color: CustomColor.black.withValues(alpha: 0.6),
                                      fontSize: 14,
                                      fontWeight: FontWeight.normal,
                                      height: 1,
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () async {
                                        final url = state.buyMasterNodeModel
                                                ?.termsCondition ??
                                            '';
                                        if (url.isEmpty) return;
                                        if (await canLaunchUrl(Uri.parse(url))) {
                                          await launchUrl(Uri.parse(url));
                                        } else {
                                          CustomToast.showError(context,
                                              'Sorry!', 'Could not launch');
                                        }
                                      },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 20, bottom: 8),
                        child: PrimaryButtonWidget(
                          onPressed: _acceptTerms &&
                                  (_formKey.currentState?.validate() ?? false) &&
                                  ibanId != null &&
                                  _selectedDevice?.id != null
                              ? () {
                                  if (_formKey.currentState!.validate()) {
                                    if (kDebugMode) {
                                      Navigator.push(
                                        context,
                                        PageTransition(
                                          type: PageTransitionType.scale,
                                          alignment: Alignment.center,
                                          isIos: true,
                                          duration:
                                              const Duration(microseconds: 500),
                                          child: BuyCdguMasternodeInputAddressScreen(
                                            deviceId: _selectedDevice?.id ?? '',
                                            numberOfNode:
                                                _selectedValue.toString(),
                                            ibanId: ibanId!,
                                          ),
                                        ),
                                      );
                                    } else {
                                      if (userAvailableBalance < payableAmount) {
                                        CustomToast.showError(context, 'Sorry!',
                                            'Insufficient balance');
                                      } else {
                                        Navigator.push(
                                          context,
                                          PageTransition(
                                            type: PageTransitionType.scale,
                                            alignment: Alignment.center,
                                            isIos: true,
                                            duration: const Duration(
                                                microseconds: 500),
                                            child:
                                                BuyCdguMasternodeInputAddressScreen(
                                              deviceId: _selectedDevice?.id ?? '',
                                              numberOfNode:
                                                  _selectedValue.toString(),
                                              ibanId: ibanId!,
                                            ),
                                          ),
                                        );
                                      }
                                    }
                                  }
                                }
                              : null,
                          buttonText: 'Pay',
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
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              color: CustomColor.black,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: GoogleFonts.inter(
                color: CustomColor.black.withValues(alpha: 0.7),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
