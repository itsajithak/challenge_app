import 'package:equatable/equatable.dart';

import '../../../../core/entities/user_profile.dart';
import '../../../../core/services/completion_calculator.dart';

abstract class SettingsState extends Equatable {
  const SettingsState();

  @override
  List<Object?> get props => [];
}

class SettingsLoading extends SettingsState {
  const SettingsLoading();
}

class SettingsLoaded extends SettingsState {
  const SettingsLoaded({required this.user, required this.weights, this.info});

  final UserProfile user;
  final CompletionWeights weights;
  final String? info;

  @override
  List<Object?> get props => [user, weights, info];
}

class SettingsError extends SettingsState {
  const SettingsError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
