import 'dart:math' as math;

import 'package:gptbanqbusiness/Models/cdg/cdgu_qr_code_model.dart';
import 'package:gptbanqbusiness/Screens/investment/bloc/investment_bloc.dart';
import 'package:gptbanqbusiness/cutom_weidget/cutom_progress_bar.dart';
import 'package:gptbanqbusiness/utils/assets.dart';
import 'package:gptbanqbusiness/widgets/custom_image_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../utils/input_fields/custom_color.dart';
import '../../../widgets/buttons/default_back_button_widget.dart';
import '../../../widgets/buttons/primary_button_widget.dart';
import '../../../widgets/success/success_widget.dart';
import '../../../widgets/toast/custom_toast.dart';

class ActiveCdguDeviceScreen extends StatefulWidget {
  const ActiveCdguDeviceScreen({super.key});

  @override
  State<ActiveCdguDeviceScreen> createState() => _ActiveCdguDeviceScreenState();
}

class _ActiveCdguDeviceScreenState extends State<ActiveCdguDeviceScreen> {
  final InvestmentBloc _investmentBloc = InvestmentBloc();
  final TextEditingController _qrScanController = TextEditingController();

  @override
  void dispose() {
    _qrScanController.dispose();
    _investmentBloc.close();
    super.dispose();
  }

