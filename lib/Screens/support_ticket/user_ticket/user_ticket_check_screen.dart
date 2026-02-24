import 'package:gptbanqbusiness/Screens/support_ticket/bloc/support_ticket_bloc.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:gptbanqbusiness/utils/user_data_manager.dart';
import 'package:gptbanqbusiness/widgets/app_bar/default_app_bar_widget.dart';
import 'package:gptbanqbusiness/widgets/buttons/custom_floating_action_button.dart';
import 'package:gptbanqbusiness/widgets/toast/custom_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

class UserTicketCheckScreen extends StatefulWidget {
  const UserTicketCheckScreen({super.key});

  @override
  State<UserTicketCheckScreen> createState() => _UserTicketCheckScreenState();
}

class _UserTicketCheckScreenState extends State<UserTicketCheckScreen> {
  final SupportTicketBloc _supportTicketBloc = SupportTicketBloc();

  String _maintenanceMessage = "Checking support ticket availability...";

  @override
  void initState() {
    super.initState();
    _supportTicketBloc.add(UserGetTicketTokenEvent());
  }

  @override
  void dispose() {
    _supportTicketBloc.close();
    super.dispose();
  }

  void _retry() {
    setState(() {
      _maintenanceMessage = "Checking support ticket availability...";
    });
    _supportTicketBloc.add(UserGetTicketTokenEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      appBar: DefaultAppBarWidget(
        backgroundColor: CustomColor.scaffoldBg,
        title: 'Support Ticket',
        onBack: () {
          Navigator.pushNamedAndRemoveUntil(context, 'dashboard', (r) => false);
        },
      ),
      body: SafeArea(
        child: BlocListener<SupportTicketBloc, SupportTicketState>(
          bloc: _supportTicketBloc,
          listener: (context, state) {
            final tokenModel = state.userGetTicketTokenModel;
            if (tokenModel == null) return;

            if (tokenModel.status == 1) {
              // Save token/tenant/ticketApuUrl and go to list
              final token = tokenModel.accessToken;
              if (token != null && token.trim().isNotEmpty) {
                UserDataManager().userTicketTokenSave(token);
              }

              final tenant = tokenModel.tenant;
              if (tenant != null && tenant.trim().isNotEmpty) {
                UserDataManager().tenantSave(tenant);
              }

              final apiUrl = tokenModel.ticketApiUrl;
              if (apiUrl != null && apiUrl.trim().isNotEmpty) {
                UserDataManager().ticketApiUrlSave(apiUrl);
              }

              Navigator.pushNamedAndRemoveUntil(
                context,
                'openTicketListScreen',
                (r) => true,
              );
            } else if (tokenModel.status == 0) {
              final msg = tokenModel.message?.trim();
              setState(() {
                _maintenanceMessage = (msg != null && msg.isNotEmpty)
                    ? msg
                    : "Support tickets are unavailable now.";
              });

              CustomToast.showError(
                context,
                "Maintenance",
                _maintenanceMessage,
              );
            }
          },
          child: BlocBuilder<SupportTicketBloc, SupportTicketState>(
            bloc: _supportTicketBloc,
            builder: (context, state) {
              final isLoading = state.isLoading == true;

              // ✅ Loading UI INSIDE screen (no ProgressHUD)
              if (isLoading) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: CustomColor.transactionFromContainerColor,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x0D000000),
                              offset: Offset(0, 2),
                              blurRadius: 4,
                              spreadRadius: -2,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              height: 44,
                              width: 44,
                              child: CircularProgressIndicator(
                                strokeWidth: 3,
                                color: CustomColor.primaryColor,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              "Checking...",
                              style: GoogleFonts.inter(
                                color: CustomColor.black,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _maintenanceMessage,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.inter(
                                color:
                                    CustomColor.black.withValues(alpha: 0.65),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Please wait a moment.",
                              style: GoogleFonts.inter(
                                color: CustomColor.black.withValues(alpha: 0.5),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }

              // ✅ Not loading: show maintenance / not available UI (message + buttons)
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: CustomColor.transactionFromContainerColor,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0D000000),
                            offset: Offset(0, 2),
                            blurRadius: 4,
                            spreadRadius: -2,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            height: 56,
                            width: 56,
                            decoration: BoxDecoration(
                              color: CustomColor.primaryColor
                                  .withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Icon(
                              Icons.build_circle_rounded,
                              color: CustomColor.primaryColor,
                              size: 30,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            "Support Ticket Status",
                            style: GoogleFonts.inter(
                              color: CustomColor.black,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _maintenanceMessage,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              color: CustomColor.black.withValues(alpha: 0.65),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (state.userGetTicketTokenModel!.status == 0)
                            Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    onTap: () {
                                      Navigator.pushNamedAndRemoveUntil(
                                        context,
                                        'dashboard',
                                        (r) => false,
                                      );
                                    },
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      height: 44,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: CustomColor.scaffoldBg,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: CustomColor.black
                                              .withValues(alpha: 0.08),
                                        ),
                                      ),
                                      child: Text(
                                        "Back",
                                        style: GoogleFonts.inter(
                                          color: CustomColor.black
                                              .withValues(alpha: 0.75),
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: InkWell(
                                    onTap: _retry,
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      height: 44,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: CustomColor.primaryColor,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        "Retry",
                                        style: GoogleFonts.inter(
                                          color: Colors.white,
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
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
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: CustomFloatingActionButton(),
    );
  }
}
