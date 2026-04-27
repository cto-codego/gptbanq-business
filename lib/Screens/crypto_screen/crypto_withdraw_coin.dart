import 'dart:io';
import 'dart:math' as math;

import 'package:gptbanqbusiness/Models/Crypto_coins_model.dart';
import 'package:gptbanqbusiness/Screens/crypto_screen/bloc/crypto_bloc.dart';
import 'package:gptbanqbusiness/constant_string/User.dart';
import 'package:gptbanqbusiness/cutom_weidget/cutom_progress_bar.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:page_transition/page_transition.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../widgets/buttons/default_back_button_widget.dart';
import '../../widgets/buttons/primary_button_widget.dart';
import '../../widgets/input_fields/defult_input_field_with_title_widget.dart';
import '../../widgets/toast/custom_toast.dart';
import 'crypto_withdraw_face_verify_screen.dart';

// ignore: must_be_immutable
class SendCoinScreen extends StatefulWidget {
  String symbol, coinname, coinimage, balance, isMemoShow;
  bool isCoin;

  SendCoinScreen({
    super.key,
    required this.symbol,
    required this.coinname,
    required this.coinimage,
    required this.isCoin,
    required this.isMemoShow,
    required this.balance,
  });

  @override
  State<SendCoinScreen> createState() => _DepositScreenState();
}

class _DepositScreenState extends State<SendCoinScreen> {
  final CryptoBloc _cryptoBloc = CryptoBloc();
  final _formKey = GlobalKey<FormState>();
  bool active = false;

  final TextEditingController _amount = TextEditingController();
  final TextEditingController _address = TextEditingController();
  final TextEditingController _memoController = TextEditingController();

  int network = 0;

  List<Coin>? Eurocoin = [
    Coin(image: '', currencyName: '', currencySymbol: '', fiatBalance: '')
  ];

  Future saveandshare(Uint8List beyts) async {
    final directory = await getApplicationSupportDirectory();
    final image = File('${directory.path}/address.png');
    await image.writeAsBytes(beyts);

    final xFile = XFile(image.path);

    return await Share.shareXFiles(
      [xFile],
      subject: '',
      text: '',
    );
  }

  @override
  void initState() {
    super.initState();
    User.Screen = 'send coin';
    _cryptoBloc.add(GetnetworkEvent(symbol: widget.symbol));
  }

