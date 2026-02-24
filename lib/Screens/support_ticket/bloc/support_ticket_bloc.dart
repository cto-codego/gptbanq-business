import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:gptbanqbusiness/Screens/support_ticket/bloc/support_ticket_repo.dart';
import 'package:gptbanqbusiness/Screens/support_ticket/model/create_ticket_model.dart';
import 'package:gptbanqbusiness/Screens/support_ticket/model/ticket_categories_model.dart';
import 'package:gptbanqbusiness/Screens/support_ticket/model/ticket_message_list_model.dart';
import 'package:gptbanqbusiness/Screens/support_ticket/model/ticket_message_send_model.dart';
import 'package:gptbanqbusiness/Screens/support_ticket/model/user_get_ticket_token_model.dart';
import 'package:gptbanqbusiness/Screens/support_ticket/model/user_metadata_model.dart';
import 'package:flutter/material.dart';
import 'package:meta/meta.dart';

import '../../../Models/status_model.dart';
import '../../../utils/api_exception.dart';
import '../../../utils/connectivity_manager.dart';
import '../model/support_ticket_chat_model.dart';
import '../model/support_ticket_list_model.dart' hide Ticket;
import '../model/ticket_details_model.dart';
import '../model/ticket_list_model.dart';

part 'support_ticket_event.dart';

part 'support_ticket_state.dart';

class SupportTicketBloc extends Bloc<SupportTicketEvent, SupportTicketState> {
  SupportTicketBloc() : super(SupportTicketState.init()) {
    on<SupportTicketEvent>(mapEventToState);
  }

  SupportTicketRepo supportTicketRepo = SupportTicketRepo();

