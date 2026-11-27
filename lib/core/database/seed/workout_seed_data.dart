import '../../../features/workouts/data/datasources/workout_local_data_source.dart';
import '../tables/workouts_table.dart';

class WorkoutSeedTemplate {
  const WorkoutSeedTemplate({
    required this.name,
    this.description,
    required this.durationMinutes,
    required this.caloriesEstimate,
    required this.intensity,
    required this.workoutType,
    required this.exercises,
  });

  final String name;
  final String? description;
  final int durationMinutes;
  final int caloriesEstimate;
  final String intensity;
  final String workoutType;
  final List<NewExercise> exercises;
}

/// Builds the 7-day rotating workout week for a given [IntensityLevel].
/// Skipping is never the only exercise, and its volume ramps up gently
/// with intensity rather than jumping straight to high-impact work.
class WorkoutSeedData {
  WorkoutSeedData._();

  static double _factor(String intensity) {
    switch (intensity) {
      case IntensityLevel.intermediate:
        return 1.3;
      case IntensityLevel.advanced:
        return 1.6;
      case IntensityLevel.beginner:
      default:
        return 1.0;
    }
  }

  static int _sets(String intensity) =>
      intensity == IntensityLevel.advanced ? 4 : 3;

  static int _reps(String intensity, int base) =>
      (base * _factor(intensity)).round();

  static int _skipSeconds(String intensity) {
    switch (intensity) {
      case IntensityLevel.intermediate:
        return 8 * 60;
      case IntensityLevel.advanced:
        return 12 * 60;
      case IntensityLevel.beginner:
      default:
        return 5 * 60;
    }
  }

  static int _walkMinutes(String intensity) {
    switch (intensity) {
      case IntensityLevel.intermediate:
        return 28;
      case IntensityLevel.advanced:
        return 35;
      case IntensityLevel.beginner:
      default:
        return 20;
    }
  }

  static String _pushUpName(String intensity) =>
      intensity == IntensityLevel.beginner ? 'Incline Push-ups' : 'Push-ups';

  /// Returns exactly 7 templates, one per weekday of the rotation.
  static List<WorkoutSeedTemplate> weeklyPlan(String intensity) => [
    _fullBodyStrengthSkipping(intensity),
    _strengthCore(intensity, variant: 1),
    _walkingSkipping(intensity),
    _strengthCore(intensity, variant: 2),
    _strengthSkipping(intensity),
    _fullBodyLightCardio(intensity),
    _recovery(intensity),
  ];

  static WorkoutSeedTemplate _fullBodyStrengthSkipping(String intensity) {
    final sets = _sets(intensity);
    return WorkoutSeedTemplate(
      name: 'Full Body Strength + Skipping',
      description: 'Full body strength circuit finished with skipping.',
      durationMinutes: 35,
      caloriesEstimate: 260,
      intensity: intensity,
      workoutType: WorkoutTypeValue.fullBody,
      exercises: [
        NewExercise(
          name: 'Warm-up',
          durationSeconds: 600,
          orderIndex: 0,
        ),
        NewExercise(
          name: 'Squats',
          sets: sets,
          reps: _reps(intensity, 12),
          restSeconds: 45,
          orderIndex: 1,
        ),
        NewExercise(
          name: _pushUpName(intensity),
          sets: sets,
          reps: _reps(intensity, 10),
          restSeconds: 45,
          orderIndex: 2,
        ),
        NewExercise(
          name: 'Bottle Rows',
          sets: sets,
          reps: _reps(intensity, 12),
          restSeconds: 45,
          orderIndex: 3,
        ),
        NewExercise(
          name: 'Glute Bridge',
          sets: sets,
          reps: _reps(intensity, 15),
          restSeconds: 30,
          orderIndex: 4,
        ),
        NewExercise(
          name: 'Plank',
          sets: sets,
          durationSeconds: 30,
          restSeconds: 30,
          orderIndex: 5,
        ),
        NewExercise(
          name: 'Skipping',
          durationSeconds: _skipSeconds(intensity),
          restSeconds: 30,
          orderIndex: 6,
        ),
        NewExercise(name: 'Cooldown', durationSeconds: 300, orderIndex: 7),
      ],
    );
  }

  static WorkoutSeedTemplate _strengthCore(
    String intensity, {
    required int variant,
  }) {
    final sets = _sets(intensity);
    final exercises = variant == 1
        ? [
            NewExercise(
              name: 'Squats',
              sets: sets,
              reps: _reps(intensity, 12),
              restSeconds: 45,
              orderIndex: 1,
            ),
            NewExercise(
              name: 'Lunges',
              sets: sets,
              reps: _reps(intensity, 10),
              restSeconds: 45,
              orderIndex: 2,
            ),
            NewExercise(
              name: 'Plank',
              sets: sets,
              durationSeconds: 30,
              restSeconds: 30,
              orderIndex: 3,
            ),
            NewExercise(
              name: 'Bird Dog',
              sets: sets,
              reps: _reps(intensity, 10),
              restSeconds: 30,
              orderIndex: 4,
            ),
            NewExercise(
              name: 'Dead Bug',
              sets: sets,
              reps: _reps(intensity, 10),
              restSeconds: 30,
              orderIndex: 5,
            ),
          ]
        : [
            NewExercise(
              name: 'Glute Bridge',
              sets: sets,
              reps: _reps(intensity, 15),
              restSeconds: 30,
              orderIndex: 1,
            ),
            NewExercise(
              name: 'Bottle Rows',
              sets: sets,
              reps: _reps(intensity, 12),
              restSeconds: 45,
              orderIndex: 2,
            ),
            NewExercise(
              name: _pushUpName(intensity),
              sets: sets,
              reps: _reps(intensity, 10),
              restSeconds: 45,
              orderIndex: 3,
            ),
            NewExercise(
              name: 'Plank',
              sets: sets,
              durationSeconds: 35,
              restSeconds: 30,
              orderIndex: 4,
            ),
            NewExercise(
              name: 'Dead Bug',
              sets: sets,
              reps: _reps(intensity, 12),
              restSeconds: 30,
              orderIndex: 5,
            ),
          ];
    return WorkoutSeedTemplate(
      name: 'Strength + Core',
      description: 'Lower body strength with a core-focused finisher.',
      durationMinutes: 30,
      caloriesEstimate: 220,
      intensity: intensity,
      workoutType: WorkoutTypeValue.core,
      exercises: [
        NewExercise(name: 'Warm-up', durationSeconds: 300, orderIndex: 0),
        ...exercises,
      ],
    );
  }

