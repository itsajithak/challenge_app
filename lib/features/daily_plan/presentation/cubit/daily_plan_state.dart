import 'package:equatable/equatable.dart';

import '../../../../core/entities/day.dart';
import '../../domain/entities/plan_item.dart';

abstract class DailyPlanState extends Equatable {
  const DailyPlanState();

  @override
  List<Object?> get props => [];
}

class DailyPlanLoading extends DailyPlanState {
  const DailyPlanLoading();
}

class DailyPlanLoaded extends DailyPlanState {
  const DailyPlanLoaded({
    required this.day,
    required this.items,
    required this.waterMl,
    required this.waterTargetMl,
    required this.overallPercentage,
  });

  final Day day;
  final List<PlanItem> items;
  final int waterMl;
  final int waterTargetMl;
  final double overallPercentage;

  @override
  List<Object?> get props => [day, items, waterMl, waterTargetMl, overallPercentage];
}

class DailyPlanError extends DailyPlanState {
  const DailyPlanError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
