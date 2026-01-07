import 'dart:math' as math;

import 'package:gptbanqbusiness/Screens/investment/bloc/investment_bloc.dart';
import 'package:gptbanqbusiness/utils/assets.dart';
import 'package:gptbanqbusiness/widgets/custom_image_widget.dart';
import 'package:dropdown_textfield/dropdown_textfield.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../Models/cdg/cdg_accounts_model.dart';
import '../../../l10n/app_localizations.dart';
import '../../../translation/dyn_text.dart';
import '../../../utils/input_fields/custom_color.dart';
import '../../../widgets/buttons/default_back_button_widget.dart';
import '../../../widgets/buttons/primary_button_widget.dart';
import '../../../widgets/custom_loading/cutom_progress_bar.dart';
import '../../../widgets/main/default_dropdown_field_with_title_widget.dart';
import '../../../widgets/success/success_widget.dart';
import '../../../widgets/toast/custom_toast.dart';

class ActiveCdgDeviceScreen extends StatefulWidget {
  const ActiveCdgDeviceScreen({super.key});

  @override
  State<ActiveCdgDeviceScreen> createState() => _ActiveCdgDeviceScreenState();
}

class _ActiveCdgDeviceScreenState extends State<ActiveCdgDeviceScreen> {
  final InvestmentBloc _investmentBloc = InvestmentBloc();
  final TextEditingController _qrScanController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      resizeToAvoidBottomInset: true,

      /// Bottom action button
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: PrimaryButtonWidget(
            onPressed: () async {
              final scanned = await Navigator.push<String>(
                context,
                MaterialPageRoute(builder: (_) => const _QrScanScreen()),
              );

              setState(() {
                _qrScanController.text = (scanned ?? '').trim();
                if (_qrScanController.text.isNotEmpty) {
                  _openBottomSheet(context);
                }
              });
            },


            buttonText: t.continueText,
          ),
        ),
      ),

      body: BlocBuilder(
        bloc: _investmentBloc,
        builder: (context, InvestmentState state) {
          return SafeArea(
            child: ProgressHUD(
              inAsyncCall: state.isloading,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 30, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _appBarSection(context, t),
                    const SizedBox(height: 10),
                    DynText(
                      t.activateCdgDevice,
                      style: GoogleFonts.inter(
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    DynText(
                      t.activationTime,
                      style: GoogleFonts.inter(
                        color: CustomColor.primaryInputHintBorderColor,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 20),

                    /// QR Scan Card
                    _qrScanCard(context, t),

                    const SizedBox(height: 10),

                    /// Info text
                    Row(
                      children: [
                        CustomImageWidget(
                          imagePath: StaticAssets.info,
                          imageType: 'svg',
                          height: 13,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: DynText(
                            t.qrPrivacyInfo,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xff393939),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 50),

                    /// Verification
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: CustomColor.whiteColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: CustomColor.primaryInputHintBorderColor,
                        ),
                      ),
                      child: Row(
                        children: [
                          CustomImageWidget(
                            imagePath: StaticAssets.qrScan,
                            imageType: 'svg',
                            height: 25,
                          ),
                          const SizedBox(width: 5),
                          DynText(
                            t.verificationCode,
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Image.asset(
                        StaticAssets.cdgDeviceInvisible,
                        fit: BoxFit.contain,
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

  /// App Bar
  Widget _appBarSection(BuildContext context, AppLocalizations t) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 30, top: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          DefaultBackButtonWidget(
            onTap: () => Navigator.pop(context),
          ),
          DynText(
            t.activeCdg,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 20),
        ],
      ),
    );
  }

  /// QR Scan Card
  Widget _qrScanCard(BuildContext context, AppLocalizations t) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: CustomColor.whiteColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: CustomColor.primaryInputHintBorderColor,
        ),
      ),
      child: InkWell(
        onTap: () async {
          final scanned = await Navigator.push<String>(
            context,
            MaterialPageRoute(builder: (_) => const _QrScanScreen()),
          );

          setState(() {
            _qrScanController.text = (scanned ?? '').trim();
            if (_qrScanController.text.isNotEmpty) {
              _openBottomSheet(context);
            }
          });
        },

        child: Row(
          children: [
            CustomImageWidget(
              imagePath: StaticAssets.selfie,
              imageType: 'svg',
              height: 25,
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DynText(
                    t.qrCode,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  DynText(
                    t.scanQrHint,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: CustomColor.primaryInputHintBorderColor,
                    ),
                  ),
                ],
              ),
            ),
            CustomImageWidget(
              imagePath: StaticAssets.arrowRight,
              imageType: 'svg',
              height: 20,
            ),
          ],
        ),
      ),
    );
  }

  void _openBottomSheet(BuildContext context) {
    showModalBottomSheet(
      useSafeArea: true,
      context: context,
      isScrollControlled: true,
      elevation: 5,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.5,
            child: ActiveMasternodeSheet(
              qrCodeData: _qrScanController.text,
            ),
          ),
        );
      },
    );
  }
}

