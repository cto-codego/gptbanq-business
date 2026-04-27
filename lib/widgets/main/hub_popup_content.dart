import 'package:gptbanqbusiness/widgets/custom_image_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import '../../Screens/crypto_screen/Crypto_screen.dart';
import '../../constant_string/User.dart';
import '../../utils/assets.dart';
import '../../utils/input_fields/custom_color.dart';
import '../buttons/primary_button_widget.dart';

class HubPopupContent extends StatefulWidget {
  const HubPopupContent({super.key});

  @override
  State<HubPopupContent> createState() => _HubPopupContentState();
}

class _HubPopupContentState extends State<HubPopupContent>
    with TickerProviderStateMixin {
  late final AnimationController _sheetCtl;
  late final AnimationController _gridCtl;
  late final Animation<double> _sheetSlide;
  late final Animation<double> _closeFade;

  @override
  void initState() {
    super.initState();
    _sheetCtl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _gridCtl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _sheetSlide = CurvedAnimation(parent: _sheetCtl, curve: Curves.easeOutExpo);
    _closeFade = CurvedAnimation(
        parent: _sheetCtl,
        curve: const Interval(0.6, 1.0, curve: Curves.easeIn));
    _sheetCtl.forward();
    _gridCtl.forward();
  }

  @override
  void dispose() {
    _sheetCtl.dispose();
    _gridCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = <_MenuItem>[
      _MenuItem(
        title: "Home",
        iconPath: StaticAssets.home,
        onTap: () => Navigator.pushNamedAndRemoveUntil(
            context, 'dashboard', (r) => false),
        visible: true,
      ),

      // Currency visible if tcCrypto==0 OR debug
      _MenuItem(
        title: "Currency",
        iconPath: StaticAssets.currencyArrow,
        visible: (User.hidepage == 0) || kDebugMode,
        onTap: () => TermsNavigator.maybeShowTermsThenNavigate(
            context: context,
            flagValue: User.tcCrypto,
            pdf: User.termsPdf,
            setAcceptedFlag: () => User.tcCrypto = 1,
            navigate: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => CryptoScreen(isCryptoCall: true)),
                ),
            directNavigate: () {
              Navigator.pushNamedAndRemoveUntil(
                  context, 'cryptoScreen', (route) => false);
            }),
      ),

      _MenuItem(
        title: "Send",
        iconPath: StaticAssets.send,
        visible: true,
        onTap: () => Navigator.pushNamedAndRemoveUntil(
            context, 'beneficiaryListScreen', (r) => false),
      ),

      // _MenuItem(
      //   title: "Pos",
      //   iconPath: StaticAssets.posIcon,
      //   visible: true,
      //   onTap: () => Navigator.pushNamedAndRemoveUntil(
      //       context, 'posDashboardScreen', (r) => false),
      // ),

      // Cards visible if isCardEu==1 OR debug
      _MenuItem(
        title: "Cards",
        iconPath: StaticAssets.cards,
        visible: (User.isCardEu == 1) || kDebugMode,
        onTap: () => Navigator.pushNamedAndRemoveUntil(
            context, 'cardScreen', (r) => false),
      ),

      // Gift Cards visible if showGc==0 OR debug
      _MenuItem(
        title: "Gift Cards",
        iconPath: StaticAssets.giftCards,
        visible: (User.showGc == 0) || kDebugMode,
        onTap: () => Navigator.pushNamedAndRemoveUntil(
            context, 'buyGiftCardScreen', (r) => false),
      ),

      _MenuItem(
        title: "Beneficiary",
        iconPath: StaticAssets.addPeople,
        visible: true,
        onTap: () => Navigator.pushNamedAndRemoveUntil(
            context, 'beneficiaryListScreen', (r) => false),
      ),
      // Investment visible if moduleinvestment==0 OR debug
      _MenuItem(
        title: "Investment",
        iconPath: StaticAssets.mianInvestmentIcon,
        // visible: (User.moduleinvestment == 0) || kDebugMode,
        visible: (User.hidepage == 0) || kDebugMode,

        onTap: () => Navigator.pushNamedAndRemoveUntil(
            context, 'investmentMenuScreen', (r) => false),
      ),
      _MenuItem(
        title: "Profile",
        iconPath: StaticAssets.profile,
        visible: true,
        onTap: () => Navigator.pushNamedAndRemoveUntil(
            context, 'profileScreen', (r) => false),
      ),
      _MenuItem(
        title: "Support ticket",
        iconPath: StaticAssets.supportTicketIcon,
        visible: (User.supportTicket == 1) || kDebugMode,
        onTap: () => Navigator.pushNamedAndRemoveUntil(
            context, 'userTicketCheckScreen', (r) => false),
      ),
    ].where((m) => m.visible).toList();

    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
          .animate(_sheetSlide),
      child: FadeTransition(
        opacity: _sheetSlide,
        child: SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            height: MediaQuery.of(context).size.height * 0.80,
            decoration: BoxDecoration(
              color: CustomColor.scaffoldBg,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 24,
                    offset: const Offset(0, -4))
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _Grabber(),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8, top: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Dashboard Menu",
                              style: GoogleFonts.inter(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w600,
                                  color: CustomColor.black)),
                          const SizedBox(width: 48),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.only(top: 8),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 14,
                          childAspectRatio: 0.92,
                        ),
                        itemCount: items.length,
                        itemBuilder: (context, i) {
                          final delay = i / (items.length.clamp(1, 12)) * 0.6;
                          return _StaggerItem(
                            controller: _gridCtl,
                            delay: delay,
                            child: _HubTile(
                              title: items[i].title,
                              imagePath: items[i].iconPath,
                              onTap: items[i].onTap,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                Positioned(
                  bottom: 0,
                  child: FadeTransition(
                    opacity: _closeFade,
                    child: InkWell(
                      onTap: () => Navigator.pop(context),
                      borderRadius: BorderRadius.circular(28),
                      child: Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: CustomColor.primaryColor,
                          boxShadow: [
                            BoxShadow(
                                color:
                                    CustomColor.primaryColor.withOpacity(0.35),
                                blurRadius: 18)
                          ],
                        ),
                        child: const _CloseIcon(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* ---------- Supporting widgets ---------- */

class _CloseIcon extends StatelessWidget {
  const _CloseIcon();

  @override
  Widget build(BuildContext context) {
    return CustomImageWidget(
        imagePath: StaticAssets.close, imageType: 'svg', height: 22);
  }
}

class _HubTile extends StatefulWidget {
  final String title;
  final String imagePath;
  final VoidCallback onTap;

  const _HubTile(
      {required this.title, required this.imagePath, required this.onTap});

  @override
  State<_HubTile> createState() => _HubTileState();
}

class _HubTileState extends State<_HubTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressCtl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 120));

  @override
  void dispose() {
    _pressCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: Tween<double>(begin: 1, end: 0.97)
          .animate(CurvedAnimation(parent: _pressCtl, curve: Curves.easeOut)),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTapDown: (_) => _pressCtl.forward(),
          onTapCancel: () => _pressCtl.reverse(),
          onTap: () {
            _pressCtl.reverse();
            HapticFeedback.selectionClick();
            widget.onTap();
          },
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0x11000000)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomImageWidget(
                      imagePath: widget.imagePath,
                      imageType: 'svg',
                      height: 24),
                  const SizedBox(height: 10),
                  Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: CustomColor.black.withOpacity(0.85),
                        height: 1.2),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StaggerItem extends StatelessWidget {
  final AnimationController controller;
  final double delay; // 0..1
  final Widget child;

  const _StaggerItem(
      {required this.controller, required this.delay, required this.child});

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: controller,
      curve: Interval(delay, (delay + 0.6).clamp(0, 1),
          curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero)
            .animate(curved),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.98, end: 1).animate(curved),
          child: child,
        ),
      ),
    );
  }
}

