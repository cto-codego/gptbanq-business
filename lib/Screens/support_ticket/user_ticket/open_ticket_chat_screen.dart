import 'dart:async';
import 'dart:io';

import 'package:gptbanqbusiness/Screens/support_ticket/bloc/support_ticket_bloc.dart';
import 'package:gptbanqbusiness/Screens/support_ticket/model/ticket_details_model.dart';
import 'package:gptbanqbusiness/cutom_weidget/cutom_progress_bar.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:gptbanqbusiness/widgets/toast/custom_toast.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import 'open_ticket_models.dart';

/// ✅ IMPORTANT:
/// - ticketBackendId = numeric id (like "9") used for:
///   GET /tickets/{id}
///   GET /tickets/{id}/messages
///   POST /tickets/{id}/message
///
/// - widget.ticket.id OR widget.ticket.ticketNo = ticket_no (TKT-...) for UI display only.
class OpenTicketChatScreen extends StatefulWidget {
  final Ticket ticket;
  final String ticketBackendId;

  const OpenTicketChatScreen({
    super.key,
    required this.ticket,
    required this.ticketBackendId,
  });

  @override
  State<OpenTicketChatScreen> createState() => _OpenTicketChatScreenState();
}

enum _ReloadSource { none, initial, manual, auto }

class _OpenTicketChatScreenState extends State<OpenTicketChatScreen> {
  final TextEditingController msgC = TextEditingController();

  // ✅ Bloc
  final SupportTicketBloc _supportTicketBloc = SupportTicketBloc();

  // UI state
  final List<ChatMessage> messages = [];
  final List<Attachment> pendingAttachments = [];

  // Ticket details for info sheet (from TicketDetailsEvent)
  IndTicketDetails? _ticketDetails;

  // send flag
  bool _isSending = false;

  // ✅ overlay loading ONLY for manual refresh button (NOT for auto reload)
  bool _overlayLoading = false;
  Timer? _overlayTimeout;

  // auto reload timer (only when not closed)
  Timer? _autoTimer;

  // track reload source (initial/manual/auto)
  _ReloadSource _reloadSource = _ReloadSource.none;
  int _reloadPending = 0;

  String get _tid => widget.ticketBackendId; // ✅ numeric id

  // -------------------- status helpers --------------------

  TicketStatus _parseStatus(dynamic s) {
    final v = (s ?? '').toString().toLowerCase();
    if (v.contains('pending')) return TicketStatus.pending;
    if (v.contains('close')) return TicketStatus.closed;
    return TicketStatus.open;
  }

  bool get _isClosed {
    final fromDetails = (_ticketDetails?.status ?? '').toString().toLowerCase();
    if (fromDetails.isNotEmpty) return fromDetails.contains('close');

    final fromUi = widget.ticket.status.name.toLowerCase();
    return fromUi.contains('close');
  }

  // -------------------- lifecycle --------------------

  @override
  void initState() {
    super.initState();

    // ✅ initial load (even if closed; user should see history)
    _triggerReload(_ReloadSource.initial, showOverlay: false);

    // ✅ auto reload only if NOT closed (based on initial UI status)
    if (!_isClosed) _startAutoReload();
  }

  @override
  void dispose() {
    _overlayTimeout?.cancel();
    _autoTimer?.cancel();
    msgC.dispose();
    _supportTicketBloc.close();
    super.dispose();
  }

