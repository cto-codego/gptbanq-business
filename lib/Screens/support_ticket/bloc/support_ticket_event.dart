part of 'support_ticket_bloc.dart';

@immutable
class SupportTicketEvent {}

class SupportTicketListEvent extends SupportTicketEvent {}

class SupportTicketChatEvent extends SupportTicketEvent {
  final String tId;

  SupportTicketChatEvent({required this.tId});
}

class SupportTicketChatDetailsEvent extends SupportTicketEvent {
  final  String tId;

  SupportTicketChatDetailsEvent({required this.tId});
}

class SupportTicketUserSendMessageEvent extends SupportTicketEvent {
  final String tId;
  final String message;

  SupportTicketUserSendMessageEvent({
    required this.tId,
    required this.message,
  });
}

class SupportTicketUserSendFileEvent extends SupportTicketEvent {
  final String tId;
  final File file;

  SupportTicketUserSendFileEvent({
    required this.tId,
    required this.file,
  });
}
