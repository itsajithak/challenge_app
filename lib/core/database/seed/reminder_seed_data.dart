import '../tables/reminders_table.dart';

class ReminderSeedDefault {
  const ReminderSeedDefault({
    required this.type,
    required this.title,
    required this.body,
    required this.hour,
    required this.minute,
  });

  final String type;
  final String title;
  final String body;
  final int hour;
  final int minute;
}

/// Default reminder schedule, editable later from Settings > Reminders.
class ReminderSeedData {
  ReminderSeedData._();

  static const List<ReminderSeedDefault> defaults = [
    ReminderSeedDefault(
      type: ReminderTypeValue.morningWater,
      title: '💧 Good Morning',
      body: 'Start your day with a glass of water.',
      hour: 5,
      minute: 30,
    ),
    ReminderSeedDefault(
      type: ReminderTypeValue.breakfast,
      title: '🍳 Breakfast Time',
      body: "Your breakfast is ready. Let's fuel up.",
      hour: 7,
      minute: 30,
    ),
    ReminderSeedDefault(
      type: ReminderTypeValue.midMorningWater,
      title: '💧 Hydration Check',
      body: 'Drink 250–500 ml of water.',
      hour: 10,
      minute: 30,
    ),
    ReminderSeedDefault(
      type: ReminderTypeValue.lunch,
      title: '🍱 Lunch Time',
      body: "Don't forget your planned meal.",
      hour: 13,
      minute: 0,
    ),
    ReminderSeedDefault(
      type: ReminderTypeValue.eveningSnack,
      title: '🥗 Evening Snack',
      body: 'Time for a light, healthy snack.',
      hour: 16,
      minute: 30,
    ),
    ReminderSeedDefault(
      type: ReminderTypeValue.workout,
      title: '🏋 Workout Time',
      body: "Let's complete today's workout.",
      hour: 18,
      minute: 0,
    ),
    ReminderSeedDefault(
      type: ReminderTypeValue.dinner,
      title: '🥗 Dinner Time',
      body: 'Stay within today\'s calorie target.',
      hour: 20,
      minute: 0,
    ),
    ReminderSeedDefault(
      type: ReminderTypeValue.finalWater,
      title: '🎉 Daily Review',
      body: 'Final water check-in. Review today and keep your streak alive.',
      hour: 21,
      minute: 30,
    ),
  ];
}