class ActiveMasternodeSheet extends StatefulWidget {
  ActiveMasternodeSheet({super.key, required this.qrCodeData});

  String qrCodeData;

  @override
  State<ActiveMasternodeSheet> createState() => _ActiveMasternodeSheetState();
}

class _ActiveMasternodeSheetState extends State<ActiveMasternodeSheet> {
  final InvestmentBloc _investmentBloc = InvestmentBloc();
  final GlobalKey<FormState> _activeNFormKey = GlobalKey<FormState>();
  final TextEditingController _activeNumberController = TextEditingController();
  bool isButtonEnabled = false;
  bool isAccepted = false;

  final SingleValueDropDownController _ibanAccountDropDownController =
      SingleValueDropDownController();
  String selectedIban = '';
  String selectedIbanCurrency = '';
  dynamic ratePrince;
  double payableAmount = 0.00;
  String? ibanId;

  String activationFee = "";
  String coin = "";
  String cdgId = "";

  @override
  void initState() {
    super.initState();
    _investmentBloc.add(CdgQrCodeEvent(serialNumber: widget.qrCodeData));
    _investmentBloc.add(CdgActiveEvent(type: 'cdg-activate'));

    _activeNumberController.addListener(_checkFormValidity);
  }

  void _checkFormValidity() {
    setState(() {
      isButtonEnabled = _activeNumberController.text.isNotEmpty;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return BlocListener(
      bloc: _investmentBloc,
      listener: (context, InvestmentState state) {
        if (state.cdgQrCodeModel?.status == 1) {
          activationFee = state.cdgQrCodeModel!.activateFee ?? "";
          coin = state.cdgQrCodeModel!.coin ?? "";
          cdgId = state.cdgQrCodeModel!.cdgId ?? "";
        } else if (state.cdgQrCodeModel?.status == 0) {
          CustomToast.showError(
            context,
            t.sorryTitle,
            state.cdgQrCodeModel!.message ?? t.failed,
          );
        }

        if (state.cdgAccountsModel?.status == 0) {
          CustomToast.showError(
            context,
            t.sorryTitle,
            state.cdgAccountsModel!.message ?? t.failed,
          );
        }

        if (state.statusModel?.status == 1) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (ctx) => SuccessWidget(
                imageType: SuccessImageType.success,
                title: t.activationSuccess,
                subTitle: state.statusModel!.message ?? t.success,
                btnText: t.home,
                onTap: () {
                  Navigator.pushNamedAndRemoveUntil(
                      ctx, "dashboard", (route) => false);
                },
                disableButton: false,
              ),
            ),
            (route) => false,
          );
        } else if (state.statusModel?.status == 0) {
          CustomToast.showError(
            context,
            t.sorryTitle,
            state.statusModel!.message ?? t.failed,
          );
        }
      },
      child: BlocBuilder(
        bloc: _investmentBloc,
        builder: (context, InvestmentState state) {
          return Container(
            height: 260,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            width: MediaQuery.of(context).size.width,
            decoration: const BoxDecoration(
              color: CustomColor.scaffoldBg,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              border: Border(
                top: BorderSide(color: Color(0xff797777), width: 1),
              ),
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
                        InkWell(
                          onTap: () => Navigator.pop(context),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: CustomImageWidget(
                              imagePath: StaticAssets.xClose,
                              imageType: 'svg',
                              height: 26,
                            ),
                          ),
                        ),
                        DynText(
                          t.activeNow,
                          style: GoogleFonts.inter(
                            color: CustomColor.black,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 20),
                      ],
                    ),
                    Form(
                      key: _activeNFormKey,
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: CustomColor.hubContainerBgColor,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                DynText(
                                  t.activationFee,
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                DynText(
                                  "$activationFee $coin",
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: CustomColor.black.withValues(alpha:0.6),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if ((state.cdgAccountsModel?.cdgIbanInfo
                                      ?.isNotEmpty ??
                                  false) ==
                              true)
                            DefaultDropDownFieldWithTitleWidget(
                              controller: _ibanAccountDropDownController,
                              title: t.payWith,
                              hint: t.select,
                              dropDownItemCount:
                                  state.cdgAccountsModel?.cdgIbanInfo?.length ??
                                      0,
                              dropDownList:
                                  (state.cdgAccountsModel?.cdgIbanInfo ?? [])
                                      .map<DropDownValueModel>(
                                          (CdgIbaninfo iban) {
                                return DropDownValueModel(
                                  name: iban.showlabel ?? '',
                                  value: iban,
                                );
                              }).toList(),
                              onChanged: (val) {
                                setState(() {
                                  selectedIban =
                                      (val as DropDownValueModel).value?.ibanId;
                                  ibanId = val.value.ibanId;
                                  selectedIbanCurrency =
                                      val.value.currency ?? '';
                                });
                              },
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => setState(() => isAccepted = !isAccepted),
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: isAccepted
                                  ? CustomColor.primaryColor
                                  : Colors.transparent,
                              border: Border.all(
                                color: isAccepted
                                    ? CustomColor.primaryColor
                                    : Colors.grey,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: isAccepted
                                ? const Icon(Icons.check,
                                    size: 18, color: Colors.white)
                                : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: DynText(
                            t.acceptTerms,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color:
                                  isAccepted ? CustomColor.black : Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    PrimaryButtonWidget(
                      onPressed: isAccepted
                          ? () {
                              if (_activeNFormKey.currentState?.validate() ??
                                  false) {
                                if (ibanId != null &&
                                    (state.cdgQrCodeModel?.cdgId?.isNotEmpty ??
                                        false)) {
                                  _investmentBloc.add(CdgDeviceActiveEvent(
                                    ibanId: ibanId!,
                                    cdgId: state.cdgQrCodeModel!.cdgId!,
                                    serialNumber: widget.qrCodeData,
                                  ));
                                } else {
                                  CustomToast.showError(
                                    context,
                                    t.sorryTitle,
                                    t.selectAccountFirst,
                                  );
                                }
                              }
                            }
                          : null,
                      buttonText: t.pay,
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

class TermsContent extends StatefulWidget {
  final termsData;
  bool isAccepted;
  final ValueChanged<bool> onAcceptedChanged;
  final VoidCallback onSubmit;

  TermsContent({
    this.termsData,
    required this.isAccepted,
    required this.onAcceptedChanged,
    required this.onSubmit,
    super.key,
  });

  @override
  State<TermsContent> createState() => _TermsContentState();
}

class _TermsContentState extends State<TermsContent> {
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return StatefulBuilder(
      builder: (context, setState) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.74,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          widget.isAccepted = !widget.isAccepted;
                          widget.onAcceptedChanged(widget.isAccepted);
                        });
                      },
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: widget.isAccepted
                              ? CustomColor.primaryColor
                              : Colors.transparent,
                          border: Border.all(
                            color: CustomColor.primaryColor,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: widget.isAccepted
                            ? const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 18,
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DynText(
                        t.acceptTerms,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.black.withValues(alpha:0.8),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                /// Submit Button
                PrimaryButtonWidget(
                  onPressed: widget.isAccepted ? widget.onSubmit : null,
                  buttonText: t.submit,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _QrScanScreen extends StatefulWidget {
  const _QrScanScreen();

  @override
  State<_QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<_QrScanScreen>
    with SingleTickerProviderStateMixin {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  bool _popped = false;
  bool _torchOn = false;

  late final AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _returnOnce(String value) {
    if (_popped) return;
    _popped = true;
    Navigator.pop(context, value);
  }

  Future<void> _toggleTorch() async {
    try {
      await _controller.toggleTorch();
      setState(() => _torchOn = !_torchOn);
    } catch (_) {
      // Torch may not be available on some devices; ignore.
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final double cutOutSize = math.min(size.width * 0.72, 280);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            /// Camera
            MobileScanner(
              controller: _controller,
              onDetect: (capture) {
                if (capture.barcodes.isEmpty) return;
                final raw = capture.barcodes.first.rawValue;
                if (raw == null || raw.trim().isEmpty) return;
                _returnOnce(raw.trim());
              },
            ),

            /// Overlay with scan window
            Positioned.fill(
              child: CustomPaint(
                painter: _ScannerOverlayPainter(
                  cutOutSize: cutOutSize,
                  borderRadius: 16,
                ),
              ),
            ),

            /// Scan line animation
            Positioned.fill(
              child: Center(
                child: SizedBox(
                  width: cutOutSize,
                  height: cutOutSize,
                  child: AnimatedBuilder(
                    animation: _animController,
                    builder: (_, __) {
                      final dy = _animController.value * (cutOutSize - 6);
                      return Stack(
                        children: [
                          Positioned(
                            top: dy,
                            left: 0,
                            right: 0,
                            child: Container(
                              height: 2,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.85),
                                boxShadow: [
                                  BoxShadow(
                                    blurRadius: 12,
                                    spreadRadius: 2,
                                    color: Colors.white.withValues(alpha: 0.25),
                                  )
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),

            /// Top controls: back + flash
            Positioned(
              top: 8,
              left: 8,
              right: 8,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _circleButton(
                    icon: Icons.arrow_back,
                    onTap: () => Navigator.pop(context),
                  ),
                  _circleButton(
                    icon: _torchOn ? Icons.flash_on : Icons.flash_off,
                    onTap: _toggleTorch,
                  ),
                ],
              ),
            ),

            /// Bottom hint
            Positioned(
              left: 0,
              right: 0,
              bottom: 24,
              child: Center(
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const DynText(
                    'Place the QR code inside the frame',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.45),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}

class _ScannerOverlayPainter extends CustomPainter {
  final double cutOutSize;
  final double borderRadius;

  _ScannerOverlayPainter({
    required this.cutOutSize,
    required this.borderRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final overlayPaint = Paint()..color = Colors.black.withValues(alpha: 0.55);

    final cutOutRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: cutOutSize,
      height: cutOutSize,
    );

    final backgroundPath = Path()..addRect(Offset.zero & size);
    final cutOutPath = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          cutOutRect,
          Radius.circular(borderRadius),
        ),
      );

    final overlayPath =
    Path.combine(PathOperation.difference, backgroundPath, cutOutPath);
    canvas.drawPath(overlayPath, overlayPaint);

    final cornerPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    const double cornerLen = 24;

    // Top-left
    canvas.drawPath(
      Path()
        ..moveTo(cutOutRect.left, cutOutRect.top + cornerLen)
        ..lineTo(cutOutRect.left, cutOutRect.top + borderRadius)
        ..quadraticBezierTo(
          cutOutRect.left,
          cutOutRect.top,
          cutOutRect.left + borderRadius,
          cutOutRect.top,
        )
        ..lineTo(cutOutRect.left + cornerLen, cutOutRect.top),
      cornerPaint,
    );

    // Top-right
    canvas.drawPath(
      Path()
        ..moveTo(cutOutRect.right - cornerLen, cutOutRect.top)
        ..lineTo(cutOutRect.right - borderRadius, cutOutRect.top)
        ..quadraticBezierTo(
          cutOutRect.right,
          cutOutRect.top,
          cutOutRect.right,
          cutOutRect.top + borderRadius,
        )
        ..lineTo(cutOutRect.right, cutOutRect.top + cornerLen),
      cornerPaint,
    );

    // Bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(cutOutRect.left, cutOutRect.bottom - cornerLen)
        ..lineTo(cutOutRect.left, cutOutRect.bottom - borderRadius)
        ..quadraticBezierTo(
          cutOutRect.left,
          cutOutRect.bottom,
          cutOutRect.left + borderRadius,
          cutOutRect.bottom,
        )
        ..lineTo(cutOutRect.left + cornerLen, cutOutRect.bottom),
      cornerPaint,
    );

    // Bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(cutOutRect.right - cornerLen, cutOutRect.bottom)
        ..lineTo(cutOutRect.right - borderRadius, cutOutRect.bottom)
        ..quadraticBezierTo(
          cutOutRect.right,
          cutOutRect.bottom,
          cutOutRect.right,
          cutOutRect.bottom - borderRadius,
        )
        ..lineTo(cutOutRect.right, cutOutRect.bottom - cornerLen),
      cornerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ScannerOverlayPainter oldDelegate) {
    return oldDelegate.cutOutSize != cutOutSize ||
        oldDelegate.borderRadius != borderRadius;
  }
}
