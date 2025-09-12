import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:gptbanqbusiness/Screens/support_ticket/bloc/support_ticket_repo.dart';
import 'package:flutter/material.dart';
import 'package:meta/meta.dart';

import '../../../Models/status_model.dart';
import '../../../utils/api_exception.dart';
import '../../../utils/connectivity_manager.dart';
import '../model/support_ticket_chat_model.dart';
import '../model/support_ticket_list_model.dart' hide Ticket;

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
    }
  }
}
