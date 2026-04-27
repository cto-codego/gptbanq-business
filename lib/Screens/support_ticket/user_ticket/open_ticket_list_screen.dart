import 'package:gptbanqbusiness/cutom_weidget/cutom_progress_bar.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:gptbanqbusiness/widgets/app_bar/default_app_bar_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:page_transition/page_transition.dart';

import '../bloc/support_ticket_bloc.dart';
import '../model/ticket_list_model.dart'; // ✅ adjust path to your TicketListModel file
import 'create_ticket_screen.dart';
import 'open_ticket_chat_screen.dart';
import 'open_ticket_models.dart';

class OpenTicketListScreen extends StatefulWidget {
  const OpenTicketListScreen({super.key});

  @override
  State<OpenTicketListScreen> createState() => _OpenTicketListScreenState();
}

class _OpenTicketListScreenState extends State<OpenTicketListScreen> {
  final SupportTicketBloc _supportTicketBloc = SupportTicketBloc();

  @override
  void initState() {
    super.initState();
    // ✅ MY tickets list event
    _supportTicketBloc.add(UserTicketListEvent());
  }

  Future<void> _refresh() async {
    _supportTicketBloc.add(UserTicketListEvent());
  }

  @override
  void dispose() {
    _supportTicketBloc.close();
    super.dispose();
  }

  void _openTicket(Ticket t) {
    Navigator.push(
      context,
      PageTransition(
        child: OpenTicketChatScreen(
          ticket: t,
          ticketBackendId: t.id,
        ),
        type: PageTransitionType.rightToLeft,
        duration: const Duration(milliseconds: 300),
        reverseDuration: const Duration(milliseconds: 200),
      ),
    );
  }

  Future<void> _goCreateTicket() async {
    final created = await Navigator.push<Ticket?>(
      context,
      PageTransition(
        child: const CreateTicketScreen(),
        type: PageTransitionType.rightToLeft,
        duration: const Duration(milliseconds: 300),
        reverseDuration: const Duration(milliseconds: 200),
      ),
    );

    // ✅ after create, refresh list from api (no local insert)
    if (created != null && mounted) {
      _supportTicketBloc.add(UserTicketListEvent());
      _openTicket(created);
    }
  }

  void _retry() {
    _supportTicketBloc.add(UserTicketListEvent());
  }

  // ---------- Helpers (safe) ----------

  TicketStatus _mapStatus(String? s) {
    final v = (s ?? '').toLowerCase();
    if (v.contains('pending')) return TicketStatus.pending;
    if (v.contains('close')) return TicketStatus.closed;
    return TicketStatus.open; // open/default
  }

  String _capitalize(String? s) {
    final v = (s ?? '').trim();
    if (v.isEmpty) return '';
    return v[0].toUpperCase() + v.substring(1);
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return '';
    final d = dt.toLocal();
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return '${d.day}/${d.month}/${d.year}, $hh:$mm';
  }

  String _timeAgo(DateTime? createdAt) {
    if (createdAt == null) return '';
    final diff = DateTime.now().difference(createdAt.toLocal());
    final h = diff.inHours;
    final m = diff.inMinutes.remainder(60);
    if (h <= 0 && m <= 0) return 'Now';
    if (h <= 0) return '${m}m';
    return '${h}h ${m}m';
  }

