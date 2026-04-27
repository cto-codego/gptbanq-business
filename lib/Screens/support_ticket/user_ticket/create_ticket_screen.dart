import 'dart:io';

import 'package:gptbanqbusiness/cutom_weidget/cutom_progress_bar.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:gptbanqbusiness/utils/user_data_manager.dart';
import 'package:gptbanqbusiness/widgets/buttons/primary_button_widget.dart';
import 'package:gptbanqbusiness/widgets/toast/custom_toast.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../bloc/support_ticket_bloc.dart'; // ✅ add

class CreateTicketScreen extends StatefulWidget {
  const CreateTicketScreen({super.key});

  @override
  State<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends State<CreateTicketScreen> {
  final subjectC = TextEditingController();
  final messageC = TextEditingController();
  final subjectFocus = FocusNode();

  final ImagePicker _imagePicker = ImagePicker();

  // ✅ NEW: Bloc (same structure like your list screen)
  final SupportTicketBloc _supportTicketBloc = SupportTicketBloc();

  // ✅ NEW: category init guard
  bool _categoryInitialized = false;

  // Priority mapping (label shown to user, value used for API) ✅ keep static
  final priorities = <Map<String, String>>[
    {"label": "Normal", "value": "medium"},
    {"label": "Urgent (High Priority)", "value": "high"},
    {"label": "Very Urgent / Critical (Immediate Priority)", "value": "urgent"},
  ];

  int selectedCategoryId = 1;
  String selectedPriorityValue = "urgent";

  final List<_AttachmentItem> attachments = [];

  @override
  void initState() {
    super.initState();

    // ✅ Call 2 events on screen start
    _supportTicketBloc.add(UserTicketCategoriesEvent());
    _supportTicketBloc.add(UserMetaDataEvent());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!subjectFocus.hasFocus) subjectFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _supportTicketBloc.close(); // ✅ close bloc
    subjectC.dispose();
    messageC.dispose();
    subjectFocus.dispose();
    super.dispose();
  }

  // -------------------- NEW helpers (safe for any model shape) --------------------

  int _catId(dynamic c) {
    if (c == null) return 0;

    // object fields
    try {
      final v = c.id;
      if (v is int) return v;
      if (v is String) return int.tryParse(v) ?? 0;
    } catch (_) {}

    // map fields
    try {
      final v = c['id'];
      if (v is int) return v;
      if (v is String) return int.tryParse(v) ?? 0;
    } catch (_) {}

    // fallback keys (if backend uses different names)
    try {
      final v = c.categoryId;
      if (v is int) return v;
    } catch (_) {}

    try {
      final v = c['category_id'];
      if (v is int) return v;
      if (v is String) return int.tryParse(v) ?? 0;
    } catch (_) {}

    return 0;
  }

  String _catName(dynamic c) {
    if (c == null) return '';

    try {
      final v = c.name;
      if (v != null) return v.toString();
    } catch (_) {}

    try {
      final v = c['name'];
      if (v != null) return v.toString();
    } catch (_) {}

    try {
      final v = c.categoryName;
      if (v != null) return v.toString();
    } catch (_) {}

    try {
      final v = c['category_name'];
      if (v != null) return v.toString();
    } catch (_) {}

    return '';
  }

  int? _safeSelectedCategoryId(List<dynamic> cats) {
    if (cats.isEmpty) return null;

    final ids = cats.map(_catId).where((x) => x != 0).toList();
    if (ids.isEmpty) return null;

    // init once with first valid id
    if (!_categoryInitialized) {
      _categoryInitialized = true;
      selectedCategoryId = ids.first;
      return selectedCategoryId;
    }

    // if selected id is not available anymore, fallback to first
    if (!ids.contains(selectedCategoryId)) {
      selectedCategoryId = ids.first;
    }

    return selectedCategoryId;
  }

  // -------------------- your original code below --------------------

  String _formatBytes(int bytes) {
    const suffixes = ['B', 'KB', 'MB', 'GB'];
    double size = bytes.toDouble();
    int i = 0;
    while (size >= 1024 && i < suffixes.length - 1) {
      size /= 1024;
      i++;
    }
    return "${size.toStringAsFixed(i == 0 ? 0 : 1)} ${suffixes[i]}";
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? xfile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (xfile == null) return;

      final file = File(xfile.path);
      final bytes = await file.length();
      final fileName = (xfile.name.isNotEmpty)
          ? xfile.name
          : "image_${DateTime.now().millisecondsSinceEpoch}.jpg";

      setState(() {
        attachments.add(
          _AttachmentItem(
            type: _AttachmentType.image,
            fileName: fileName,
            sizeLabel: _formatBytes(bytes),
            filePath: xfile.path,
          ),
        );
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Image pick failed: $e")),
      );
    }
  }

