part of 'support_ticket_bloc.dart';

@immutable
class SupportTicketEvent {}

class SupportTicketListEvent extends SupportTicketEvent {}

class SupportTicketChatEvent extends SupportTicketEvent {
  String tId;

  SupportTicketChatEvent({required this.tId});
}

class SupportTicketChatDetailsEvent extends SupportTicketEvent {
  String tId;

  SupportTicketChatDetailsEvent({required this.tId});
}

class SupportTicketUserSendMessageEvent extends SupportTicketEvent {
  String tId;
  String message;

  SupportTicketUserSendMessageEvent({
    required this.tId,
    required this.message,
  });
}

class SupportTicketUserSendFileEvent extends SupportTicketEvent {
  String tId;
  File file;

  SupportTicketUserSendFileEvent({
    required this.tId,
    required this.file,
  });
}
