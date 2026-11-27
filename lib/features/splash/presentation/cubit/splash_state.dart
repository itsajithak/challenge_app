import 'package:equatable/equatable.dart';

abstract class SplashState extends Equatable {
  const SplashState();

  @override
  List<Object?> get props => [];
}

class SplashLoading extends SplashState {
  const SplashLoading();
}

/// Bootstrap finished — [onboardingComplete] says which screen to send
/// the user to next.
class SplashReady extends SplashState {
  const SplashReady({required this.onboardingComplete});

  final bool onboardingComplete;

  @override
  List<Object?> get props => [onboardingComplete];
}