  Future<void> _pickPdfFromFiles() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: false,
        withData: false,
      );

      if (result == null || result.files.isEmpty) return;

      final picked = result.files.first;
      final path = picked.path;
      if (path == null) return;

      final file = File(path);
      final bytes = await file.length();

      setState(() {
        attachments.add(
          _AttachmentItem(
            type: _AttachmentType.pdf,
            fileName: picked.name,
            sizeLabel: _formatBytes(bytes),
            filePath: path,
          ),
        );
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("PDF pick failed: $e")),
      );
    }
  }

  void _showPickFilePopup() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Select file type",
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: CustomColor.black,
                        ),
                      ),
                      InkWell(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: Icon(
                            Icons.close_rounded,
                            size: 24,
                            color: CustomColor.primaryColor,
                          )),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _SelectTile(
                  icon: Icons.image_rounded,
                  title: "Choose Image",
                  subtitle: "PNG / JPG",
                  onTap: () {
                    Navigator.pop(context);
                    _pickImageFromGallery();
                  },
                ),
                const SizedBox(height: 10),
                _SelectTile(
                  icon: Icons.picture_as_pdf_rounded,
                  title: "Choose PDF",
                  subtitle: "PDF document",
                  onTap: () {
                    Navigator.pop(context);
                    _pickPdfFromFiles();
                  },
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }

  void _submitCreateTicket() {
    final subject = subjectC.text.trim();
    final msg = messageC.text.trim();

    if (subject.isEmpty || msg.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter Subject and Message")),
      );
      return;
    }

    final files = attachments
        .where((e) => e.filePath != null && e.filePath!.trim().isNotEmpty)
        .map((e) => File(e.filePath!))
        .toList();

    _supportTicketBloc.add(
      CreateTicketEvent(
        subject: subject,
        category: selectedCategoryId.toString(),
        priority: selectedPriorityValue,
        message: msg,
        files: files,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColor.notificationBgColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 18),
          color: CustomColor.primaryColor,
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Create Ticket",
          style: GoogleFonts.inter(
            color: CustomColor.black,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      // ✅ Body now follows your bloc structure like list screen (design same)
      body: BlocListener<SupportTicketBloc, SupportTicketState>(
        bloc: _supportTicketBloc,
        // ✅ NEW: listener only runs when create/meta/categories actually change
        listenWhen: (prev, curr) {
          final prevCreateMsg = (prev.createTicketModel?.message ?? '').trim();
          final currCreateMsg = (curr.createTicketModel?.message ?? '').trim();

          final prevCreateStatus = prev.createTicketModel?.status;
          final currCreateStatus = curr.createTicketModel?.status;

          final createChanged = (prevCreateStatus != currCreateStatus) ||
              (prevCreateMsg != currCreateMsg && currCreateMsg.isNotEmpty);

          final catFailedNow = prev.ticketCategoriesModel?.status !=
                  curr.ticketCategoriesModel?.status &&
              curr.ticketCategoriesModel?.status == false;

          final metaFailedNow = prev.userMetaDataModel?.status !=
                  curr.userMetaDataModel?.status &&
              curr.userMetaDataModel?.status == 0;

          return createChanged || catFailedNow || metaFailedNow;
        },

        listener: (context, state) {
          // ✅ Create Ticket: only react if message is not empty
          final create = state.createTicketModel;
          final createMsg = (create?.message ?? '').trim();

          if (createMsg.isNotEmpty) {
            if (create?.status == true) {
              final ticketId = create?.createTicketDetails?.ticketId;
              if (ticketId != null) {
                UserDataManager().userTicketIdSave(ticketId.toString());
              }

              CustomToast.showSuccess(context, "Success!", createMsg);
              Navigator.pushNamedAndRemoveUntil(
                context,
                'openTicketListScreen',
                (r) => true,
              );
            } else {
              CustomToast.showError(context, "Sorry!", createMsg);
            }
          }

          // ✅ Categories error
          if (state.ticketCategoriesModel?.status == false) {
            final msg = (state.ticketCategoriesModel?.message ?? '').trim();
            if (msg.isNotEmpty) {
              CustomToast.showError(context, "Sorry!", msg);
            }
          }

          // ✅ Metadata error
          if (state.userMetaDataModel?.status == 0) {
            final msg = (state.userMetaDataModel?.message ?? '').trim();
            if (msg.isNotEmpty) {
              CustomToast.showError(context, "Sorry!", msg);
            }
          }
        },
        child: BlocBuilder<SupportTicketBloc, SupportTicketState>(
          bloc: _supportTicketBloc,
          builder: (context, state) {
            final cats =
                (state.ticketCategoriesModel?.data ?? []).cast<dynamic>();
            final safeValue = _safeSelectedCategoryId(cats);

            return ProgressHUD(
              inAsyncCall: state.isLoading ?? false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Please fill the details below.",
                      style: GoogleFonts.inter(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: CustomColor.black.withValues(alpha: 0.55),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _FieldLabel("Subject"),
                    const SizedBox(height: 6),
                    TextField(
                      controller: subjectC,
                      focusNode: subjectFocus,
                      textInputAction: TextInputAction.next,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: CustomColor.black,
                      ),
                      decoration: _inputDecoration("Need help with login"),
                    ),
                    const SizedBox(height: 12),

                    // ✅ Category dropdown (dynamic) — UI same
                    _Box(
                      title: "Category",
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: safeValue,
                          isExpanded: true,
                          items: [
                            for (final c in cats)
                              DropdownMenuItem<int>(
                                value: _catId(c),
                                child: Text(
                                  _catName(c),
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              )
                          ],
                          onChanged: (v) => setState(() {
                            if (v != null) selectedCategoryId = v;
                          }),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),
                    _Box(
                      title: "Priority (value)",
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedPriorityValue,
                          isExpanded: true,
                          items: [
                            for (final p in priorities)
                              DropdownMenuItem<String>(
                                value: p["value"],
                                child: Text(
                                  "${p["label"]}",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                          onChanged: (v) => setState(() {
                            selectedPriorityValue = v ?? selectedPriorityValue;
                          }),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _FieldLabel("Message"),
                    const SizedBox(height: 6),
                    TextField(
                      controller: messageC,
                      maxLines: 5,
                      textInputAction: TextInputAction.done,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: CustomColor.black,
                      ),
                      decoration:
                          _inputDecoration("Write your issue details..."),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _FieldLabel("Files (Image / PDF)")),
                        TextButton.icon(
                          onPressed: _showPickFilePopup,
                          icon: const Icon(Icons.attach_file_rounded, size: 18),
                          label: Text(
                            "Add file",
                            style:
                                GoogleFonts.inter(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    if (attachments.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: CustomColor.profileImageContainerColor,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          children: [
                            for (int i = 0; i < attachments.length; i++)
                              _AttachmentRow(
                                item: attachments[i],
                                onRemove: () =>
                                    setState(() => attachments.removeAt(i)),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                    ] else ...[
                      Text(
                        "No files added.",
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: CustomColor.black.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: PrimaryButtonWidget(
                        buttonText: "Create Ticket",
                        onPressed: _submitCreateTicket,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/* -------------------- UI Widgets -------------------- */

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.inter(
        fontSize: 12.5,
        fontWeight: FontWeight.w800,
        color: CustomColor.black.withValues(alpha: 0.75),
      ),
    );
  }
}

class _Box extends StatelessWidget {
  final String title;
  final Widget child;

  const _Box({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: CustomColor.profileImageContainerColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: CustomColor.black.withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}

class _SelectTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SelectTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: CustomColor.profileImageContainerColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 22, color: CustomColor.black.withValues(alpha: 0.7)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: CustomColor.black,
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: CustomColor.black.withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                color: CustomColor.black.withValues(alpha: 0.4)),
          ],
        ),
      ),
    );
  }
}

class _AttachmentRow extends StatelessWidget {
  final _AttachmentItem item;
  final VoidCallback onRemove;

  const _AttachmentRow({
    required this.item,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final isPdf = item.type == _AttachmentType.pdf;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          Icon(
            isPdf ? Icons.picture_as_pdf_rounded : Icons.image_rounded,
            size: 20,
            color: CustomColor.black.withValues(alpha: 0.7),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: CustomColor.black.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  "${isPdf ? "PDF" : "Image"} • ${item.sizeLabel} • Tap to preview",
                  style: GoogleFonts.inter(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: CustomColor.black.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onRemove,
            icon: const Icon(Icons.close_rounded, size: 18),
          ),
        ],
      ),
    );
  }
}

InputDecoration _inputDecoration(String hint) {
  return InputDecoration(
    hintText: hint,
    hintStyle: GoogleFonts.inter(
      fontSize: 13.5,
      fontWeight: FontWeight.w600,
      color: CustomColor.black.withValues(alpha: 0.4),
    ),
    filled: true,
    fillColor: CustomColor.profileImageContainerColor,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.06)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: CustomColor.primaryColor.withValues(alpha: 0.6)),
    ),
  );
}

/* -------------------- Attachment Model -------------------- */

enum _AttachmentType { image, pdf }

class _AttachmentItem {
  final _AttachmentType type;
  final String fileName;
  final String sizeLabel;
  final String? filePath;

  _AttachmentItem({
    required this.type,
    required this.fileName,
    required this.sizeLabel,
    this.filePath,
  });
}