  void _openBottomSheet(
    BuildContext context, {
    required String activationId,
    required String activationFee,
    required String coin,
  }) {
    debugPrint(
        '[CDGU][QR] Open bottom sheet | activationId=$activationId | fee=$activationFee | coin=$coin | serial=${_qrScanController.text}');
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
            height: MediaQuery.of(context).size.height * 0.44,
            child: ActiveCdguMasternodeSheet(
              qrCodeData: _qrScanController.text,
              investmentBloc: _investmentBloc,
              activationId: activationId,
              activationFee: activationFee,
              coin: coin,
            ),
          ),
        );
      },
    );
  }

  Future<void> _scanAndOpenSheet() async {
    final scanned = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const _CdguQrScanScreen()),
    );

    if ((scanned ?? '').trim().isEmpty) return;
    if (!mounted) return;

    setState(() {
      _qrScanController.text = scanned!.trim();
    });

    final waitForQrResult = _investmentBloc.stream.firstWhere((state) {
      final s = state.cdguQrCodeModel?.status;
      return s == 0 || s == 1;
    });

    /// Validate QR code first
    debugPrint('[CDGU][QR] Validate request | serial=${_qrScanController.text}');
    _investmentBloc.add(CdgUsdcQrCodeEvent(serialNumber: _qrScanController.text));

    try {
      final nextState = await waitForQrResult;
      if (!mounted) return;

      final qrModel = nextState.cdguQrCodeModel;
      debugPrint(
          '[CDGU][QR] Validate response | status=${qrModel?.status} | message=${qrModel?.message} | cdgu_id=${qrModel?.cdguId} | fee=${qrModel?.activateFee} | coin=${qrModel?.coin}');
      if (qrModel?.status == 1) {
        _openBottomSheet(
          context,
          activationId: _resolveCdguId(qrModel),
          activationFee: qrModel?.activateFee ?? '0.00',
          coin: qrModel?.coin ?? 'USDC',
        );
      } else {
        CustomToast.showError(
          context,
          'Sorry!',
          qrModel?.message ?? 'Invalid QR Code',
        );
      }
    } catch (_) {
      if (!mounted) return;
      debugPrint('[CDGU][QR] Validate failed | stream wait error');
      CustomToast.showError(
        context,
        'Error',
        'Failed to validate QR code',
      );
    }
  }

  String _resolveCdguId(CdguQrCodeModel? model) {
    return model?.cdguId?.trim() ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      resizeToAvoidBottomInset: true,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: PrimaryButtonWidget(
            onPressed: _scanAndOpenSheet,
            buttonText: 'Continue',
          ),
        ),
      ),
      body: BlocBuilder(
        bloc: _investmentBloc,
        builder: (context, InvestmentState state) {
          return SafeArea(
            child: ProgressHUD(
              inAsyncCall: state.isloading,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 30,
                      bottom: 16,
                    ),
                    child: ConstrainedBox(
                      constraints:
                          BoxConstraints(minHeight: constraints.maxHeight),
                      child: IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _appBarSection(context),
                            const SizedBox(height: 10),
                            Text(
                              'Activate your CDG USDC Device',
                              textAlign: TextAlign.left,
                              style: GoogleFonts.inter(
                                color: CustomColor.black,
                                fontSize: 22,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              'it will only take about 1 minutes',
                              textAlign: TextAlign.left,
                              style: GoogleFonts.inter(
                                color: CustomColor.primaryInputHintBorderColor,
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Container(
                              alignment: Alignment.center,
                              margin: const EdgeInsets.symmetric(vertical: 5),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 10),
                              decoration: BoxDecoration(
                                color: CustomColor.whiteColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: CustomColor.primaryInputHintBorderColor,
                                ),
                              ),
                              child: InkWell(
                                onTap: _scanAndOpenSheet,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          CustomImageWidget(
                                            imagePath: StaticAssets.selfie,
                                            imageType: 'svg',
                                            height: 25,
                                          ),
                                          const SizedBox(width: 5),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'QR Code',
                                                  style: GoogleFonts.inter(
                                                    color: CustomColor.black,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                                Text(
                                                  'take the qrcode under the device',
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: GoogleFonts.inter(
                                                    color: CustomColor
                                                        .primaryInputHintBorderColor,
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ),
                                              ],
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
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 4, horizontal: 5),
                                  child: CustomImageWidget(
                                    imagePath: StaticAssets.info,
                                    imageType: 'svg',
                                    height: 13,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    'We need make sure your detail match with QR. We will keep your data secure and confidential.',
                                    textAlign: TextAlign.start,
                                    style: GoogleFonts.inter(
                                      color: const Color(0xff393939),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 50),
                            Container(
                              alignment: Alignment.center,
                              margin: const EdgeInsets.symmetric(vertical: 5),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 10),
                              decoration: BoxDecoration(
                                color: CustomColor.whiteColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: CustomColor.primaryInputHintBorderColor,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CustomImageWidget(
                                    imagePath: StaticAssets.qrScan,
                                    imageType: 'svg',
                                    height: 25,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    'verification code',
                                    style: GoogleFonts.inter(
                                      color: CustomColor.black,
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
            ),
          );
        },
      ),
    );
  }

  Widget _appBarSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 30, top: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          DefaultBackButtonWidget(onTap: () {
            Navigator.pop(context);
          }),
          Text(
            'Active CDG USDC',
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
}

class ActiveCdguMasternodeSheet extends StatefulWidget {
  const ActiveCdguMasternodeSheet({
    super.key,
    required this.qrCodeData,
    required this.investmentBloc,
    required this.activationId,
    required this.activationFee,
    required this.coin,
  });

  final String qrCodeData;
  final InvestmentBloc investmentBloc;
  final String activationId;
  final String activationFee;
  final String coin;

  @override
  State<ActiveCdguMasternodeSheet> createState() =>
      _ActiveCdguMasternodeSheetState();
}

class _ActiveCdguMasternodeSheetState extends State<ActiveCdguMasternodeSheet> {
  bool isAccepted = false;

  String activationFee = '';
  String coin = '';
  String activationId = '';

  @override
  void initState() {
    super.initState();
    activationId = widget.activationId;
    activationFee = widget.activationFee;
    coin = widget.coin;
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener(
      bloc: widget.investmentBloc,
      listener: (context, InvestmentState state) {
        if (state.cdguQrCodeModel?.status == 1) {
          activationFee = state.cdguQrCodeModel!.activateFee ?? '';
          coin = state.cdguQrCodeModel!.coin ?? '';
          activationId = state.cdguQrCodeModel!.cdguId ?? '';
        } else if (state.cdguQrCodeModel?.status == 0) {
          CustomToast.showError(
            context,
            'Sorry!',
            state.cdguQrCodeModel!.message ?? 'Failed',
          );
        }

        if (state.statusModel?.status == 1) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (ctx) => SuccessWidget(
                imageType: SuccessImageType.success,
                title: 'Activation Success',
                subTitle: state.statusModel!.message ?? 'Success',
                btnText: 'Home',
                onTap: () {
                  Navigator.pushNamedAndRemoveUntil(
                      ctx, 'dashboard', (route) => false);
                },
                disableButton: false,
              ),
            ),
            (route) => false,
          );
        } else if (state.statusModel?.status == 0) {
          CustomToast.showError(
            context,
            'Sorry!',
            state.statusModel!.message ?? 'Failed',
          );
        }
      },
      child: BlocBuilder(
        bloc: widget.investmentBloc,
        builder: (context, InvestmentState state) {
          return Container(
            height: 220,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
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
                          child: Container(
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: CustomImageWidget(
                              imagePath: StaticAssets.xClose,
                              imageType: 'svg',
                              height: 26,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 10),
                          child: Text(
                            'Active Now',
                            textAlign: TextAlign.left,
                            style: GoogleFonts.inter(
                              color: CustomColor.black,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              height: 1,
                            ),
                          ),
                        ),
                        const SizedBox(width: 20),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        color: CustomColor.hubContainerBgColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Activation Fee',
                            style: GoogleFonts.inter(
                              color: CustomColor.black,
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '$activationFee $coin',
                            style: GoogleFonts.inter(
                              color: CustomColor.black.withValues(alpha: 0.6),
                              fontWeight: FontWeight.w400,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.only(left: 5),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () =>
                                setState(() => isAccepted = !isAccepted),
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
                                      color: Colors.white, size: 18)
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'I accept the Terms and Conditions',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: isAccepted
                                    ? CustomColor.black
                                    : Colors.grey,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    PrimaryButtonWidget(
                      onPressed: isAccepted
                          ? () {
                              if (activationId.isNotEmpty) {
                                widget.investmentBloc.add(CdgUsdcDeviceActiveEvent(
                                  cdguId: activationId,
                                  serialNumber: widget.qrCodeData,
                                ));
                              } else {
                                CustomToast.showError(
                                  context,
                                  'Sorry!',
                                  'Invalid QR code response.',
                                );
                              }
                            }
                          : null,
                      buttonText: 'Pay',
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

class _CdguQrScanScreen extends StatefulWidget {
  const _CdguQrScanScreen();

  @override
  State<_CdguQrScanScreen> createState() => _CdguQrScanScreenState();
}

class _CdguQrScanScreenState extends State<_CdguQrScanScreen>
    with SingleTickerProviderStateMixin {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode],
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
    } catch (_) {}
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
            MobileScanner(
              controller: _controller,
              onDetect: (capture) {
                if (capture.barcodes.isEmpty) return;

                final barcode = capture.barcodes.first;
                if (barcode.format != BarcodeFormat.qrCode) return;

                final raw = barcode.rawValue;
                if (raw == null || raw.trim().isEmpty) return;

                _returnOnce(raw.trim());
              },
            ),
            Positioned.fill(
              child: CustomPaint(
                painter: _CdguScannerOverlayPainter(
                  cutOutSize: cutOutSize,
                  borderRadius: 16,
                ),
              ),
            ),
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
                  child: Text(
                    'Place the QR code inside the frame',
                    style: GoogleFonts.inter(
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

class _CdguScannerOverlayPainter extends CustomPainter {
  final double cutOutSize;
  final double borderRadius;

  _CdguScannerOverlayPainter({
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
        RRect.fromRectAndRadius(cutOutRect, Radius.circular(borderRadius)),
      );

    final overlayPath =
        Path.combine(PathOperation.difference, backgroundPath, cutOutPath);
    canvas.drawPath(overlayPath, overlayPaint);

    final cornerPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    const double cornerLen = 24;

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
  bool shouldRepaint(covariant _CdguScannerOverlayPainter oldDelegate) {
    return oldDelegate.cutOutSize != cutOutSize ||
        oldDelegate.borderRadius != borderRadius;
  }
}