  @override
  void dispose() {
    _amount.dispose();
    _address.dispose();
    _memoController.dispose();
    _cryptoBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      body: BlocListener(
        bloc: _cryptoBloc,
        listener: (context, CryptoState state) async {
          if (state.cryptoWithdrawModel?.status == 0) {
            CustomToast.showError(
              context,
              "Sorry!",
              state.cryptoWithdrawModel?.message ?? "Something went wrong",
            );
          }

          if (state.cryptoWithdrawModel?.facebiometric == 1) {
            Navigator.push(
              context,
              PageTransition(
                child: CryptoWithdrawFaceVerifyScreen(
                  uniqueId: state.cryptoWithdrawModel?.uniqueId ?? "",
                  message: state.faceBioModel!.message!,
                ),
                type: PageTransitionType.fade,
                alignment: Alignment.center,
                duration: const Duration(milliseconds: 300),
                reverseDuration: const Duration(milliseconds: 200),
              ),
            );
          }
        },
        child: BlocBuilder(
          bloc: _cryptoBloc,
          builder: (context, CryptoState state) {
            final networks = state.sendNetwork?.network ?? [];

            return SafeArea(
              child: ProgressHUD(
                inAsyncCall: state.isloading,
                child: Container(
                  alignment: Alignment.topCenter,
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: ListView(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 30, top: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            DefaultBackButtonWidget(onTap: () {
                              Navigator.pop(context);
                            }),
                            Text(
                              'Withdraw',
                              style: GoogleFonts.inter(
                                color: CustomColor.black,
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 20),
                          ],
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: CustomColor.whiteColor,
                          borderRadius: BorderRadius.circular(16.0),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x14000000),
                              offset: Offset(0, 1),
                              blurRadius: 8,
                              spreadRadius: -2,
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                widget.coinimage.isEmpty
                                    ? const SizedBox.shrink()
                                    : Container(
                                        width: 48,
                                        height: 48,
                                        margin:
                                            const EdgeInsets.only(right: 10),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          image: DecorationImage(
                                            image:
                                                NetworkImage(widget.coinimage),
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.coinname,
                                      style: GoogleFonts.inter(
                                        color: CustomColor.black,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Text(
                                      widget.symbol.toUpperCase(),
                                      style: GoogleFonts.inter(
                                        color: CustomColor
                                            .inputFieldTitleTextColor,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    )
                                  ],
                                ),
                                Expanded(
                                  child: Text(
                                    widget.balance.toUpperCase(),
                                    textAlign: TextAlign.right,
                                    style: GoogleFonts.inter(
                                      color: CustomColor.black,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                )
                              ],
                            ),
                            const SizedBox(height: 15),
                          ],
                        ),
                      ),
                      Text(
                        'Select Network',
                        style: GoogleFonts.inter(
                          color: CustomColor.inputFieldTitleTextColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Container(
                        alignment: Alignment.centerLeft,
                        width: MediaQuery.of(context).size.width,
                        child: networks.isEmpty
                            ? Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                child: Text(
                                  'No networks available',
                                  style: GoogleFonts.inter(
                                    color: CustomColor.inputFieldTitleTextColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              )
                            : Wrap(
                                direction: Axis.horizontal,
                                children: [
                                  for (int i = 0; i < networks.length; i++)
                                    InkWell(
                                      onTap: () {
                                        setState(() => network = i);
                                      },
                                      child: Container(
                                        width: 100,
                                        height: 45,
                                        alignment: Alignment.center,
                                        margin: const EdgeInsets.symmetric(
                                            horizontal: 7, vertical: 10),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          color: network == i
                                              ? CustomColor.blue
                                              : CustomColor.whiteColor,
                                          border: Border.all(
                                            color: network == i
                                                ? CustomColor.blueBorder
                                                : CustomColor.whiteColor,
                                          ),
                                          boxShadow: const [
                                            BoxShadow(
                                              color: Color(0x0D000000),
                                              offset: Offset(0, 2),
                                              blurRadius: 4,
                                            ),
                                          ],
                                        ),
                                        child: Text(
                                          '${networks[i].network}',
                                          style: GoogleFonts.inter(
                                            color: network == i
                                                ? CustomColor.whiteColor
                                                : CustomColor.black,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                      ),
                      Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            DefaultInputFieldWithTitleWidget(
                              controller: _amount,
                              title: 'Amount',
                              hint: 'Enter amount',
                              isEmail: false,
                              keyboardType: TextInputType.number,
                              autofocus: false,
                              isPassword: false,
                              onChanged: (value) {
                                if (_formKey.currentState?.validate() ??
                                    false) {
                                  setState(() => active = true);
                                }
                              },
                              suffixIcon: Container(
                                width: 20,
                                alignment: Alignment.center,
                                child: InkWell(
                                  onTap: () {
                                    setState(() {
                                      _amount.text = widget.balance;
                                      active = true;
                                    });
                                  },
                                  child: Text(
                                    'Max',
                                    style: GoogleFonts.inter(
                                      color: CustomColor.black,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                              prefixIcon: Container(
                                width: 20,
                                alignment: Alignment.center,
                                child: Text(
                                  widget.symbol.toUpperCase(),
                                  style: GoogleFonts.inter(
                                    color: CustomColor.black,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                            DefaultInputFieldWithTitleWidget(
                              controller: _address,
                              title: 'Address',
                              hint: 'Enter address',
                              isEmail: false,
                              keyboardType: TextInputType.text,
                              autofocus: false,
                              isPassword: false,
                              onChanged: (value) {
                                if (_formKey.currentState?.validate() ??
                                    false) {
                                  setState(() => active = true);
                                }
                              },
                              suffixIcon: Container(
                                width: 20,
                                alignment: Alignment.center,
                                child: InkWell(
                                  onTap: () async {
                                    final scanned =
                                        await Navigator.push<String>(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const _QrScanScreen(),
                                      ),
                                    );

                                    if (scanned != null &&
                                        scanned.trim().isNotEmpty) {
                                      setState(() {
                                        _address.text = scanned.trim();
                                        active = true;
                                      });
                                    }
                                  },
                                  child: Text(
                                    'QR',
                                    style: GoogleFonts.inter(
                                      color: CustomColor.black,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (widget.isMemoShow == "1")
                              DefaultInputFieldWithTitleWidget(
                                controller: _memoController,
                                title: 'Memo',
                                hint: 'Enter memo (if required)',
                                isEmail: false,
                                keyboardType: TextInputType.text,
                                autofocus: false,
                                isPassword: false,
                                validator: (value) => null,
                                onChanged: (value) {
                                  if (_formKey.currentState?.validate() ??
                                      false) {
                                    setState(() => active = true);
                                  }
                                },
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),
                      PrimaryButtonWidget(
                        onPressed: active
                            ? () {
                                if (_formKey.currentState?.validate() ??
                                    false) {
                                  setState(() => active = false);

                                  _cryptoBloc.add(
                                    SendCoinEvent(
                                      address: _address.text,
                                      amount: _amount.text,
                                      memo: _memoController.text,
                                      currencyId: widget.symbol,
                                      network: networks.isNotEmpty
                                          ? networks[network].network
                                          : "",
                                    ),
                                  );
                                }
                              }
                            : null,
                        buttonText: 'Send',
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
  }
}

/// ✅ QR-only scanner screen
class _QrScanScreen extends StatefulWidget {
  const _QrScanScreen();

  @override
  State<_QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<_QrScanScreen>
    with SingleTickerProviderStateMixin {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode], // ✅ QR ONLY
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
                painter: _ScannerOverlayPainter(
                  cutOutSize: cutOutSize,
                  borderRadius: 16,
                ),
              ),
            ),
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
                    'Align QR code within the frame',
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

    // Top-left
    canvas.drawPath(
      Path()
        ..moveTo(cutOutRect.left, cutOutRect.top + cornerLen)
        ..lineTo(cutOutRect.left, cutOutRect.top + borderRadius)
        ..quadraticBezierTo(cutOutRect.left, cutOutRect.top,
            cutOutRect.left + borderRadius, cutOutRect.top)
        ..lineTo(cutOutRect.left + cornerLen, cutOutRect.top),
      cornerPaint,
    );

    // Top-right
    canvas.drawPath(
      Path()
        ..moveTo(cutOutRect.right - cornerLen, cutOutRect.top)
        ..lineTo(cutOutRect.right - borderRadius, cutOutRect.top)
        ..quadraticBezierTo(cutOutRect.right, cutOutRect.top, cutOutRect.right,
            cutOutRect.top + borderRadius)
        ..lineTo(cutOutRect.right, cutOutRect.top + cornerLen),
      cornerPaint,
    );

    // Bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(cutOutRect.left, cutOutRect.bottom - cornerLen)
        ..lineTo(cutOutRect.left, cutOutRect.bottom - borderRadius)
        ..quadraticBezierTo(cutOutRect.left, cutOutRect.bottom,
            cutOutRect.left + borderRadius, cutOutRect.bottom)
        ..lineTo(cutOutRect.left + cornerLen, cutOutRect.bottom),
      cornerPaint,
    );

    // Bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(cutOutRect.right - cornerLen, cutOutRect.bottom)
        ..lineTo(cutOutRect.right - borderRadius, cutOutRect.bottom)
        ..quadraticBezierTo(cutOutRect.right, cutOutRect.bottom,
            cutOutRect.right, cutOutRect.bottom - borderRadius)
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
