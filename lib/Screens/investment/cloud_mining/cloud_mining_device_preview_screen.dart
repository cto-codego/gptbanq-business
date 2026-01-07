import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/app_localizations.dart'; // <-- added
import '../../../translation/dyn_text.dart';
import '../../../widgets/custom_loading/cutom_progress_bar.dart';
import '../../../utils/assets.dart';
import '../../../utils/input_fields/custom_color.dart';
import '../../../widgets/buttons/primary_button_widget.dart';
import '../../../widgets/custom_image_widget.dart';
import '../../../widgets/toast/custom_toast.dart';

import '../../../widgets/main/default_dropdown_field_with_title_widget.dart';
import '../bloc/investment_bloc.dart';
import '../models/cloud_mining_device_preview_model.dart';

import 'package:dropdown_textfield/dropdown_textfield.dart';

class CloudMiningDevicePreviewScreen extends StatefulWidget {
  const CloudMiningDevicePreviewScreen({
    super.key,
    required this.deviceId,
  });

  final String deviceId;

  @override
  State<CloudMiningDevicePreviewScreen> createState() =>
      _CloudMiningDevicePreviewScreenState();
}

class _CloudMiningDevicePreviewScreenState
    extends State<CloudMiningDevicePreviewScreen> {
  final InvestmentBloc _investmentBloc = InvestmentBloc();

  final _payCtrl = SingleValueDropDownController();
  PayFrom? _selectedPayFrom;
  int _qty = 1;

  PreviewMachine? _machine;
  List<int> _qtyOpts = const [1];
  List<PayFrom> _payList = const <PayFrom>[];

  DevicePreview? get _device => _machine?.preview;

  String get _symbol => (_machine?.symbol ?? '').trim();

  @override
  void initState() {
    super.initState();
    _investmentBloc
        .add(CloudMiningDevicePreviewEvent(deviceId: widget.deviceId));
  }

  @override
  void dispose() {
    _investmentBloc.close();
    super.dispose();
  }

  String _mulByIntPreserveScale(String? s, int qty) {
    if (qty <= 0) return '0';
    final raw = (s ?? '0').trim().replaceAll(',', '');
    if (raw.isEmpty) return '0';

    final neg = raw.startsWith('-');
    final n = neg ? raw.substring(1) : raw;

    final parts = n.split('.');
    final whole = parts[0].isEmpty ? '0' : parts[0];
    final frac = parts.length > 1 ? parts[1] : '';
    final scale = frac.length;

    final digits = (whole + frac);
    final bi = BigInt.parse(digits.isEmpty ? '0' : digits);
    final prod = bi * BigInt.from(qty);

    var rs = prod.toString();
    if (scale > 0) {
      if (rs.length <= scale) {
        rs = rs.padLeft(scale + 1, '0');
      }
      final i = rs.length - scale;
      rs = '${rs.substring(0, i)}.${rs.substring(i)}';
    }
    if (neg && rs != '0' && !rs.startsWith('-')) rs = '-$rs';
    return rs;
  }

  String _withSym(String s) => _symbol.isEmpty ? s : '$s $_symbol';

  String get _unitTotalPayStr => _device?.totalPay ?? '0';

  String get _grandTotalStr => _mulByIntPreserveScale(_unitTotalPayStr, _qty);

  String? _mulOrDash(String? s) {
    final raw = (s ?? '').trim();
    if (raw.isEmpty) return '-';
    final clean = raw.replaceAll(',', '');
    final numeric = RegExp(r'^-?\d+(\.\d+)?$');
    if (!numeric.hasMatch(clean)) return '-';
    return _mulByIntPreserveScale(clean, _qty);
  }

  String _sym(String? s) =>
      _symbol.isEmpty ? (s ?? '-') : '${s ?? '-'} $_symbol';

  bool get _canProceed => _selectedPayFrom != null && _device != null;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!; // <-- added

    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      body: SafeArea(
        child: BlocListener(
          bloc: _investmentBloc,
          listener: (context, InvestmentState state) {
            final m = state.cloudMiningDevicePreviewModel;
            if (m?.status == 1) {
              setState(() {
                _machine = m!.machine;
                _qtyOpts = (m.quantity == null || m.quantity!.isEmpty)
                    ? const [1]
                    : m.quantity!;
                _payList = m.payFrom ?? const <PayFrom>[];
                if (_qtyOpts.isNotEmpty && !_qtyOpts.contains(_qty)) {
                  _qty = _qtyOpts.first;
                }
              });
            } else if (m?.status == 0) {
              CustomToast.showError(
                context,
                t.toastSorry, // <-- localized
                m?.message ?? t.errorUnknown, // <-- localized
              );
              Navigator.pop(context);
            }

            if (state.statusModel?.status == 1) {
              CustomToast.showSuccess(
                context,
                t.toastSuccess, // <-- localized
                state.statusModel?.message ?? t.toastSuccess,
              );
              Navigator.pushNamedAndRemoveUntil(
                  context, 'cloudMiningDashboardScreen', (r) => false);
            } else if (state.statusModel?.status == 0) {
              CustomToast.showError(
                context,
                t.toastSorry, // <-- localized
                state.statusModel?.message ?? t.errorUnknown,
              );
              Navigator.pop(context);
            }
          },
          child: BlocBuilder(
            bloc: _investmentBloc,
            builder: (context, InvestmentState state) {
              return ProgressHUD(
                inAsyncCall: state.isloading,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Column(
                    children: [
                      _appBarSection(context, t),
                      Expanded(
                        child: ListView(
                          children: [
                            Column(
                              children: [
                                _thumb(_device?.image),
                                DynText(
                                  _device?.model ?? t.labelDevice, // <-- localized fallback
                                  style: GoogleFonts.inter(
                                    color: CustomColor.black,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                DynText(
                                  _machine?.note ?? "",
                                  style: GoogleFonts.inter(
                                    color: CustomColor.primaryTextHintColor,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // ---- Quantity ----
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                DynText(
                                  t.labelQuantity, // <-- localized
                                  style: GoogleFonts.inter(
                                    color: CustomColor.black,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(
                                  width: 96,
                                  child: DropdownButtonFormField<int>(
                                    initialValue: _qty,
                                    decoration: InputDecoration(
                                      contentPadding:
                                      const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 8),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                            color: CustomColor.primaryColor),
                                      ),
                                    ),
                                    onChanged: (v) =>
                                        setState(() => _qty = v ?? 1),
                                    items: _qtyOpts
                                        .map((e) => DropdownMenuItem(
                                        value: e, child: DynText('$e')))
                                        .toList(),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            // ---- Specs ----
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: CustomColor.hubContainerBgColor,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                children: [
                                  _tile(t.specPowerKw, _device?.powerKw ?? "-"),
                                  // rate stays per kWh (do NOT multiply)
                                  _tile(t.specElectricityPerKwh,
                                      _sym(_device?.electricityCostPerKwh)),
                                  // multiply by quantity
                                  _tile(
                                      t.specDailyEnergyCost,
                                      _sym(_mulOrDash(
                                          _device?.dailyEnergyCostUsd))),
                                  _tile(
                                      t.specHashrateThs,
                                      _mulOrDash(
                                          _device?.hashrateThS) ??
                                          '-'),
                                  _tile(
                                      t.specDailyRevenue,
                                      _sym(_mulOrDash(
                                          _device?.dailyRevenueUsd))),
                                  _tile(
                                      t.specDailyNetProfit,
                                      _sym(_mulOrDash(
                                          _device?.dailyNetProfitUsd))),
                                ],
                              ),
                            ),

                            const SizedBox(height: 10),

                            // ---- Totals ----
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: CustomColor.hubContainerBgColor,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _tile(
                                    (_machine?.subTotalLabel ??
                                        t.labelMachineSubtotal), // <-- localized fallback
                                    _sym(_mulOrDash(_device?.priceMachineUsd)),
                                  ),
                                  _tile(
                                    (_machine?.electricityLabel ??
                                        t.labelElectricityUpfront), // <-- localized fallback
                                    _sym(_mulOrDash(
                                        _device?.monthlyEnergyCostUsd)),
                                  ),
                                  _tileBold(
                                    t.labelTotalPay, // <-- localized
                                    _withSym(_grandTotalStr),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 10),

                            // ---- Pay From ----
                            DefaultDropDownFieldWithTitleWidget(
                              controller: _payCtrl,
                              title: t.dropdownSelectAccount, // <-- localized
                              hint: t.dropdownHintSelectAccount, // <-- localized
                              dropDownItemCount: _payList.length,
                              dropDownList:
                              _payList.map<DropDownValueModel>((pf) {
                                final label = pf.showlabel ??
                                    pf.label ??
                                    pf.iban ??
                                    t.labelAccount; // <-- localized fallback
                                return DropDownValueModel(
                                    name: label, value: pf);
                              }).toList(),
                              onChanged: (val) {
                                final pf = (val as DropDownValueModel).value
                                as PayFrom;
                                setState(() => _selectedPayFrom = pf);
                              },
                            ),
                            const SizedBox(height: 16),

                            // ---- Proceed ----
                            PrimaryButtonWidget(
                              onPressed: _canProceed && _hasSufficientBalance()
                                  ? () {
                                _investmentBloc
                                    .add(CloudMiningOrderDeviceEvent(
                                  deviceId: widget.deviceId,
                                  ibanId:
                                  _selectedPayFrom!.ibanId.toString(),
                                  quantity: _qty.toString(),
                                ));
                              }
                                  : null,
                              buttonText: t
                                  .buttonPayAmount(_withSym(_grandTotalStr)), // <-- localized with placeholder
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  bool _hasSufficientBalance() {
    final bal = double.tryParse(_selectedPayFrom?.balance ?? '0') ?? 0.0;
    final unit = double.tryParse(_unitTotalPayStr) ?? 0.0;
    final total = unit * _qty;
    return total <= bal;
  }

  Widget _appBarSection(BuildContext context, AppLocalizations t) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.pop(context),
            child: CustomImageWidget(
              imagePath: StaticAssets.arrowNarrowLeft,
              width: 24,
              height: 24,
            ),
          ),
          const Spacer(),
          DynText(
            t.appbarOrderPreview, // <-- localized
            style: GoogleFonts.inter(
              color: CustomColor.black,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          const SizedBox(width: 24),
        ],
      ),
    );
  }

  Widget _thumb(String? url) {
    if ((url ?? '').isEmpty) {
      return Container(
        height: 86,
        width: 86,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: CustomColor.scaffoldBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: CustomColor.dashboardProfileBorderColor),
        ),
        child: const Icon(Icons.memory, size: 28),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(url!, height: 100, width: 100, fit: BoxFit.contain),
    );
  }

  Widget _tile(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: DynText(
              k,
              style: GoogleFonts.inter(
                color: CustomColor.primaryTextHintColor,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          DynText(
            v,
            style: GoogleFonts.inter(
              color: CustomColor.black,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tileBold(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: DynText(
              k,
              style: GoogleFonts.inter(
                color: CustomColor.black,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          DynText(
            v,
            style: GoogleFonts.inter(
              color: CustomColor.black,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
