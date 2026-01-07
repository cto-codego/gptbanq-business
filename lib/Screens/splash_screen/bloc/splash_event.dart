part of 'splash_bloc.dart';

@immutable
class SplashEvent {}

class LanguageSelectEvent extends SplashEvent {
  final String lang;

  LanguageSelectEvent({required this.lang});
}