  // -------------------- helpers --------------------

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  String _stripHtml(String input) {
    final s = input.replaceAll(RegExp(r'<[^>]*>'), ' ');
    return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  String _fmtDate(DateTime? dt) {
    if (dt == null) return '';
    final d = dt.toLocal();
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return '${d.day}/${d.month}/${d.year}, $hh:$mm';
  }

  String _formatIsoToLocal(String? iso) {
    if (iso == null || iso.trim().isEmpty) return "";
    try {
      return _fmtDate(DateTime.parse(iso).toLocal());
    } catch (_) {
      return iso;
    }
  }

  bool _isAllowedMime(String mimeType, String fileName) {
    final mt = mimeType.toLowerCase();
    if (mt.startsWith('image/')) return true;
    if (mt == 'application/pdf') return true;
    if (fileName.toLowerCase().endsWith('.pdf')) return true;
    return false;
  }

  /// backend gives relative "/uploads/.."
  String _resolveFileUrl(String? u) {
    final url = (u ?? "").trim();
    if (url.isEmpty) return "";
    if (url.startsWith("http://") || url.startsWith("https://")) return url;

    // ✅ adjust base if needed
    const base = "https://ticketbackend.codegotech.com";
    return "$base$url";
  }

  // -------------------- overlay loading (manual only) --------------------

  void _startOverlayLoading() {
    if (!mounted) return;
    _overlayTimeout?.cancel();
    setState(() => _overlayLoading = true);

    // ✅ safety timeout
    _overlayTimeout = Timer(const Duration(seconds: 10), () {
      if (!mounted) return;
      setState(() => _overlayLoading = false);
    });
  }

  void _stopOverlayLoading() {
    if (!mounted) return;
    _overlayTimeout?.cancel();
    if (_overlayLoading) setState(() => _overlayLoading = false);
  }

  // -------------------- reload logic --------------------

  void _triggerReload(_ReloadSource source, {required bool showOverlay}) {
    // manual/auto should not reload when closed
    if (_isClosed && source != _ReloadSource.initial) return;

    _reloadSource = source;
    _reloadPending = 2;

    if (showOverlay) _startOverlayLoading();

    _supportTicketBloc.add(TicketDetailsEvent(ticketId: _tid));
    _supportTicketBloc.add(TicketMessageListEvent(ticketId: _tid));
  }

  void _markReloadDoneOne() {
    if (_reloadPending > 0) _reloadPending -= 1;

    if (_reloadPending <= 0) {
      // stop overlay only when manual button refresh
      if (_reloadSource == _ReloadSource.manual) {
        _stopOverlayLoading();
      }
      _reloadSource = _ReloadSource.none;
      _reloadPending = 0;
    }
  }

  void _manualRefreshButton() {
    if (_isClosed) return;
    _triggerReload(_ReloadSource.manual, showOverlay: true);
  }

  Future<void> _pullToRefresh() async {
    if (_isClosed) return;
    _triggerReload(_ReloadSource.manual, showOverlay: false);
    await Future.delayed(const Duration(milliseconds: 400));
  }

  void _startAutoReload() {
    _autoTimer?.cancel();
    _autoTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (!mounted) return;
      if (_isClosed) return;
      _triggerReload(_ReloadSource.auto, showOverlay: false); // ✅ no loader
    });
  }

  void _stopAutoReload() {
    _autoTimer?.cancel();
    _autoTimer = null;
  }

  // -------------------- pickers --------------------

  Future<void> _pickFromCamera() async {
    if (_isClosed) return;

    final picker = ImagePicker();
    final x =
    await picker.pickImage(source: ImageSource.camera, imageQuality: 85);
    if (x == null) return;

    final name = p.basename(x.path);
    final mime = lookupMimeType(x.path) ?? "image/jpeg";
    if (!_isAllowedMime(mime, name)) {
      _snack("Only image or PDF is allowed.");
      return;
    }

    setState(() {
      pendingAttachments.add(
        Attachment(path: x.path, name: name, mimeType: mime),
      );
    });
  }

  Future<void> _pickFromGallery() async {
    if (_isClosed) return;

    final picker = ImagePicker();
    final x =
    await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (x == null) return;

    final name = p.basename(x.path);
    final mime = lookupMimeType(x.path) ?? "image/jpeg";
    if (!_isAllowedMime(mime, name)) {
      _snack("Only image or PDF is allowed.");
      return;
    }

    setState(() {
      pendingAttachments.add(
        Attachment(path: x.path, name: name, mimeType: mime),
      );
    });
  }

  Future<void> _pickPdfOnly() async {
    if (_isClosed) return;

    final res = await FilePicker.pickFiles(
      allowMultiple: false,
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    if (res == null || res.files.isEmpty) return;

    final f = res.files.first;
    if (f.path == null) return;

    final mime = lookupMimeType(f.path!) ?? "application/pdf";
    if (!_isAllowedMime(mime, f.name) ||
        !f.name.toLowerCase().endsWith('.pdf')) {
      _snack("Only PDF is allowed.");
      return;
    }

    setState(() {
      pendingAttachments.add(
        Attachment(path: f.path!, name: f.name, mimeType: mime),
      );
    });
  }

  void _openAttachSheet() {
    if (_isClosed) return;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            runSpacing: 10,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text("Camera (Image)"),
                onTap: () async {
                  Navigator.pop(context);
                  await _pickFromCamera();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text("Gallery (Image)"),
                onTap: () async {
                  Navigator.pop(context);
                  await _pickFromGallery();
                },
              ),
              ListTile(
                leading: const Icon(Icons.picture_as_pdf),
                title: const Text("PDF Document"),
                onTap: () async {
                  Navigator.pop(context);
                  await _pickPdfOnly();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------- preview --------------------

  void _openAttachment(Attachment a) {
    if (!(a.isImage || a.isPdf)) {
      _snack("Only image or PDF is allowed.");
      return;
    }

    if (a.isImage) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AttachmentPreviewScreen(attachment: a),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PdfPreviewScreen(attachment: a)),
    );
  }

  // -------------------- ticket info --------------------

  void _openTicketInfoSheet() {
    // if details missing, fetch silently (even closed it's fine)
    if (_ticketDetails == null) {
      _supportTicketBloc.add(TicketDetailsEvent(ticketId: _tid));
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _TicketInfoSheet(
        uiTicket: widget.ticket,
        details: _ticketDetails,
      ),
    );
  }

  // -------------------- SEND (text + attachments allowed) --------------------
  // ✅ If attachments exist but text empty -> send " " (single space)
  void _send() {
    if (_isClosed) return;

    final text = msgC.text.trim();

    final files = pendingAttachments
        .where((a) => a.path != null && a.path!.trim().isNotEmpty)
        .map((a) => File(a.path!))
        .toList();

    if (text.isEmpty && files.isEmpty) return;

    final msgToSend = text.isEmpty ? " " : text;

    // optimistic UI
    final optimistic = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      ticketId: (widget.ticket.ticketNo ?? widget.ticket.id),
      fromMe: true,
      createdAt: "Just now",
      text: msgToSend.trim().isEmpty ? null : msgToSend,
      attachments: List<Attachment>.from(pendingAttachments),
    );

    setState(() {
      messages.insert(0, optimistic);
      msgC.clear();
      pendingAttachments.clear();
      _isSending = true;
    });

    _supportTicketBloc.add(
      UserTicketMessageSendEvent(
        ticketId: _tid, // ✅ numeric
        message: msgToSend,
        files: files,
      ),
    );
  }

  // -------------------- map API -> UI --------------------

  List<ChatMessage> _mapApiMessagesToUi(dynamic apiModel) {
    // your model uses: ticketMessageList:[...]
    final rawList = apiModel.ticketMessageList ?? [];
    final ui = <ChatMessage>[];

    for (final m in rawList) {
      String id = (m.id ?? "").toString();
      String senderType = (m.senderType ?? "").toString();
      String msg = (m.message ?? "").toString();
      String createdAtIso = (m.createdAt ?? "").toString();

      final attachments = <Attachment>[];

      final atts = m.attachments ?? [];
      for (final a in atts) {
        final name = (a.fileName ?? "").toString();
        final url = (a.fileUrl ?? "").toString();
        final type = (a.fileType ?? "").toString();

        final resolved = _resolveFileUrl(url);
        final mime = type.isNotEmpty ? type : (lookupMimeType(resolved) ?? "");

        if (resolved.isNotEmpty) {
          attachments.add(
            Attachment(
              url: resolved,
              name: name.isNotEmpty ? name : p.basename(resolved),
              mimeType: mime.isNotEmpty ? mime : "application/octet-stream",
            ),
          );
        }
      }

      final cleanText = _stripHtml(msg);

      ui.add(
        ChatMessage(
          id: id.isNotEmpty
              ? id
              : DateTime.now().millisecondsSinceEpoch.toString(),
          ticketId: (widget.ticket.ticketNo ?? widget.ticket.id),
          fromMe: senderType.toLowerCase() == "user",
          text: cleanText.isEmpty ? null : cleanText,
          createdAt: _formatIsoToLocal(createdAtIso),
          attachments: attachments,
        ),
      );
    }

    // ✅ newest first (works with reverse:true)
    return ui.reversed.toList();
  }

  @override
  Widget build(BuildContext context) {
    final closed = _isClosed;

    final effectiveStatus = _parseStatus(
      _ticketDetails?.status ?? widget.ticket.status.name,
    );

    return Scaffold(
      backgroundColor: CustomColor.notificationBgColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.ticket.ticketNo ?? widget.ticket.id,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: CustomColor.black,
              ),
            ),
            Text(
              widget.ticket.reason,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: CustomColor.black.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
        actions: [
          _TicketStatusChip(status: effectiveStatus),

          // ✅ refresh button only when NOT closed
          if (!closed)
            IconButton(
              tooltip: "Refresh",
              icon: Icon(Icons.refresh,
                  color: CustomColor.black.withValues(alpha: 0.7)),
              onPressed: _manualRefreshButton, // ✅ overlay only here
            ),

          IconButton(
            icon: Icon(Icons.info_outline,
                color: CustomColor.black.withValues(alpha: 0.7)),
            onPressed: _openTicketInfoSheet,
          ),
          const SizedBox(width: 6),
        ],
      ),

      body: BlocConsumer<SupportTicketBloc, SupportTicketState>(
        bloc: _supportTicketBloc,
        listenWhen: (prev, curr) =>
        prev.ticketDetailsModel != curr.ticketDetailsModel ||
            prev.ticketMessageListModel != curr.ticketMessageListModel ||
            prev.ticketMessageSendModel != curr.ticketMessageSendModel,
        listener: (context, state) {
          // ---------- ticket details ----------
          final d = state.ticketDetailsModel;
          if (d != null) {
            if (d.status == true) {
              setState(() => _ticketDetails = d.indTicketDetails);

              // ✅ if becomes closed -> stop auto reload, clear composer
              if (_isClosed) {
                _stopAutoReload();
                if (pendingAttachments.isNotEmpty || msgC.text.isNotEmpty) {
                  setState(() {
                    pendingAttachments.clear();
                    msgC.clear();
                  });
                }
              } else {
                if (_autoTimer == null) _startAutoReload();
              }
            } else {
              final msg = (d.message ?? "").trim();
              final shouldShow =
                  _reloadSource == _ReloadSource.manual ||
                      _reloadSource == _ReloadSource.initial;

              if (shouldShow && msg.isNotEmpty) {
                CustomToast.showError(context, "Sorry!", msg);
              }
            }

            _markReloadDoneOne();
          }

          // ---------- message list ----------
          final ml = state.ticketMessageListModel;
          if (ml != null) {
            if (ml.status == true) {
              final mapped = _mapApiMessagesToUi(ml);
              setState(() {
                messages
                  ..clear()
                  ..addAll(mapped);
              });
            } else {
              final msg = (ml.message ?? "").trim();
              final shouldShow =
                  _reloadSource == _ReloadSource.manual ||
                      _reloadSource == _ReloadSource.initial;

              if (shouldShow && msg.isNotEmpty) {
                CustomToast.showError(context, "Sorry!", msg);
              }
            }

            _markReloadDoneOne();
          }

          // ---------- send result (IMPORTANT: uses ticketMessageSendModel) ----------
          final send = state.ticketMessageSendModel;
          if (_isSending && send != null) {
            _isSending = false;

            if (send.status != true) {
              final m = (send.message ?? "").trim();
              if (m.isNotEmpty) {
                CustomToast.showError(context, "Sorry!", m);
              }
            } else {
              // ✅ after send success -> silent reload (no overlay)
              if (!_isClosed) {
                _triggerReload(_ReloadSource.auto, showOverlay: false);
              }
            }
          }
        },
        builder: (context, state) {
          final hasPending = pendingAttachments.isNotEmpty;

          final list = ListView.builder(
            reverse: true,
            padding: const EdgeInsets.all(12),
            itemCount: messages.length,
            itemBuilder: (_, i) => _MessageBubble(
              m: messages[i],
              onPreview: _openAttachment,
            ),
          );

          final listWidget = closed
              ? list
              : RefreshIndicator(
            onRefresh: _pullToRefresh, // ✅ no overlay
            child: list,
          );

          return ProgressHUD(
            inAsyncCall: _overlayLoading, // ✅ ONLY manual refresh button
            child: Column(
              children: [
                Expanded(child: listWidget),

                // pending attachments only when not closed
                if (!closed && hasPending)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                    child: Column(
                      children: [
                        for (int i = 0; i < pendingAttachments.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Stack(
                              children: [
                                _AttachmentMessageCard(
                                  a: pendingAttachments[i],
                                  onPreview: () =>
                                      _openAttachment(pendingAttachments[i]),
                                ),
                                Positioned(
                                  right: 6,
                                  top: 6,
                                  child: InkWell(
                                    onTap: () => setState(
                                            () => pendingAttachments.removeAt(i)),
                                    borderRadius: BorderRadius.circular(100),
                                    child: Container(
                                      padding: const EdgeInsets.all(5),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: .65),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.close,
                                          size: 16, color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),

                // input area
                SafeArea(
                  top: false,
                  child: closed
                      ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    color: Colors.white,
                    child: Text(
                      "This ticket is closed. You can’t send messages or files.",
                      style: GoogleFonts.inter(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: CustomColor.black.withValues(alpha: 0.55),
                      ),
                    ),
                  )
                      : Container(
                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                    color: Colors.white,
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: _openAttachSheet,
                          icon: Icon(Icons.attach_file,
                              color: CustomColor.primaryColor),
                        ),
                        Expanded(
                          child: TextField(
                            controller: msgC,
                            enabled: true,
                            minLines: 1,
                            maxLines: 4,
                            decoration: InputDecoration(
                              hintText: hasPending
                                  ? "Write message (optional)..."
                                  : "Message...",
                              filled: true,
                              fillColor:
                              CustomColor.profileImageContainerColor,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(999),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: _send,
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: CustomColor.primaryColor,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.send,
                                color: Colors.white, size: 20),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ---------------- Message Bubble ----------------

class _MessageBubble extends StatelessWidget {
  final ChatMessage m;
  final void Function(Attachment) onPreview;

  const _MessageBubble({required this.m, required this.onPreview});

  @override
  Widget build(BuildContext context) {
    final bg = m.fromMe ? const Color(0xFFE8F4FF) : Colors.white;
    final align = m.fromMe ? CrossAxisAlignment.end : CrossAxisAlignment.start;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: align,
        children: [
          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * .80,
            ),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: bg,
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (m.attachments.isNotEmpty) ...[
                  ...m.attachments.map(
                        (a) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _AttachmentMessageCard(
                        a: a,
                        onPreview: () => onPreview(a),
                      ),
                    ),
                  ),
                ],
                if (m.text != null && m.text!.trim().isNotEmpty)
                  Text(
                    m.text!,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      height: 1.3,
                      color: CustomColor.black,
                    ),
                  ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.bottomRight,
                  child: Text(
                    m.createdAt,
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: CustomColor.black.withValues(alpha: 0.5),
                    ),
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

// ---------------- Attachment card ----------------

class _AttachmentMessageCard extends StatelessWidget {
  final Attachment a;
  final VoidCallback onPreview;

  const _AttachmentMessageCard({required this.a, required this.onPreview});

  @override
  Widget build(BuildContext context) {
    final hasLocal = (a.path != null && a.path!.isNotEmpty);
    final hasUrl = (a.url != null && a.url!.isNotEmpty);

    Widget leading;

    if (a.isImage) {
      if (hasLocal) {
        leading = ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.file(
            File(a.path!),
            width: 44,
            height: 44,
            fit: BoxFit.cover,
          ),
        );
      } else if (hasUrl) {
        leading = ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            a.url!,
            width: 44,
            height: 44,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                color: Colors.black.withValues(alpha: .05),
                child: const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              );
            },
            errorBuilder: (_, __, ___) {
              return Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                color: Colors.black.withValues(alpha: .05),
                child: const Icon(Icons.broken_image, size: 18),
              );
            },
          ),
        );
      } else {
        leading = _iconBox(const Icon(Icons.image, size: 20));
      }
    } else {
      leading = _iconBox(
        const Icon(Icons.picture_as_pdf, size: 22, color: Colors.redAccent),
      );
    }

    return InkWell(
      onTap: onPreview,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: .04),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            leading,
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                a.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: CustomColor.black,
                ),
              ),
            ),
            const SizedBox(width: 10),
            InkWell(
              onTap: onPreview,
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: CustomColor.primaryColor.withValues(alpha: .25),
                  ),
                ),
                child: Text(
                  "Preview",
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: CustomColor.primaryColor,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconBox(Widget icon) {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: .05),
        borderRadius: BorderRadius.circular(10),
      ),
      child: icon,
    );
  }
}

// ---------------- Status Chip ----------------

class _TicketStatusChip extends StatelessWidget {
  final TicketStatus status;

  const _TicketStatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    late final String text;
    late final Color bg;
    late final Color fg;

    switch (status) {
      case TicketStatus.open:
        text = "open";
        bg = const Color(0xFFE8F4FF);
        fg = const Color(0xFF1D6EF2);
        break;
      case TicketStatus.pending:
        text = "pending";
        bg = const Color(0xFFFFF4E5);
        fg = const Color(0xFFD17A00);
        break;
      case TicketStatus.closed:
        text = "closed";
        bg = const Color(0xFFEAF7EA);
        fg = const Color(0xFF2E7D32);
        break;
    }

    return Center(
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          text,
          style: GoogleFonts.inter(
            color: fg,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

// ---------------- Ticket Info Bottom Sheet ----------------

class _TicketInfoSheet extends StatelessWidget {
  final Ticket uiTicket;
  final IndTicketDetails? details;

  const _TicketInfoSheet({
    required this.uiTicket,
    required this.details,
  });

  String _stripHtml(String input) {
    final s = input.replaceAll(RegExp(r'<[^>]*>'), ' ');
    return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  String _fmtDate(DateTime? dt) {
    if (dt == null) return '';
    final d = dt.toLocal();
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return '${d.day}/${d.month}/${d.year}, $hh:$mm';
  }

  String _fmtClosed(dynamic v) {
    if (v == null) return '';
    try {
      final dt = DateTime.parse(v.toString()).toLocal();
      return _fmtDate(dt);
    } catch (_) {
      return v.toString();
    }
  }

  Widget _row(String label, String value) {
    final v = value.trim();
    if (v.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: CustomColor.black.withValues(alpha: 0.55),
              ),
            ),
          ),
          Expanded(
            child: Text(
              v,
              style: GoogleFonts.inter(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: CustomColor.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = details;

    final ticketNo =
    (d?.ticketNo ?? uiTicket.ticketNo ?? uiTicket.id).trim();
    final subject = (d?.subject ?? uiTicket.reason).trim();
    final status = (d?.status ?? uiTicket.status.name).trim();
    final priority = (d?.priority ?? uiTicket.ticketType).trim();

    final category = (uiTicket.category.trim().isNotEmpty)
        ? uiTicket.category.trim()
        : (d?.categoryId != null ? 'Category #${d!.categoryId}' : '');

    final createdAt = (d?.createdAt != null)
        ? _fmtDate(d!.createdAt)
        : uiTicket.createdAt;

    final lastMsgAt = _fmtDate(d?.lastMessageAt);
    final closedAt = _fmtClosed(d?.closedAt);

    final description = _stripHtml(d?.description ?? '');

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    "Ticket Info",
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: CustomColor.black,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(100),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: CustomColor.profileImageContainerColor,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Icon(
                      Icons.close,
                      size: 18,
                      color: CustomColor.black.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0D000000),
                    offset: Offset(0, 2),
                    blurRadius: 4,
                    spreadRadius: -2,
                  ),
                ],
              ),
              child: (d == null)
                  ? Column(
                children: [
                  const SizedBox(height: 6),
                  const CircularProgressIndicator(strokeWidth: 2),
                  const SizedBox(height: 10),
                  Text(
                    "Loading ticket details...",
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: CustomColor.black.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              )
                  : Column(
                children: [
                  _row("Ticket No", ticketNo),
                  _row("Subject", subject),
                  _row("Status", status),
                  _row("Priority", priority),
                  _row("Category", category),
                  _row("Created At", createdAt),
                  _row("Last Message", lastMsgAt),
                  _row("Closed At", closedAt),
                  _row("Description", description),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- Preview screens ----------------

class AttachmentPreviewScreen extends StatelessWidget {
  final Attachment attachment;

  const AttachmentPreviewScreen({super.key, required this.attachment});

  @override
  Widget build(BuildContext context) {
    final hasLocal = attachment.path != null && attachment.path!.isNotEmpty;
    final hasUrl = attachment.url != null && attachment.url!.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          attachment.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.8,
          maxScale: 4.0,
          child: hasLocal
              ? Image.file(File(attachment.path!))
              : hasUrl
              ? Image.network(
            attachment.url!,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return const SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(strokeWidth: 2),
              );
            },
            errorBuilder: (_, __, ___) {
              return const Icon(Icons.broken_image,
                  color: Colors.white, size: 60);
            },
          )
              : const Icon(Icons.image, color: Colors.white, size: 60),
        ),
      ),
    );
  }
}

class PdfPreviewScreen extends StatelessWidget {
  final Attachment attachment;

  const PdfPreviewScreen({super.key, required this.attachment});

  @override
  Widget build(BuildContext context) {
    final hasLocal = attachment.path != null && attachment.path!.isNotEmpty;
    final hasUrl = attachment.url != null && attachment.url!.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 16,
        title: Text(
          attachment.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.inter(
            color: CustomColor.black,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: hasLocal
          ? SfPdfViewer.file(File(attachment.path!))
          : hasUrl
          ? SfPdfViewer.network(attachment.url!)
          : const Center(child: Text("PDF not available")),
    );
  }
}
