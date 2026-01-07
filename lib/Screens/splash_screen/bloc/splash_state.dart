part of 'splash_bloc.dart';

@immutable
class SplashState {
  final bool? isLoading;
  final StatusModel? statusModel;

  const SplashState({
    this.isLoading,
    this.statusModel,
  });

  factory SplashState.init() {
    return SplashState(
      isLoading: false,
      statusModel: StatusModel(status: 222, message: ""),
    );
  }

  SplashState update({
    bool? isLoading,
    StatusModel? statusModel,
  }) {
    return SplashState(
      isLoading: isLoading,
      statusModel: statusModel ?? this.statusModel,
    );
  }
}
