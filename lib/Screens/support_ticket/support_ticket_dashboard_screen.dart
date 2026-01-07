import 'package:gptbanqbusiness/Screens/support_ticket/bloc/support_ticket_bloc.dart';
import 'package:gptbanqbusiness/Screens/support_ticket/support_ticket_chat_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../translation/dyn_text.dart';
import '../../widgets/custom_loading/cutom_progress_bar.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/input_fields/custom_color.dart';
import '../../widgets/app_bar/default_app_bar_widget.dart';
import '../../widgets/input_fields/search_input_widget.dart';
import '../../widgets/toast/custom_toast.dart';

class SupportTicketDashboardScreen extends StatefulWidget {
  const SupportTicketDashboardScreen({super.key});

  @override
  State<SupportTicketDashboardScreen> createState() =>
      _SupportTicketDashboardScreenState();
}

class _SupportTicketDashboardScreenState
    extends State<SupportTicketDashboardScreen> {
  final SupportTicketBloc _supportTicketBloc = SupportTicketBloc();
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() => setState(() {}));
    _supportTicketBloc.add(SupportTicketListEvent());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      appBar: DefaultAppBarWidget(
        backgroundColor: CustomColor.scaffoldBg,
        title: l10n.supportTicketTitle,
      ),
      body: SafeArea(
        child: BlocListener<SupportTicketBloc, SupportTicketState>(
          bloc: _supportTicketBloc,
          listener: (context, state) {
            if (state.supportTicketListModel?.status == 0) {
              CustomToast.showError(context, l10n.sorryTitle,
                  state.supportTicketListModel!.message!);
            }
          },
          child: BlocBuilder<SupportTicketBloc, SupportTicketState>(
            bloc: _supportTicketBloc,
            builder: (context, state) {
              final all = state.supportTicketListModel?.tikets ?? const [];
              final query = _searchCtrl.text.trim().toLowerCase();
              final filtered = query.isEmpty
                  ? all
                  : all.where((t) {
                      final code = (t.ticketId ?? t.tid ?? '').toLowerCase();
                      final title = (t.title ?? '').toLowerCase();
                      final type = (t.type ?? '').toLowerCase();
                      final status = (t.status ?? '').toLowerCase();
                      return code.contains(query) ||
                          title.contains(query) ||
                          type.contains(query) ||
                          status.contains(query);
                    }).toList();

              return ProgressHUD(
                inAsyncCall: state.isLoading,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SearchInputWidget(
                        controller: _searchCtrl,
                        hintText: l10n.searchTicketsHint,
                        onSearchChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: (state.supportTicketListModel?.tikets?.isEmpty ??
                                true)
                            ? _Empty(text: l10n.noTicketsText)
                            : ListView.separated(
                                itemCount: filtered.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, i) {
                                  final tickets = filtered[i];
                                  return _TicketCard(
                                    id: tickets.ticketId ?? 'UNKNOWN',
                                    title: tickets.type ?? 'Untitled',
                                    subtitle: tickets.title ?? '',
                                    statusText: tickets.status ?? 'pending',
                                    timeAgo: tickets.timeAgo ?? '',
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              SupportTicketChatScreen(
                                            ticketTitle: tickets.ticketId ?? "",
                                            ticketCode: tickets.tid ?? '',
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                },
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
}

class _Empty extends StatelessWidget {
  final String text;

  const _Empty({required this.text});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: DynText(
        text,
        style: GoogleFonts.inter(
          color: CustomColor.black.withValues(alpha: 0.5),
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  final String id;
  final String title;
  final String subtitle;
  final String statusText; // from API: "urgent" | "open" | "pending" | etc.
  final String timeAgo;
  final VoidCallback onTap;

  const _TicketCard({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.statusText,
    required this.timeAgo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final badge = _statusBadge(context, statusText);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: CustomColor.transactionFromContainerColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0D000000),
              offset: Offset(0, 2),
              blurRadius: 4,
              spreadRadius: -2,
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left text block
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DynText(
                    "${l10n.ticketPrefix} $id",
                    style: GoogleFonts.inter(
                      color: CustomColor.black.withValues(alpha: 0.5),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  DynText(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      color: CustomColor.black,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  DynText(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      color: CustomColor.black.withValues(alpha: 0.6),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Right badge + time
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                badge,
                const SizedBox(height: 16),
                DynText(
                  timeAgo,
                  style: GoogleFonts.inter(
                    color: CustomColor.black.withValues(alpha: 0.6),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _statusBadge(BuildContext context, String statusText) {
    final l10n = AppLocalizations.of(context)!;
    final s = statusText.toLowerCase();

    Color bg;
    String label;

    if (s == 'urgent' || s == 'high') {
      bg = const Color(0xFFE74C3C);
      label = l10n.statusUrgent;
    } else if (s == 'open' || s == 'new') {
      bg = const Color(0xFFF39C12);
      label = l10n.statusOpen;
    } else {
      bg = const Color(0xFFF1C40F);
      label = l10n.statusPending;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: DynText(
        label,
        style: GoogleFonts.inter(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
