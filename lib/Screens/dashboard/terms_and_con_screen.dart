import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import '../../cutom_weidget/cutom_progress_bar.dart';
import '../../utils/input_fields/custom_color.dart';
import '../../utils/user_data_manager.dart';
import '../../widgets/buttons/default_back_button_widget.dart';
import '../../widgets/buttons/primary_button_widget.dart';
import '../../widgets/toast/custom_toast.dart';
import 'bloc/dashboard_bloc.dart';

class TermsAndConScreen extends StatefulWidget {
  final String pdfUrl;

  const TermsAndConScreen({
    super.key,
    required this.pdfUrl,
  });

  @override
  State<TermsAndConScreen> createState() => _TermsAndConScreenState();
}

class _TermsAndConScreenState extends State<TermsAndConScreen> {
  final PdfViewerController _pdfController = PdfViewerController();
  final DashboardBloc _dashboardBloc = DashboardBloc();

  bool _isLoading = true;
  bool _hasError = false;
  bool _accepted = false;

  String _finalPdfUrl = "";

  @override
  void initState() {
    super.initState();
    _loadTermsUrl();
  }

  Future<void> _loadTermsUrl() async {
    try {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });

      // If widget.pdfUrl is empty => fetch from UserDataManager (async)
      final fallbackUrl = await UserDataManager().getTermsAndConData();

      final url = (widget.pdfUrl != null && widget.pdfUrl.trim().isNotEmpty)
          ? widget.pdfUrl.trim()
          : (fallbackUrl ?? "").trim();

      if (!mounted) return;

      if (url.isEmpty) {
        setState(() {
          _finalPdfUrl = "";
          _isLoading = false;
          _hasError = true;
        });
        return;
      }

      setState(() {
        _finalPdfUrl = url;
        // keep loader until PDF actually loads (onDocumentLoaded will turn it off)
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _finalPdfUrl = "";
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  void _toggle() {
    setState(() => _accepted = !_accepted);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColor.notificationBgColor,
      body: SafeArea(
        child: BlocListener(
          bloc: _dashboardBloc,
          listener: (context, DashboardState state) async {
            if (state.statusModel?.status == 1) {
              _isLoading == false;

              Navigator.pushNamedAndRemoveUntil(
                  context, 'dashboard', (route) => false);
            } else if (state.statusModel?.status == 0) {
              _isLoading == false;

              CustomToast.showError(
                  context, "Sorry!", state.statusModel!.message!);
            }
          },
          child: BlocBuilder(
            bloc: _dashboardBloc,
            builder: (context, DashboardState state) {
              return ProgressHUD(
                inAsyncCall: state.isloading! || _isLoading,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _appBarSection(context),

                    /// PDF Viewer
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: CustomColor.whiteColor,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              offset: const Offset(0, 1),
                              blurRadius: 8,
                              spreadRadius: -2,
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: (_hasError || _finalPdfUrl.isEmpty)
                              ? _errorView()
                              : SfPdfViewer.network(
                                  _finalPdfUrl,
                                  controller: _pdfController,
                                  canShowScrollHead: true,
                                  canShowScrollStatus: true,
                                  onDocumentLoaded: (_) {
                                    if (!mounted) return;
                                    setState(() => _isLoading = false);
                                  },
                                  onDocumentLoadFailed: (details) {
                                    if (!mounted) return;
                                    setState(() {
                                      _isLoading = false;
                                      _hasError = true;
                                    });
                                    CustomToast.showError(
                                      context,
                                      "Sorry",
                                      details.description,
                                    );
                                  },
                                ),
                        ),
                      ),
                    ),

                    /// Accept checkbox
                    Padding(
                      padding:
                          const EdgeInsets.only(left: 30, top: 15, right: 16),
                      child: GestureDetector(
                        onTap: _toggle,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: _accepted
                                    ? CustomColor.primaryColor
                                    : Colors.transparent,
                                border: Border.all(
                                  color: CustomColor.primaryColor,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              alignment: Alignment.center,
                              child: _accepted
                                  ? const Icon(Icons.check,
                                      size: 18, color: Colors.white)
                                  : null,
                            ),
                            const SizedBox(width: 10),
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

                    /// Continue button
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: PrimaryButtonWidget(
                              onPressed: _accepted
                                  ? () {
                                      _isLoading == true;
                                      _dashboardBloc
                                          .add(TermsAndConditionEvent());
                                    }
                                  : null,
                              buttonText: 'Continue',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Container _appBarSection(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          DefaultBackButtonWidget(
            onTap: () => Navigator.pop(context),
          ),
          Text(
            'Terms & Conditions',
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

  Widget _errorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Failed to load document.",
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: CustomColor.black.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _loadTermsUrl,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: CustomColor.primaryColor,
                ),
                child: Text(
                  "Retry",
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