  static WorkoutSeedTemplate _walkingSkipping(String intensity) {
    return WorkoutSeedTemplate(
      name: 'Walking + Skipping',
      description: 'Brisk walk followed by a short skipping block.',
      durationMinutes: _walkMinutes(intensity) + (_skipSeconds(intensity) ~/ 60),
      caloriesEstimate: 200,
      intensity: intensity,
      workoutType: WorkoutTypeValue.walking,
      exercises: [
        NewExercise(
          name: 'Brisk Walking',
          durationSeconds: _walkMinutes(intensity) * 60,
          orderIndex: 0,
        ),
        NewExercise(
          name: 'Skipping',
          durationSeconds: _skipSeconds(intensity),
          restSeconds: 30,
          orderIndex: 1,
        ),
      ],
    );
  }

  static WorkoutSeedTemplate _strengthSkipping(String intensity) {
    final sets = _sets(intensity);
    return WorkoutSeedTemplate(
      name: 'Strength + Skipping',
      description: 'Upper/lower strength superset with skipping finisher.',
      durationMinutes: 30,
      caloriesEstimate: 240,
      intensity: intensity,
      workoutType: WorkoutTypeValue.strength,
      exercises: [
        NewExercise(name: 'Warm-up', durationSeconds: 300, orderIndex: 0),
        NewExercise(
          name: 'Squats',
          sets: sets,
          reps: _reps(intensity, 12),
          restSeconds: 45,
          orderIndex: 1,
        ),
        NewExercise(
          name: _pushUpName(intensity),
          sets: sets,
          reps: _reps(intensity, 10),
          restSeconds: 45,
          orderIndex: 2,
        ),
        NewExercise(
          name: 'Shoulder Press (bottles)',
          sets: sets,
          reps: _reps(intensity, 12),
          restSeconds: 45,
          orderIndex: 3,
        ),
        NewExercise(
          name: 'Calf Raises',
          sets: sets,
          reps: _reps(intensity, 15),
          restSeconds: 30,
          orderIndex: 4,
        ),
        NewExercise(
          name: 'Skipping',
          durationSeconds: _skipSeconds(intensity),
          restSeconds: 30,
          orderIndex: 5,
        ),
      ],
    );
  }

  static WorkoutSeedTemplate _fullBodyLightCardio(String intensity) {
    final sets = _sets(intensity);
    return WorkoutSeedTemplate(
      name: 'Full Body + Light Cardio',
      description: 'Full body strength with an easy cardio finisher.',
      durationMinutes: 30,
      caloriesEstimate: 230,
      intensity: intensity,
      workoutType: WorkoutTypeValue.mixed,
      exercises: [
        NewExercise(name: 'Warm-up', durationSeconds: 300, orderIndex: 0),
        NewExercise(
          name: 'Squats',
          sets: sets,
          reps: _reps(intensity, 12),
          restSeconds: 45,
          orderIndex: 1,
        ),
        NewExercise(
          name: _pushUpName(intensity),
          sets: sets,
          reps: _reps(intensity, 10),
          restSeconds: 45,
          orderIndex: 2,
        ),
        NewExercise(
          name: 'Lunges',
          sets: sets,
          reps: _reps(intensity, 10),
          restSeconds: 45,
          orderIndex: 3,
        ),
        NewExercise(
          name: 'Plank',
          sets: sets,
          durationSeconds: 30,
          restSeconds: 30,
          orderIndex: 4,
        ),
        NewExercise(
          name: 'Brisk Walking',
          durationSeconds: _walkMinutes(intensity) * 30,
          orderIndex: 5,
        ),
      ],
    );
  }

  static WorkoutSeedTemplate _recovery(String intensity) {
    return WorkoutSeedTemplate(
      name: 'Recovery',
      description: 'Light mobility work and an easy walk. Let the body recover.',
      durationMinutes: 25,
      caloriesEstimate: 90,
      intensity: intensity,
      workoutType: WorkoutTypeValue.recovery,
      exercises: const [
        NewExercise(name: 'Neck & Shoulder Mobility', durationSeconds: 180, orderIndex: 0),
        NewExercise(name: 'Hip & Ankle Mobility', durationSeconds: 180, orderIndex: 1),
        NewExercise(name: 'Easy Walk', durationSeconds: 600, orderIndex: 2),
        NewExercise(name: 'Full Body Stretch', durationSeconds: 300, orderIndex: 3),
      ],
    );
  }
}
