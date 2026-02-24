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

class UserGetTicketTokenEvent extends SupportTicketEvent {}

class UserTicketCategoriesEvent extends SupportTicketEvent {}

class UserTicketListEvent extends SupportTicketEvent {}

class UserMetaDataEvent extends SupportTicketEvent {}

class CreateTicketEvent extends SupportTicketEvent {
  String subject;
  String category;
  String priority;
  String message;
  List<File>? files;

  CreateTicketEvent(
      {required this.subject,
      required this.category,
      required this.priority,
      required this.message,
      this.files});
}

class TicketDetailsEvent extends SupportTicketEvent {
  String ticketId;

  TicketDetailsEvent({required this.ticketId});
}

class TicketMessageListEvent extends SupportTicketEvent {
  String ticketId;

  TicketMessageListEvent({required this.ticketId});
}

class UserTicketMessageSendEvent extends SupportTicketEvent {
  String ticketId;
  String message;
  List<File>? files;

  UserTicketMessageSendEvent(
      {required this.ticketId, required this.message, this.files});
}
