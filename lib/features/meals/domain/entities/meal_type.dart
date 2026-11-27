import '../../../../core/database/tables/meals_table.dart';

enum MealType { breakfast, lunch, snack, dinner }

extension MealTypeX on MealType {
  String get value {
    switch (this) {
      case MealType.breakfast:
        return MealTypeValue.breakfast;
      case MealType.lunch:
        return MealTypeValue.lunch;
      case MealType.snack:
        return MealTypeValue.snack;
      case MealType.dinner:
        return MealTypeValue.dinner;
    }
  }

  String get label {
    switch (this) {
      case MealType.breakfast:
        return 'Breakfast';
      case MealType.lunch:
        return 'Lunch';
      case MealType.snack:
        return 'Evening Snack';
      case MealType.dinner:
        return 'Dinner';
    }
  }

  static MealType fromValue(String value) {
    switch (value) {
      case MealTypeValue.breakfast:
        return MealType.breakfast;
      case MealTypeValue.lunch:
        return MealType.lunch;
      case MealTypeValue.snack:
        return MealType.snack;
      case MealTypeValue.dinner:
        return MealType.dinner;
      default:
        return MealType.breakfast;
    }
  }
}
