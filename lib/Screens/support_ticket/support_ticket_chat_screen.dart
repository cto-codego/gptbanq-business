import 'dart:async';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import '../../l10n/app_localizations.dart';
import '../../translation/dyn_text.dart';
import '../../utils/input_fields/custom_color.dart';
import '../../widgets/app_bar/default_app_bar_widget.dart';
import '../../widgets/toast/custom_toast.dart';
import 'bloc/support_ticket_bloc.dart';
import 'model/support_ticket_chat_model.dart';

enum ChatMessageType { text, image, file }

class SupportTicketChatScreen extends StatefulWidget {
  final String ticketCode;
  final String ticketTitle;

  const SupportTicketChatScreen({
    super.key,
    required this.ticketCode,
    required this.ticketTitle,
  });

  @override
  State<SupportTicketChatScreen> createState() =>
      _SupportTicketChatScreenState();
}

class _SupportTicketChatScreenState extends State<SupportTicketChatScreen> {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  final SupportTicketBloc _supportTicketBloc = SupportTicketBloc();
  final TextEditingController _msgCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();

  // optimistic UI buffer
  final List<_ChatMessage> _pending = <_ChatMessage>[];

  // scroll control for reversed list
  Timer? _scrollDebounce;
  int _lastLen = 0;
  bool _scrolling = false;

  // loading control
  bool _reloadInFlight = false;
  bool _initialLoadDone = false;

  // cache the latest whole model for app bar info icon + sheet
  SupportTicketChatModel? _lastModel;

  @override
  void initState() {
    super.initState();
    firebaseCloudMessaging_Listeners(context);

    _supportTicketBloc
        .add(SupportTicketChatDetailsEvent(tId: widget.ticketCode));
  }

  void _loadAll() {
    _supportTicketBloc
        .add(SupportTicketChatDetailsEvent(tId: widget.ticketCode));
  }