  void mapEventToState(
      SupportTicketEvent event, Emitter<SupportTicketState> emit) async {
    if (event is SupportTicketListEvent) {
      emit(state.update(isloading: true));

      try {
        if (ConnectivityManager.isNetworkAvailable) {
          dynamic response = await supportTicketRepo.supportTicketListApi();

          emit(
              state.update(isloading: false, supportTicketListModel: response));
        } else {
          emit(state.update(isloading: false));
        }
      } on ApiException catch (e) {
        debugPrint(e.toString());
        emit(state.update(isloading: false));
        // ignore: use_rethrow_when_possible
        throw (e);
      } catch (e) {
        debugPrint(e.toString());
        emit(state.update(isloading: false));
      }
    } else if (event is SupportTicketChatDetailsEvent) {
      emit(state.update(isloading: true));

      try {
        if (ConnectivityManager.isNetworkAvailable) {
          dynamic response = await supportTicketRepo
              .supportTicketChatDetailsApi(tId: event.tId);

          emit(
              state.update(isloading: false, supportTicketChatModel: response));
        } else {
          emit(state.update(isloading: false));
        }
      } on ApiException catch (e) {
        debugPrint(e.toString());
        emit(state.update(isloading: false));
        // ignore: use_rethrow_when_possible
        throw (e);
      } catch (e) {
        debugPrint(e.toString());
        emit(state.update(isloading: false));
      }
    } else if (event is SupportTicketUserSendMessageEvent) {
      emit(state.update(isloading: false));

      try {
        if (ConnectivityManager.isNetworkAvailable) {
          dynamic response =
              await supportTicketRepo.supportTicketSendMessageApi(
                  tId: event.tId, message: event.message ?? " ");

          emit(state.update(isloading: false, statusModel: response));
        } else {
          emit(state.update(isloading: false));
        }
      } on ApiException catch (e) {
        debugPrint(e.toString());
        emit(state.update(isloading: false));
        // ignore: use_rethrow_when_possible
        throw (e);
      } catch (e) {
        debugPrint(e.toString());
        emit(state.update(isloading: false));
      }
    } else if (event is SupportTicketUserSendFileEvent) {
      emit(state.update(isloading: false));

      try {
        if (ConnectivityManager.isNetworkAvailable) {
          dynamic response = await supportTicketRepo.supportTicketSendFileApi(
              tId: event.tId, file: event.file);

          emit(state.update(isloading: false, statusModel: response));
        } else {
          emit(state.update(isloading: false));
        }
      } on ApiException catch (e) {
        debugPrint(e.toString());
        emit(state.update(isloading: false));
        // ignore: use_rethrow_when_possible
        throw (e);
      } catch (e) {
        debugPrint(e.toString());
        emit(state.update(isloading: false));
      }
    } else if (event is UserGetTicketTokenEvent) {
      emit(state.update(isloading: true));

      try {
        if (ConnectivityManager.isNetworkAvailable) {
          dynamic response = await supportTicketRepo.userTicketGetTokenApi();

          emit(state.update(
              isloading: false, userGetTicketTokenModel: response));
        } else {
          emit(state.update(isloading: false));
        }
      } on ApiException catch (e) {
        debugPrint(e.toString());
        emit(state.update(isloading: false));
        // ignore: use_rethrow_when_possible
        throw (e);
      } catch (e) {
        debugPrint(e.toString());
        emit(state.update(isloading: false));
      }
    } else if (event is UserMetaDataEvent) {
      emit(state.update(isloading: true));

      try {
        if (ConnectivityManager.isNetworkAvailable) {
          dynamic response = await supportTicketRepo.userMetaDataApi();

          emit(state.update(isloading: false, userMetaDataModel: response));
        } else {
          emit(state.update(isloading: false));
        }
      } on ApiException catch (e) {
        debugPrint(e.toString());
        emit(state.update(isloading: false));
        // ignore: use_rethrow_when_possible
        throw (e);
      } catch (e) {
        debugPrint(e.toString());
        emit(state.update(isloading: false));
      }
    } else if (event is UserTicketCategoriesEvent) {
      emit(state.update(isloading: true));

      try {
        if (ConnectivityManager.isNetworkAvailable) {
          dynamic response = await supportTicketRepo.getTicketCategoriesApi();

          emit(state.update(isloading: false, ticketCategoriesModel: response));
        } else {
          emit(state.update(isloading: false));
        }
      } on ApiException catch (e) {
        debugPrint(e.toString());
        emit(state.update(isloading: false));
        // ignore: use_rethrow_when_possible
        throw (e);
      } catch (e) {
        debugPrint(e.toString());
        emit(state.update(isloading: false));
      }
    } else if (event is UserTicketListEvent) {
      emit(state.update(isloading: true));

      try {
        if (ConnectivityManager.isNetworkAvailable) {
          dynamic response = await supportTicketRepo.getTicketListApi();

          emit(state.update(isloading: false, ticketListModel: response));
        } else {
          emit(state.update(isloading: false));
        }
      } on ApiException catch (e) {
        debugPrint(e.toString());
        emit(state.update(isloading: false));
        // ignore: use_rethrow_when_possible
        throw (e);
      } catch (e) {
        debugPrint(e.toString());
        emit(state.update(isloading: false));
      }
    } else if (event is CreateTicketEvent) {
      emit(state.update(isloading: true));

      try {
        if (ConnectivityManager.isNetworkAvailable) {
          dynamic response = await supportTicketRepo.createTicketApi(
              subject: event.subject,
              categoryId: event.category,
              priority: event.priority,
              message: event.message,
              files: event.files ?? []);

          emit(state.update(isloading: false, createTicketModel: response));
        } else {
          emit(state.update(isloading: false));
        }
      } on ApiException catch (e) {
        debugPrint(e.toString());
        emit(state.update(isloading: false));
        // ignore: use_rethrow_when_possible
        throw (e);
      } catch (e) {
        debugPrint(e.toString());
        emit(state.update(isloading: false));
      }
    } else if (event is TicketDetailsEvent) {
      emit(state.update(isloading: true));

      try {
        if (ConnectivityManager.isNetworkAvailable) {
          dynamic response = await supportTicketRepo.ticketDetailsApi(
            ticketId: event.ticketId,
          );

          emit(state.update(isloading: false, ticketDetailsModel: response));
        } else {
          emit(state.update(isloading: false));
        }
      } on ApiException catch (e) {
        debugPrint(e.toString());
        emit(state.update(isloading: false));
        // ignore: use_rethrow_when_possible
        throw (e);
      } catch (e) {
        debugPrint(e.toString());
        emit(state.update(isloading: false));
      }
    } else if (event is TicketMessageListEvent) {
      emit(state.update(isloading: true));

      try {
        if (ConnectivityManager.isNetworkAvailable) {
          dynamic response = await supportTicketRepo.ticketMessageApi(
            ticketId: event.ticketId,
          );

          emit(
              state.update(isloading: false, ticketMessageListModel: response));
        } else {
          emit(state.update(isloading: false));
        }
      } on ApiException catch (e) {
        debugPrint(e.toString());
        emit(state.update(isloading: false));
        // ignore: use_rethrow_when_possible
        throw (e);
      } catch (e) {
        debugPrint(e.toString());
        emit(state.update(isloading: false));
      }
    } else if (event is UserTicketMessageSendEvent) {
      emit(state.update(isloading: false));

      try {
        if (ConnectivityManager.isNetworkAvailable) {
          final response = await supportTicketRepo.userTicketSendMessageApi(
            ticketId: event.ticketId,
            message: event.message,
            files: event.files ?? [],
          );

          // statusModel এ রাখো
          emit(
              state.update(isloading: false, ticketMessageSendModel: response));

          // ✅ (Optional) auto reload message list after success
          // final msgList = await supportTicketRepo.ticketMessageApi(ticketId: event.ticketId);
          // emit(state.update(isloading: false, statusModel: response, ticketMessageListModel: msgList));
        } else {
          emit(state.update(isloading: false));
        }
      } on ApiException catch (e) {
        debugPrint(e.toString());
        emit(state.update(isloading: false));
        throw (e);
      } catch (e) {
        debugPrint(e.toString());
        emit(state.update(isloading: false));
      }
    }
  }
}