class _Grabber extends StatelessWidget {
  const _Grabber();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 42,
        height: 5,
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.12),
            borderRadius: BorderRadius.circular(100)),
      ),
    );
  }
}

class _MenuItem {
  final String title;
  final String iconPath;
  final bool visible;
  final VoidCallback onTap;

  _MenuItem(
      {required this.title,
      required this.iconPath,
      required this.onTap,
      this.visible = true});
}

/* ---------- Frosted wrapper for modals ---------- */

class _Frosted extends StatelessWidget {
  final Widget child;

  const _Frosted({required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        child: child);
  }
}

/* ---------- Draggable T&C viewer ---------- */

class _DraggableTerms extends StatefulWidget {
  final String pdfLink;
  final VoidCallback onAccept;

  const _DraggableTerms({required this.pdfLink, required this.onAccept});

  @override
  State<_DraggableTerms> createState() => _DraggableTermsState();
}

class _DraggableTermsState extends State<_DraggableTerms> {
  bool _accepted = false;

  // keep these stable
  final _pdfKey = GlobalKey<SfPdfViewerState>();
  final _pdfController = PdfViewerController();

  void _toggle() => setState(() => _accepted = !_accepted);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: Column(
        children: [
          const SizedBox(height: 8),
          const _Grabber(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                Text("Terms and Conditions",
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    )),
                const Spacer(),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),

          // viewer keeps its state and does not reload on checkbox taps
          Expanded(
            child: SfPdfViewer.network(
              widget.pdfLink,
              key: _pdfKey,
              controller: _pdfController,
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(left: 30, top: 15),
            child: GestureDetector(
              onTap: _toggle,
              child: Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: _accepted
                          ? CustomColor.primaryColor
                          : Colors.transparent,
                      border:
                          Border.all(color: CustomColor.primaryColor, width: 2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    alignment: Alignment.center,
                    child: _accepted
                        ? const Icon(Icons.check, size: 18, color: Colors.white)
                        : null,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "I accept the Terms & Conditions",
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: PrimaryButtonWidget(
                    onPressed: _accepted ? widget.onAccept : null,
                    buttonText: 'Continue',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class TermsNavigator {
  static void maybeShowTermsThenNavigate({
    required BuildContext context,
    required int flagValue,
    required String pdf,
    required VoidCallback setAcceptedFlag,
    required VoidCallback navigate,
    required VoidCallback directNavigate,
  }) {
    final needsTc = flagValue == 0;

    if (needsTc) {
      showModalBottomSheet(
        useSafeArea: true,
        context: context,
        isScrollControlled: true,
        barrierColor: Colors.black.withOpacity(0.25),
        backgroundColor: Colors.transparent,
        builder: (_) {
          final screenHeight = MediaQuery.of(context).size.height;
          return FractionallySizedBox(
            heightFactor: 0.7, // 70% of screen
            child: _Frosted(
              child: _DraggableTerms(
                pdfLink: pdf,
                onAccept: () {
                  setAcceptedFlag();
                  Navigator.of(context).pop();
                  navigate();
                },
              ),
            ),
          );
        },
      );
    } else {
      directNavigate();
    }
  }
}
