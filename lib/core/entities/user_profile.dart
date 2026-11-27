import 'package:equatable/equatable.dart';

/// The single app user's profile — created during onboarding, editable
/// later from Settings.
class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    required this.name,
    this.gender,
    this.age,
    this.heightCm,
    required this.startingWeight,
    this.targetWeight,
    required this.dailyCalorieTarget,
    required this.waterTargetMl,
    required this.workoutIntensity,
    required this.skippingIntensity,
    required this.startDate,
    required this.createdAt,
  });

  final int id;
  final String name;
  final String? gender;
  final int? age;
  final double? heightCm;
  final double startingWeight;
  final double? targetWeight;
  final int dailyCalorieTarget;
  final int waterTargetMl;
  final String workoutIntensity;
  final String skippingIntensity;

  /// `yyyy-MM-dd`
  final String startDate;
  final String createdAt;

  UserProfile copyWith({
    String? name,
    String? gender,
    int? age,
    double? heightCm,
    double? startingWeight,
    double? targetWeight,
    bool clearTargetWeight = false,
    int? dailyCalorieTarget,
    int? waterTargetMl,
    String? workoutIntensity,
    String? skippingIntensity,
    String? startDate,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      heightCm: heightCm ?? this.heightCm,
      startingWeight: startingWeight ?? this.startingWeight,
      targetWeight: clearTargetWeight ? null : (targetWeight ?? this.targetWeight),
      dailyCalorieTarget: dailyCalorieTarget ?? this.dailyCalorieTarget,
      waterTargetMl: waterTargetMl ?? this.waterTargetMl,
      workoutIntensity: workoutIntensity ?? this.workoutIntensity,
      skippingIntensity: skippingIntensity ?? this.skippingIntensity,
      startDate: startDate ?? this.startDate,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    gender,
    age,
    heightCm,
    startingWeight,
    targetWeight,
    dailyCalorieTarget,
    waterTargetMl,
    workoutIntensity,
    skippingIntensity,
    startDate,
    createdAt,
  ];
}
