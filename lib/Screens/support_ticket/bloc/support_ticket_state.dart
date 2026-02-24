part of 'support_ticket_bloc.dart';

class SupportTicketState {
  bool? isLoading;
  StatusModel? statusModel;
  SupportTicketListModel? supportTicketListModel;
  SupportTicketChatModel? supportTicketChatModel;
  UserGetTicketTokenModel? userGetTicketTokenModel;
  TicketCategoriesModel? ticketCategoriesModel;
  TicketListModel? ticketListModel;
  UserMetaDataModel? userMetaDataModel;
  CreateTicketModel? createTicketModel;
  TicketDetailsModel? ticketDetailsModel;
  TicketMessageListModel? ticketMessageListModel;
  TicketMessageSendModel? ticketMessageSendModel;

  SupportTicketState({
    this.isLoading,
    this.statusModel,
    this.supportTicketListModel,
    this.supportTicketChatModel,
    this.userGetTicketTokenModel,
    this.ticketCategoriesModel,
    this.ticketListModel,
    this.userMetaDataModel,
    this.createTicketModel,
    this.ticketDetailsModel,
    this.ticketMessageListModel,
    this.ticketMessageSendModel,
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
          )),
      userGetTicketTokenModel: UserGetTicketTokenModel(
          status: 222, message: "", accessToken: "", tenant: ""),
      ticketCategoriesModel:
          TicketCategoriesModel(status: true, message: "", data: []),
      ticketListModel:
          TicketListModel(status: true, message: "", ticketListDetails: []),
      userMetaDataModel:
          UserMetaDataModel(status: 222, message: "", metdata: Metdata()),
      createTicketModel: CreateTicketModel(
          status: false,
          message: "",
          createTicketDetails: CreateTicketDetails()),
      ticketDetailsModel: TicketDetailsModel(
          status: false, message: "", indTicketDetails: IndTicketDetails()),
      ticketMessageListModel: TicketMessageListModel(
          status: false, message: "", ticketMessageList: []),
      ticketMessageSendModel:
          TicketMessageSendModel(status: false, message: "", data: null),
    );
  }

  SupportTicketState update({
    bool? isloading,
    StatusModel? statusModel,
    SupportTicketListModel? supportTicketListModel,
    SupportTicketChatModel? supportTicketChatModel,
    UserGetTicketTokenModel? userGetTicketTokenModel,
    TicketCategoriesModel? ticketCategoriesModel,
    TicketListModel? ticketListModel,
    UserMetaDataModel? userMetaDataModel,
    CreateTicketModel? createTicketModel,
    TicketDetailsModel? ticketDetailsModel,
    TicketMessageListModel? ticketMessageListModel,
    TicketMessageSendModel? ticketMessageSendModel,
  }) {
    return SupportTicketState(
      isLoading: isloading,
      statusModel: statusModel ?? this.statusModel,
      supportTicketListModel:
          supportTicketListModel ?? this.supportTicketListModel,
      supportTicketChatModel:
          supportTicketChatModel ?? this.supportTicketChatModel,
      userGetTicketTokenModel:
          userGetTicketTokenModel ?? this.userGetTicketTokenModel,
      ticketCategoriesModel:
          ticketCategoriesModel ?? this.ticketCategoriesModel,
      ticketListModel: ticketListModel ?? this.ticketListModel,
      userMetaDataModel: userMetaDataModel ?? this.userMetaDataModel,
      createTicketModel: createTicketModel ?? this.createTicketModel,
      ticketDetailsModel: ticketDetailsModel ?? this.ticketDetailsModel,
      ticketMessageListModel:
          ticketMessageListModel ?? this.ticketMessageListModel,
      ticketMessageSendModel:
          ticketMessageSendModel ?? this.ticketMessageSendModel,
    );
  }
}
