part of 'support_ticket_bloc.dart';

class SupportTicketState {
  bool? isLoading;
  StatusModel? statusModel;
  SupportTicketListModel? supportTicketListModel;
  SupportTicketChatModel? supportTicketChatModel;

  SupportTicketState({
    this.isLoading,
    this.statusModel,
    this.supportTicketListModel,
    this.supportTicketChatModel,
  });

  factory SupportTicketState.init() {
    return SupportTicketState(
        isLoading: false,
        statusModel: StatusModel(message: '', status: 222),
        supportTicketListModel:
            SupportTicketListModel(status: 222, message: "", tikets: []),
        supportTicketChatModel: SupportTicketChatModel(
            status: 222,
            message: "",
            result: Result(
              ticket: Ticket(
                  infoIcon: "",
                  tid: "",
                  ticketId: "",
                  status: "",
                  created: DateTime.now()),
              info: Info(
                transactionId: "",
                paymentMode: "",
                type: "",
                paymentReason: "",
                amount: "",
                beneficiaryName: "",
                description: "",
                status: "",
                transactionDate: DateTime.now(),
              ),
              chat: [],
            )));
  }

  SupportTicketState update({
    bool? isloading,
    StatusModel? statusModel,
    SupportTicketListModel? supportTicketListModel,
    SupportTicketChatModel? supportTicketChatModel,
  }) {
    return SupportTicketState(
      isLoading: isloading,
      statusModel: statusModel ?? this.statusModel,
      supportTicketListModel:
          supportTicketListModel ?? this.supportTicketListModel,
      supportTicketChatModel:
          supportTicketChatModel ?? this.supportTicketChatModel,
    );
  }
}
