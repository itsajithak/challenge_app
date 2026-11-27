import 'package:equatable/equatable.dart';

import '../../domain/entities/dashboard_data.dart';

abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

class DashboardLoaded extends DashboardState {
  const DashboardLoaded(this.data);

  final DashboardData data;

  @override
  List<Object?> get props => [data];
}

class DashboardError extends DashboardState {
  const DashboardError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Emitted once, right after [DashboardLoaded], the moment the day's
/// tasks first become fully complete — the UI uses this to fire the
/// confetti/celebration animation exactly once per completion.
class DashboardDayJustCompleted extends DashboardState {
  const DashboardDayJustCompleted(this.data);

  final DashboardData data;

  @override
  List<Object?> get props => [data];
}
