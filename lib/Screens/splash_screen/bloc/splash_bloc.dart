import 'package:bloc/bloc.dart';
import 'package:flutter/cupertino.dart';

import '../../../Models/status_model.dart';
import '../../../utils/api_exception.dart';
import '../../../utils/connectivity_manager.dart';
import 'splash_respotary.dart';

part 'splash_event.dart';

part 'splash_state.dart';

class SplashBloc extends Bloc<SplashEvent, SplashState> {
  SplashBloc() : super(SplashState.init()) {
    on<SplashEvent>(mapEventToState);
  }

  final SplashRepo _splashRepo = SplashRepo();

  void mapEventToState(SplashEvent event, Emitter<SplashState> emit) async {
    if (event is LanguageSelectEvent) {
      emit(state.update(isLoading: true));

      try {
        if (ConnectivityManager.isNetworkAvailable) {
          dynamic data = await _splashRepo.getLanguage();

          emit(state.update(
            isLoading: false,
            statusModel: data,
          ));
        } else {
          emit(state.update(isLoading: false));
        }
      } on ApiException catch (e) {
        debugPrint(e.toString());
        emit(state.update(isLoading: false));
        // ignore: use_rethrow_when_possible
        throw (e);
      } catch (e) {
        debugPrint(e.toString());
        emit(state.update(isLoading: false));
      }
    }
  }
}