  @override
  void dispose() {
    _scrollDebounce?.cancel();
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  // Debounced, safe auto-scroll for reverse:true
  void _scheduleScroll() {
    _scrollDebounce?.cancel();
    _scrollDebounce = Timer(const Duration(milliseconds: 120), () async {
      if (!_scrollCtrl.hasClients) return;
      final pos = _scrollCtrl.position;
      final atBottom = (pos.pixels <= pos.minScrollExtent + 24);
      if (atBottom || _lastLen == 0) {
        await _safeAnimateTo(pos.minScrollExtent);
      }
    });
  }

  Future<void> _safeAnimateTo(double offset) async {
    if (_scrolling || !_scrollCtrl.hasClients) return;
    _scrolling = true;
    try {
      await _scrollCtrl.animateTo(
        offset,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    } finally {
      _scrolling = false;
    }
  }

  // PDF viewer
  void _openPdfViewer(String source) {
    final t = AppLocalizations.of(context)!;
    showModalBottomSheet(
      useSafeArea: true,
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        final height = MediaQuery.of(context).size.height * 0.92;
        final isNetwork = source.startsWith('http');
        return SizedBox(
          height: height,
          child: Column(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    const Icon(Icons.picture_as_pdf),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DynText(
                        Uri.tryParse(source)?.pathSegments.last ??
                            t.documentFileLabel, // "Document.pdf"
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                            fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ),
                    IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close)),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: isNetwork
                    ? SfPdfViewer.network(source,
                        canShowScrollHead: true, canShowPaginationDialog: true)
                    : SfPdfViewer.file(File(source),
                        canShowScrollHead: true, canShowPaginationDialog: true),
              ),
            ],
          ),
        );
      },
    );
  }

  // Info icon presence
  bool get _hasInfoIcon {
    final v = _lastModel?.result?.ticket?.infoIcon; // expect "0"/"1"
    if (v == null) return false;
    return v == '1';
    if (v is int) return v == 1;
    return false;
  }

  // Info popup
  void _showInfoPopup() {
    final t = AppLocalizations.of(context)!;
    final info = _lastModel?.result?.info;
    if (info == null) return;
    final dateFmt = DateFormat('yyyy-MM-dd HH:mm');

    showModalBottomSheet(
      useSafeArea: true,
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        Widget row(String k, String? v) => Padding(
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
                  Expanded(
                    child: DynText(
                      v ?? '-',
                      textAlign: TextAlign.right,
                      style: GoogleFonts.inter(
                        color: CustomColor.black,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            );

        final height = MediaQuery.of(context).size.height * 0.6;

        return SizedBox(
          height: height,
          child: Column(
            children: [
              // Header with drag handle
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Center(
                        child: Container(
                          width: 36,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.black12,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    DynText(
                      t.transactionDetailsTitle,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    InkWell(
                      child: const Icon(Icons.close),
                      onTap: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: CustomColor.hubContainerBgColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        row(t.transactionIdLabel, info.transactionId),
                        row(t.paymentModeLabel, info.paymentMode),
                        row(t.typeLabel, info.type),
                        row(t.paymentReasonLabel, info.paymentReason),
                        row(t.amountLabel, info.amount),
                        row(t.beneficiaryNameLabel, info.beneficiaryName),
                        row(t.descriptionLabel, info.description),
                        row(t.statusLabel, info.status),
                        row(
                          t.transactionDateLabel,
                          info.transactionDate != null
                              ? dateFmt.format(info.transactionDate!)
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  // Send text with optimistic bubble
  void _sendText() {
    final t = AppLocalizations.of(context)!;
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;

    _pending.add(_ChatMessage(
      type: ChatMessageType.text,
      text: text,
      isMe: true,
      time: DateTime.now(),
      timeAgo: t.uploadingLabel,
      // "uploading…" (initial display)
      mediaUrl: null,
      senderName: 'You',
      isSeen: false,
      isPending: true,
      isPdf: false,
    ));
    setState(() {});
    _scheduleScroll();

    _msgCtrl.clear();

    _supportTicketBloc.add(
      SupportTicketUserSendMessageEvent(tId: widget.ticketCode, message: text),
    );
  }

  // Pick ONE image (png/jpg/jpeg) and send
  Future<void> _pickAndSendImage() async {
    final r = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['png', 'jpg', 'jpeg'],
      allowMultiple: false,
    );
    final path = (r?.files.isNotEmpty ?? false) ? r!.files.first.path : null;
    if (path == null) return;

    _optimisticSendFile(path);
    _supportTicketBloc.add(
      SupportTicketUserSendFileEvent(tId: widget.ticketCode, file: File(path)),
    );
  }

  // Pick ONE pdf and send
  Future<void> _pickAndSendPdf() async {
    final r = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      allowMultiple: false,
    );
    final path = (r?.files.isNotEmpty ?? false) ? r!.files.first.path : null;
    if (path == null) return;

    _optimisticSendFile(path);
    _supportTicketBloc.add(
      SupportTicketUserSendFileEvent(tId: widget.ticketCode, file: File(path)),
    );
  }

  void _optimisticSendFile(String path) {
    final t = AppLocalizations.of(context)!;
    final ext = path.split('.').last.toLowerCase();
    final isImage = ['png', 'jpg', 'jpeg'].contains(ext);
    final isPdf = ext == 'pdf';

    _pending.add(_ChatMessage(
      type: isImage ? ChatMessageType.image : ChatMessageType.file,
      text: isImage ? null : path.split(Platform.pathSeparator).last,
      isMe: true,
      time: DateTime.now(),
      timeAgo: t.uploadingLabel,
      // "uploading…"
      mediaUrl: path,
      // local preview
      senderName: 'You',
      isSeen: false,
      isPending: true,
      isPdf: isPdf,
    ));
    setState(() {});
    _scheduleScroll();
  }

  Future<void> _openAttachmentSheet() async {
    final t = AppLocalizations.of(context)!;
    final choice = await showModalBottomSheet<String>(
      context: context,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.photo),
            title: DynText(t.attachmentImage), // "Image"
            onTap: () => Navigator.pop(context, 'image'),
          ),
          ListTile(
            leading: const Icon(Icons.picture_as_pdf),
            title: DynText(t.attachmentPdf), // "PDF"
            onTap: () => Navigator.pop(context, 'pdf'),
          ),
        ]),
      ),
    );
    if (choice == 'image') {
      await _pickAndSendImage();
    } else if (choice == 'pdf') {
      await _pickAndSendPdf();
    }
  }

  // API → UI mapping
  _ChatMessage _fromApi(Chat c) {
    final t = AppLocalizations.of(context)!;
    final isMe = (c.isSentByUser ?? "0") == "1";
    final sender = isMe
        ? (c.userName?.trim().isNotEmpty == true ? c.userName : "You")
        : (c.adminName ?? "Admin");
    final mt = (c.msgType ?? '').toLowerCase();
    final seen = (c.isRead ?? "0") == "1";

    bool isImageType(String s) =>
        s == 'png' || s == 'jpg' || s == 'jpeg' || s == 'image' || s == 'photo';

    ChatMessageType type;
    String? text;
    String? mediaUrl;

    if (mt == 'text') {
      type = ChatMessageType.text;
      text = c.message ?? '';
    } else if (isImageType(mt)) {
      type = ChatMessageType.image;
      mediaUrl = c.file;
    } else if (mt == 'pdf') {
      type = ChatMessageType.file;
      mediaUrl = c.file;
      text = _inferNameFromUrl(c.file) ?? t.documentFileLabel;
    } else {
      final ext = _extOf(c.file);
      if (isImageType(ext)) {
        type = ChatMessageType.image;
        mediaUrl = c.file;
      } else if ((c.file ?? '').isNotEmpty) {
        type = ChatMessageType.file;
        mediaUrl = c.file;
        text =
            _inferNameFromUrl(c.file) ?? t.attachmentFileLabel; // "Attachment"
      } else {
        type = ChatMessageType.text;
        text = c.message ?? '';
      }
    }

    return _ChatMessage(
      type: type,
      text: text,
      isMe: isMe,
      time: null,
      timeAgo: c.timeAgo,
      mediaUrl: mediaUrl,
      senderName: sender,
      isSeen: seen,
      isPending: false,
      isPdf: (mt == 'pdf') || (_extOf(mediaUrl) == 'pdf'),
    );
  }

  String _extOf(String? url) {
    final u = url ?? '';
    final p = Uri.tryParse(u)?.path.toLowerCase() ?? u.toLowerCase();
    final i = p.lastIndexOf('.');
    return i == -1 ? '' : p.substring(i + 1);
  }

  String? _inferNameFromUrl(String? url) =>
      Uri.tryParse(url ?? '')?.pathSegments.last;

  Future<void> _reload() async => _loadAll();

  DateTime? _lastAutoRefreshAt;

  bool _canAutoRefresh() {
    // 800ms cooldown to avoid rapid re-triggers
    return _lastAutoRefreshAt == null ||
        DateTime.now().difference(_lastAutoRefreshAt!) >
            const Duration(milliseconds: 800);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: DefaultAppBarWidget(
        title:
            "${t.ticketPrefix} ${widget.ticketTitle.isNotEmpty ? widget.ticketTitle : widget.ticketCode}",
        // "Ticket - {code/title}"
        rightWidget: _hasInfoIcon == false
            ? InkWell(
                onTap: _showInfoPopup, child: const Icon(Icons.info_outline))
            : const SizedBox.shrink(),
      ),
      backgroundColor: CustomColor.notificationBgColor,
      body: SafeArea(
        child: BlocListener(
          bloc: _supportTicketBloc,
          listener: (context, SupportTicketState state) {
            final ok = state.statusModel?.status == 1;
            final loaded = state.isLoading == false &&
                state.supportTicketChatModel?.result?.chat != null;

            // --- ERROR: status == 0 → show error + reload once ---
            if (state.statusModel?.status == 0 &&
                !_reloadInFlight &&
                _canAutoRefresh()) {
              CustomToast.showError(
                context,
                t.sorryTitle,
                state.statusModel?.message ?? "Something went wrong.",
              );

              _reloadInFlight = true; // lock
              _lastAutoRefreshAt = DateTime.now();
              _loadAll(); // ← your API call
              return; // stop further handling in this tick
            }

            if (state.supportTicketChatModel?.status == 0) {
              CustomToast.showError(
                context,
                t.sorryTitle,
                state.supportTicketChatModel?.message ??
                    "Something went wrong.",
              );
            }

            // cache model for app bar info + mark initial load
            if (loaded) {
              _lastModel = state.supportTicketChatModel;
              if (!_initialLoadDone) _initialLoadDone = true;
            }

            // send success -> one reload, no global spinner
            if (ok && !_reloadInFlight) {
              _reloadInFlight = true;
              _loadAll();
              return;
            }

            // after reload finishes
            if (_reloadInFlight && loaded) {
              _pending.clear();
              _reloadInFlight = false;
              _scheduleScroll();
              setState(() {});
            }
          },
          child: BlocBuilder(
            bloc: _supportTicketBloc,
            builder: (context, SupportTicketState state) {
              final apiChats =
                  state.supportTicketChatModel?.result?.chat ?? const <Chat>[];
              final msgs = apiChats.map(_fromApi).toList();

              // reverse:true => index 0 is bottom. Put pending first to appear at bottom.
              final merged = <_ChatMessage>[
                ..._pending,
                ...msgs,
              ];

              // only show spinner during very first load
              final showListSpinner = (state.isLoading == true) &&
                  (!_initialLoadDone) &&
                  msgs.isEmpty;

              // schedule scroll only when item count changes
              if (merged.length != _lastLen) {
                _lastLen = merged.length;
                _scheduleScroll();
              }

              return Column(
                children: [
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _reload,
                      child: Stack(
                        children: [
                          ListView.builder(
                            controller: _scrollCtrl,
                            reverse: true,
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                            itemCount: merged.length,
                            itemBuilder: (context, i) => _ChatBubble(
                              message: merged[i],
                              onOpenPdf: _openPdfViewer,
                            ),
                          ),
                          if (showListSpinner)
                            const Align(
                              alignment: Alignment.center,
                              child: SizedBox(
                                height: 20,
                                width: 20,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (state.supportTicketChatModel?.result?.ticket?.status ==
                      "0")
                    //status = 0 => ticket is open, status = 1 => ticket is closed
                    _Composer(
                      controller: _msgCtrl,
                      onSend: _sendText,
                      onAttach: _openAttachmentSheet,
                    )
                  else if (state
                          .supportTicketChatModel?.result?.ticket?.status ==
                      "1")
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Center(
                        child: DynText(
                          t.ticketClosedMessage,
                          // "This ticket has been closed"
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                              color: Colors.red, fontSize: 14),
                        ),
                      ),
                    )
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  void iosPermission() async {
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
        alert: true, badge: true, sound: true);

    debugPrint("123Settings registered: ${settings.authorizationStatus}");
  }

  void firebaseCloudMessaging_Listeners(BuildContext context) {
    FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    void handleFirebaseMessage(RemoteMessage message) async {
      try {
        final data = message.data;
        final category = data['category'];

        if (message.notification == null || category == null) return;

        switch (category) {
          case 'ticket_chat':
            final uniqueId = data['unique_id'];
            if (uniqueId != null) {
              _supportTicketBloc
                  .add(SupportTicketChatDetailsEvent(tId: widget.ticketCode));
            }
            break;

          default:
            debugPrint('[Firebase] Unhandled category: $category');
        }
      } catch (e, stack) {
        debugPrint('[Firebase Error] $e');
        debugPrint(stack.toString());
      }
    }

    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        debugPrint('[Firebase] App launched via push (terminated state)');
        handleFirebaseMessage(message);
      }
    });

    FirebaseMessaging.onMessage.listen((message) {
      debugPrint('[Firebase] Foreground message received');
      handleFirebaseMessage(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      debugPrint('[Firebase] App opened via notification');
      handleFirebaseMessage(message);
    });

// Background handler remains separate
    FirebaseMessaging.onBackgroundMessage(myBackgroundMessageHandler);
  }
}

class _Composer extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback onAttach;

  const _Composer({
    required this.controller,
    required this.onSend,
    required this.onAttach,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Container(
      color: CustomColor.dashboardBgColor,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Row(
        children: [
          SizedBox(
            height: 44,
            width: 44,
            child: ElevatedButton(
              onPressed: onAttach,
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.zero,
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Icon(Icons.attach_file,
                  color: Colors.black.withValues(alpha:0.65), size: 20),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              minLines: 1,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: t.typeMessageHint,
                // "Type a message"
                hintStyle:
                    GoogleFonts.inter(color: Colors.black.withValues(alpha:0.4)),
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: const BorderRadius.all(Radius.circular(12)),
                  borderSide: BorderSide(
                      color: Colors.black.withValues(alpha:0.08), width: 1),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: const BorderRadius.all(Radius.circular(12)),
                  borderSide: BorderSide(
                      color: Colors.black.withValues(alpha:0.08), width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: const BorderRadius.all(Radius.circular(12)),
                  borderSide:
                      BorderSide(color: CustomColor.primaryColor, width: 1),
                ),
              ),
              style: GoogleFonts.inter(
                  color: Colors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w500),
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 44,
            width: 44,
            child: ElevatedButton(
              onPressed: onSend,
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.zero,
                backgroundColor: CustomColor.primaryColor,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: const Icon(Icons.send, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final _ChatMessage message;
  final void Function(String pdfSource) onOpenPdf;

  const _ChatBubble({required this.message, required this.onOpenPdf});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final isMe = message.isMe;
    final align = isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final radius = BorderRadius.only(
      topLeft: const Radius.circular(14),
      topRight: const Radius.circular(14),
      bottomLeft: isMe ? const Radius.circular(14) : const Radius.circular(4),
      bottomRight: isMe ? const Radius.circular(4) : const Radius.circular(14),
    );
    final bubbleColor = isMe ? CustomColor.primaryColor : Colors.white;
    final textColor = isMe ? Colors.white : Colors.black;

    Widget content;
    switch (message.type) {
      case ChatMessageType.text:
        content = DynText(
          message.text ?? '',
          style: GoogleFonts.inter(
              color: textColor, fontSize: 14, fontWeight: FontWeight.w500),
        );
        break;
      case ChatMessageType.image:
        {
          final src = message.mediaUrl ?? '';
          final maxW = MediaQuery.of(context).size.width * 0.7;
          content = Stack(
            alignment: Alignment.bottomRight,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxW),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: src.startsWith('http')
                      ? Image.network(src, fit: BoxFit.cover)
                      : Image.file(File(src), fit: BoxFit.cover),
                ),
              ),
            ],
          );
          break;
        }
      case ChatMessageType.file:
        {
          final name = message.text ??
              AppLocalizations.of(context)!.attachmentFileLabel; // "Attachment"
          final isPdf = message.isPdf ?? false;
          final icon = isPdf ? Icons.picture_as_pdf : Icons.insert_drive_file;
          final maxW = MediaQuery.of(context).size.width * 0.7;

          content = ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxW),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Expanded(
                  // prevents horizontal overflow
                  child: _FileTile(
                    name: name,
                    urlOrPath: message.mediaUrl,
                    icon: icon,
                    iconColor: textColor.withValues(alpha:0.9),
                    textColor: textColor,
                    isPdf: isPdf,
                    onOpenPdf: onOpenPdf,
                  ),
                ),
              ],
            ),
          );
          break;
        }
    }

    return Padding(
      padding: EdgeInsets.only(
          top: 6, bottom: 6, left: isMe ? 80 : 0, right: isMe ? 0 : 80),
      child: Column(
        crossAxisAlignment: align,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 4, left: 4, right: 4),
            child: DynText(
              message.senderName ?? '',
              style: GoogleFonts.inter(
                  fontSize: 11, color: Colors.black.withValues(alpha:0.45)),
            ),
          ),
          Container(
            padding: message.type == ChatMessageType.text
                ? const EdgeInsets.symmetric(horizontal: 12, vertical: 10)
                : const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: radius,
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha:0.06),
                    offset: const Offset(0, 2),
                    blurRadius: 4,
                    spreadRadius: -1),
              ],
            ),
            child: content,
          ),
          const SizedBox(height: 4),
          _MetaRow(message: message),
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final _ChatMessage message;

  const _MetaRow({required this.message});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final isMe = message.isMe;
    final timeText = message.time != null
        ? _fmtTime(message.time!)
        : (message.timeAgo ?? '');
    final style = GoogleFonts.inter(
        color: Colors.black.withValues(alpha:0.45),
        fontSize: 11,
        fontWeight: FontWeight.w500);

    Widget? statusWidget;
    if (isMe) {
      statusWidget = Row(mainAxisSize: MainAxisSize.min, children: [
        if (message.isPending == true)
          const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2))
        else
          Icon(Icons.done_all,
              size: 14,
              color: (message.isSeen ?? false)
                  ? CustomColor.primaryColor
                  : Colors.black.withValues(alpha:0.45)),
        const SizedBox(width: 4),
        DynText(
          message.isPending == true
              ? t.sendingLabel // "Sending"
              : ((message.isSeen ?? false) ? t.seenLabel : ''),
          style: style,
        ),
      ]);
    }

    return Row(
      mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        DynText(timeText, style: style),
        if (statusWidget != null) ...[const SizedBox(width: 6), statusWidget],
      ],
    );
  }

  String _fmtTime(DateTime t) {
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }
}

class _FileTile extends StatelessWidget {
  final String name;
  final String? urlOrPath;
  final IconData icon;
  final Color iconColor;
  final Color textColor;
  final bool isPdf;
  final void Function(String pdfSource) onOpenPdf;

  const _FileTile({
    required this.name,
    this.urlOrPath,
    required this.icon,
    required this.iconColor,
    required this.textColor,
    required this.isPdf,
    required this.onOpenPdf,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final u = urlOrPath ?? '';
        if (u.isEmpty) return;
        if (isPdf) {
          onOpenPdf(u);
          return;
        }
        final uri = Uri.tryParse(u);
        if (uri == null) return;
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: DynText(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                  color: textColor, fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatMessage {
  final ChatMessageType type;
  final String? text; // text or file name
  final bool isMe; // is_sent_by_user == "1"
  final DateTime? time;
  final String? timeAgo;
  final String? mediaUrl; // image/pdf URL or local path
  final String? senderName;
  final bool? isSeen;

  // optimistic flags
  final bool? isPending; // not used for per-item spinner now
  final bool? isPdf; // hint for file bubbles

  _ChatMessage({
    required this.type,
    this.text,
    required this.isMe,
    this.time,
    this.timeAgo,
    this.mediaUrl,
    this.senderName,
    this.isSeen,
    this.isPending,
    this.isPdf,
  });

  _ChatMessage copyWith({
    ChatMessageType? type,
    String? text,
    bool? isMe,
    DateTime? time,
    String? timeAgo,
    String? mediaUrl,
    String? senderName,
    bool? isSeen,
    bool? isPending,
    bool? isPdf,
  }) {
    return _ChatMessage(
      type: type ?? this.type,
      text: text ?? this.text,
      isMe: isMe ?? this.isMe,
      time: time ?? this.time,
      timeAgo: timeAgo ?? this.timeAgo,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      senderName: senderName ?? this.senderName,
      isSeen: isSeen ?? this.isSeen,
      isPending: isPending ?? this.isPending,
      isPdf: isPdf ?? this.isPdf,
    );
  }
}

Future myBackgroundMessageHandler(RemoteMessage message) async {
  final dynamic data = message.data;
  if (data != null) {
    debugPrint(
        'dashboard screen on myBackgroundMessageHandler dashboard $data');
  }

  if (message.notification != null) {
    debugPrint(
        'dashboard screen on myBackgroundMessageHandler dashboard $message');
    // final dynamic notification = message.notification;
  }
}
