enum TicketStatus { open, pending, closed }

class Ticket {
  final String id;        // UI display (ticket_no)
  final String backendId; // API id (numeric)
  final String ticketNo; // API id (numeric)

  final String reason;
  final String category;
  final String ticketType;
  final String ticketTime;
  final String createdAt;
  final TicketStatus status;

  Ticket({
    required this.id,
    this.backendId = "",
    this.ticketNo = "",
    required this.reason,
    required this.category,
    required this.ticketType,
    required this.ticketTime,
    required this.createdAt,
    required this.status,
  });
}


class Attachment {
  final String? path;       // local file path (before upload)
  final String? url;        // remote url (after API)
  final String name;        // file name
  final String mimeType;    // e.g. image/jpeg or application/pdf

  Attachment({
    this.path,
    this.url,
    required this.name,
    required this.mimeType,
  });

  bool get isImage => mimeType.toLowerCase().startsWith('image/');
  bool get isPdf =>
      mimeType.toLowerCase() == 'application/pdf' || name.toLowerCase().endsWith('.pdf');
}

class ChatMessage {
  final String id;
  final String ticketId;
  final bool fromMe;
  final String? text;
  final List<Attachment> attachments;
  final String createdAt; // from API string (no formatting needed)

  ChatMessage({
    required this.id,
    required this.ticketId,
    required this.fromMe,
    required this.createdAt,
    this.text,
    this.attachments = const [],
  });
}