  Ticket _toUiTicket(TicketListDetails d) {
    final ticketId = (d.id ?? '').toString(); // ✅ UI display
    final ticketNo = (d.ticketNo ?? '').trim(); // ✅ UI display
    final subject = (d.subject ?? '').trim();
    final category = (d.categoryName ?? '').trim();
    final priority = _capitalize(d.priority);

    return Ticket(
      id: ticketId.isNotEmpty ? ticketId : 'N/A',
      ticketNo: ticketNo.isNotEmpty ? ticketNo : 'N/A',
      // ✅ always ticketNo
      reason: subject.isNotEmpty ? subject : 'No subject',
      category: category,
      ticketType: priority,
      ticketTime: _timeAgo(d.createdAt),
      createdAt: _formatDate(d.createdAt),
      status: _mapStatus(d.status),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColor.whiteColor,
      appBar: DefaultAppBarWidget(
        backgroundColor: CustomColor.whiteColor,
        title: 'Support Ticket',
        onBack: () {
          Navigator.pushNamedAndRemoveUntil(context, 'dashboard', (r) => false);
        },
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          boxShadow: const [
            BoxShadow(
              color: Color(0x22000000),
              blurRadius: 14,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          backgroundColor: CustomColor.primaryColor,
          elevation: 0,
          onPressed: _goCreateTicket,
          icon: const Icon(Icons.add_rounded, color: Colors.white),
          label: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              "Create a ticket",
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(100),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: SafeArea(
        child: BlocBuilder<SupportTicketBloc, SupportTicketState>(
          bloc: _supportTicketBloc,
          builder: (context, SupportTicketState state) {
            final apiList = state.ticketListModel?.ticketListDetails ?? [];

            return ProgressHUD(
              inAsyncCall: state.isLoading,
              child: RefreshIndicator(
                onRefresh: _refresh,
                child: Builder(
                  builder: (_) {
                    // ✅ Empty
                    if (apiList.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            "No tickets found",
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: CustomColor.black.withValues(alpha: 0.6),
                            ),
                          ),
                        ),
                      );
                    }

                    // ✅ List
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                      itemCount: apiList.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) {
                        final d = apiList[i];
                        final uiTicket = _toUiTicket(d);

                        // ✅ NEW fields (only show if present)
                        final lastMsg =
                            _formatDate(d.lastMessageAt); // '' if null
                        final closedAt = (d.closedAt is String &&
                                (d.closedAt as String).trim().isNotEmpty)
                            ? (d.closedAt as String).trim()
                            : '';

                        return _TicketCard(
                          ticket: uiTicket,
                          onTap: () => _openTicket(uiTicket),
                          lastMessageAtText: lastMsg,
                          closedAtText: closedAt,
                        );
                      },
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/* -------- ticket card UI (DESIGN SAME) -------- */

class _TicketCard extends StatelessWidget {
  final Ticket ticket;
  final VoidCallback onTap;

  // ✅ optional new fields (shown only if not empty)
  final String? lastMessageAtText;
  final String? closedAtText;

  const _TicketCard({
    required this.ticket,
    required this.onTap,
    this.lastMessageAtText,
    this.closedAtText,
  });

  @override
  Widget build(BuildContext context) {
    final hasCategory = ticket.category.trim().isNotEmpty;
    final hasType = ticket.ticketType.trim().isNotEmpty;
    final hasTime = ticket.ticketTime.trim().isNotEmpty;
    final hasCreatedAt = ticket.createdAt.trim().isNotEmpty;

    final lastMsg = (lastMessageAtText ?? '').trim();
    final hasLastMsg = lastMsg.isNotEmpty;

    final closedAt = (closedAtText ?? '').trim();
    final hasClosedAt = closedAt.isNotEmpty;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x12000000),
              blurRadius: 10,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // शीर्ष line (same)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    "${ticket.ticketNo} — ${ticket.reason}",
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: CustomColor.black,
                      height: 1.2,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _StatusChip(status: ticket.status),
              ],
            ),

            // Category (only if exists)
            if (hasCategory) ...[
              const SizedBox(height: 10),
              _InfoRow(icon: Icons.folder_open_rounded, text: ticket.category),
            ] else ...[
              const SizedBox(height: 10),
            ],

            // Type/Time row (only show what exists)
            if (hasType || hasTime) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  if (hasType)
                    Expanded(
                      child: _InfoRow(
                        icon: Icons.flag_rounded,
                        text: "Type: ${ticket.ticketType}",
                      ),
                    ),
                  if (hasType && hasTime) const SizedBox(width: 10),
                  if (hasTime)
                    Expanded(
                      child: _InfoRow(
                        icon: Icons.timer_rounded,
                        text: ticket.ticketTime,
                      ),
                    ),
                ],
              ),
            ],

            // ✅ NEW: last_message_at (if exists)
            if (hasLastMsg) ...[
              const SizedBox(height: 8),
              _InfoRow(
                icon: Icons.mark_chat_unread_rounded,
                text: "Last message: $lastMsg",
              ),
            ],

            // ✅ NEW: closed_at (if exists)
            if (hasClosedAt) ...[
              const SizedBox(height: 6),
              _InfoRow(
                icon: Icons.lock_clock_rounded,
                text: "Closed: $closedAt",
              ),
            ],

            // Created at row (only if exists)
            if (hasCreatedAt) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.calendar_month_rounded,
                    size: 16,
                    color: CustomColor.black.withValues(alpha: 0.45),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      ticket.createdAt,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: CustomColor.black.withValues(alpha: 0.55),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 22,
                    color: CustomColor.black.withValues(alpha: 0.35),
                  ),
                ],
              ),
            ] else ...[
              // keep chevron alignment if date missing (optional)
              const SizedBox(height: 8),
              Row(
                children: [
                  const Spacer(),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 22,
                    color: CustomColor.black.withValues(alpha: 0.35),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: CustomColor.black.withValues(alpha: 0.45)),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: CustomColor.black.withValues(alpha: 0.6),
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  final TicketStatus status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    late final String text;
    late final Color bg;
    late final Color fg;
    late final IconData icon;

    switch (status) {
      case TicketStatus.open:
        text = "Open";
        bg = const Color(0xFFE8F4FF);
        fg = const Color(0xFF1D6EF2);
        icon = Icons.check_circle_rounded;
        break;
      case TicketStatus.pending:
        text = "Pending";
        bg = const Color(0xFFFFF4E5);
        fg = const Color(0xFFD17A00);
        icon = Icons.hourglass_top_rounded;
        break;
      case TicketStatus.closed:
        text = "Closed";
        bg = const Color(0xFFEAF7EA);
        fg = const Color(0xFF2E7D32);
        icon = Icons.lock_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: fg.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 6),
          Text(
            text,
            style: GoogleFonts.inter(
              color: fg,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
