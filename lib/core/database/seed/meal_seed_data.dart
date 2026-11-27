import '../../../features/meals/data/datasources/meal_local_data_source.dart';
import '../../../features/meals/domain/entities/meal_type.dart';

/// One rotating meal template plus the ingredients it needs. Calories are
/// estimates for the base serving (multiplier 1.0) — the app never claims
/// medical precision.
class MealSeedTemplate {
  const MealSeedTemplate({
    required this.name,
    required this.mealType,
    required this.description,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.ingredients,
  });

  final String name;
  final MealType mealType;
  final String description;
  final int calories;
  final double protein;
  final double carbs;
  final double fat;
  final List<NewIngredient> ingredients;
}

const _breakfasts = <MealSeedTemplate>[
  MealSeedTemplate(
    name: '2 Idli + Sambar + Egg',
    mealType: MealType.breakfast,
    description: '2 Idli, sambar, 2 boiled eggs',
    calories: 420,
    protein: 22,
    carbs: 55,
    fat: 10,
    ingredients: [
      NewIngredient(name: 'Idli rice', quantity: 100, unit: 'g'),
      NewIngredient(name: 'Urad dal', quantity: 30, unit: 'g'),
      NewIngredient(name: 'Toor dal', quantity: 40, unit: 'g'),
      NewIngredient(name: 'Mixed vegetables (sambar)', quantity: 80, unit: 'g'),
      NewIngredient(name: 'Sambar powder', quantity: 10, unit: 'g'),
      NewIngredient(name: 'Egg', quantity: 2, unit: 'pcs'),
      NewIngredient(name: 'Salt', quantity: 3, unit: 'g'),
    ],
  ),
  MealSeedTemplate(
    name: '2 Dosa + Sambar + Chutney',
    mealType: MealType.breakfast,
    description: '2 plain dosa, sambar, coconut chutney',
    calories: 400,
    protein: 12,
    carbs: 62,
    fat: 11,
    ingredients: [
      NewIngredient(name: 'Dosa batter (rice + urad dal)', quantity: 150, unit: 'g'),
      NewIngredient(name: 'Toor dal', quantity: 40, unit: 'g'),
      NewIngredient(name: 'Mixed vegetables (sambar)', quantity: 80, unit: 'g'),
      NewIngredient(name: 'Grated coconut', quantity: 30, unit: 'g'),
      NewIngredient(name: 'Oil', quantity: 5, unit: 'ml'),
    ],
  ),
  MealSeedTemplate(
    name: 'Ragi Dosa + Coconut Chutney',
    mealType: MealType.breakfast,
    description: '2 ragi dosa with coconut chutney',
    calories: 360,
    protein: 10,
    carbs: 54,
    fat: 9,
    ingredients: [
      NewIngredient(name: 'Ragi flour', quantity: 100, unit: 'g'),
      NewIngredient(name: 'Rice flour', quantity: 30, unit: 'g'),
      NewIngredient(name: 'Grated coconut', quantity: 30, unit: 'g'),
      NewIngredient(name: 'Oil', quantity: 5, unit: 'ml'),
    ],
  ),
  MealSeedTemplate(
    name: 'Ragi Kanji + Banana',
    mealType: MealType.breakfast,
    description: 'Ragi porridge with buttermilk and a banana',
    calories: 300,
    protein: 8,
    carbs: 52,
    fat: 5,
    ingredients: [
      NewIngredient(name: 'Ragi flour', quantity: 60, unit: 'g'),
      NewIngredient(name: 'Buttermilk', quantity: 200, unit: 'ml'),
      NewIngredient(name: 'Banana', quantity: 1, unit: 'pcs'),
    ],
  ),
  MealSeedTemplate(
    name: 'Masala Oats + Boiled Egg',
    mealType: MealType.breakfast,
    description: 'Vegetable masala oats with 2 boiled eggs',
    calories: 380,
    protein: 20,
    carbs: 45,
    fat: 12,
    ingredients: [
      NewIngredient(name: 'Rolled oats', quantity: 60, unit: 'g'),
      NewIngredient(name: 'Mixed vegetables', quantity: 80, unit: 'g'),
      NewIngredient(name: 'Egg', quantity: 2, unit: 'pcs'),
      NewIngredient(name: 'Onion', quantity: 40, unit: 'g'),
    ],
  ),
  MealSeedTemplate(
    name: 'Pongal + Coconut Chutney',
    mealType: MealType.breakfast,
    description: 'Ven pongal with coconut chutney',
    calories: 430,
    protein: 12,
    carbs: 68,
    fat: 12,
    ingredients: [
      NewIngredient(name: 'Rice', quantity: 80, unit: 'g'),
      NewIngredient(name: 'Moong dal', quantity: 30, unit: 'g'),
      NewIngredient(name: 'Grated coconut', quantity: 25, unit: 'g'),
      NewIngredient(name: 'Ghee', quantity: 8, unit: 'g'),
      NewIngredient(name: 'Cashew nuts', quantity: 10, unit: 'g'),
    ],
  ),
  MealSeedTemplate(
    name: 'Vegetable Upma + Boiled Egg',
    mealType: MealType.breakfast,
    description: 'Rava upma with mixed vegetables and 1 boiled egg',
    calories: 370,
    protein: 14,
    carbs: 50,
    fat: 11,
    ingredients: [
      NewIngredient(name: 'Semolina (rava)', quantity: 70, unit: 'g'),
      NewIngredient(name: 'Mixed vegetables', quantity: 70, unit: 'g'),
      NewIngredient(name: 'Egg', quantity: 1, unit: 'pcs'),
      NewIngredient(name: 'Oil', quantity: 8, unit: 'ml'),
    ],
  ),
  MealSeedTemplate(
    name: 'Vegetable Uthappam + Sambar',
    mealType: MealType.breakfast,
    description: '2 vegetable uthappam with sambar',
    calories: 410,
    protein: 13,
    carbs: 60,
    fat: 11,
    ingredients: [
      NewIngredient(name: 'Dosa batter', quantity: 150, unit: 'g'),
      NewIngredient(name: 'Onion', quantity: 30, unit: 'g'),
      NewIngredient(name: 'Tomato', quantity: 30, unit: 'g'),
      NewIngredient(name: 'Toor dal', quantity: 40, unit: 'g'),
      NewIngredient(name: 'Mixed vegetables (sambar)', quantity: 60, unit: 'g'),
    ],
  ),
  MealSeedTemplate(
    name: 'Adai + Avial',
    mealType: MealType.breakfast,
    description: '2 adai (mixed lentil crepe) with avial',
    calories: 440,
    protein: 18,
    carbs: 58,
    fat: 13,
    ingredients: [
      NewIngredient(name: 'Mixed lentils', quantity: 100, unit: 'g'),
      NewIngredient(name: 'Rice', quantity: 40, unit: 'g'),
      NewIngredient(name: 'Mixed vegetables (avial)', quantity: 100, unit: 'g'),
      NewIngredient(name: 'Grated coconut', quantity: 20, unit: 'g'),
    ],
  ),
  MealSeedTemplate(
    name: 'Millet Dosa + Tomato Chutney',
    mealType: MealType.breakfast,
    description: '2 millet dosa with tomato chutney',
    calories: 370,
    protein: 11,
    carbs: 56,
    fat: 9,
    ingredients: [
      NewIngredient(name: 'Millet flour', quantity: 100, unit: 'g'),
      NewIngredient(name: 'Urad dal', quantity: 20, unit: 'g'),
      NewIngredient(name: 'Tomato', quantity: 80, unit: 'g'),
      NewIngredient(name: 'Oil', quantity: 5, unit: 'ml'),
    ],
  ),
];

const _lunches = <MealSeedTemplate>[
  MealSeedTemplate(
    name: 'Rice + Sambar + Poriyal + Curd + Chicken',
    mealType: MealType.lunch,
    description: '1.5 cups rice, sambar, beans poriyal, curd, chicken 120g',
    calories: 700,
    protein: 42,
    carbs: 80,
    fat: 18,
    ingredients: [
      NewIngredient(name: 'Rice', quantity: 150, unit: 'g'),
      NewIngredient(name: 'Toor dal', quantity: 50, unit: 'g'),
      NewIngredient(name: 'Tomato', quantity: 60, unit: 'g'),
      NewIngredient(name: 'Onion', quantity: 40, unit: 'g'),
      NewIngredient(name: 'Beans', quantity: 80, unit: 'g'),
      NewIngredient(name: 'Curd', quantity: 100, unit: 'g'),
      NewIngredient(name: 'Chicken', quantity: 120, unit: 'g'),
      NewIngredient(name: 'Sambar powder', quantity: 10, unit: 'g'),
    ],
  ),
  MealSeedTemplate(
    name: 'Brown Rice + Rasam + Beans Poriyal + Curd',
    mealType: MealType.lunch,
    description: 'Brown rice, rasam, beans poriyal, curd',
    calories: 560,
    protein: 18,
    carbs: 88,
    fat: 12,
    ingredients: [
      NewIngredient(name: 'Brown rice', quantity: 150, unit: 'g'),
      NewIngredient(name: 'Toor dal', quantity: 30, unit: 'g'),
      NewIngredient(name: 'Tomato', quantity: 60, unit: 'g'),
      NewIngredient(name: 'Beans', quantity: 80, unit: 'g'),
      NewIngredient(name: 'Curd', quantity: 100, unit: 'g'),
    ],
  ),
  MealSeedTemplate(
    name: 'Millet Rice + Kootu + Fish Fry',
    mealType: MealType.lunch,
    description: 'Millet rice, mixed vegetable kootu, fish fry',
    calories: 640,
    protein: 38,
    carbs: 70,
    fat: 18,
    ingredients: [
      NewIngredient(name: 'Millet rice', quantity: 150, unit: 'g'),
      NewIngredient(name: 'Chana dal', quantity: 40, unit: 'g'),
      NewIngredient(name: 'Mixed vegetables (kootu)', quantity: 100, unit: 'g'),
      NewIngredient(name: 'Fish', quantity: 120, unit: 'g'),
      NewIngredient(name: 'Oil', quantity: 8, unit: 'ml'),
    ],
  ),
  MealSeedTemplate(
    name: 'Rice + Dal + Vegetable Poriyal + Curd',
    mealType: MealType.lunch,
    description: 'Rice, dal, vegetable poriyal, curd',
    calories: 580,
    protein: 20,
    carbs: 92,
    fat: 10,
    ingredients: [
      NewIngredient(name: 'Rice', quantity: 150, unit: 'g'),
      NewIngredient(name: 'Toor dal', quantity: 50, unit: 'g'),
      NewIngredient(name: 'Carrot', quantity: 60, unit: 'g'),
      NewIngredient(name: 'Beans', quantity: 60, unit: 'g'),
      NewIngredient(name: 'Curd', quantity: 100, unit: 'g'),
    ],
  ),
  MealSeedTemplate(
    name: 'Rice + Chana Masala + Salad',
    mealType: MealType.lunch,
    description: 'Rice, chana masala, cucumber-tomato salad',
    calories: 610,
    protein: 24,
    carbs: 96,
    fat: 12,
    ingredients: [
      NewIngredient(name: 'Rice', quantity: 150, unit: 'g'),
      NewIngredient(name: 'Chana', quantity: 80, unit: 'g'),
      NewIngredient(name: 'Onion', quantity: 40, unit: 'g'),
      NewIngredient(name: 'Tomato', quantity: 60, unit: 'g'),
      NewIngredient(name: 'Cucumber', quantity: 60, unit: 'g'),
    ],
  ),
  MealSeedTemplate(
    name: 'Rice + Rajma + Curd',
    mealType: MealType.lunch,
    description: 'Rice, rajma curry, curd',
    calories: 630,
    protein: 26,
    carbs: 98,
    fat: 12,
    ingredients: [
      NewIngredient(name: 'Rice', quantity: 150, unit: 'g'),
      NewIngredient(name: 'Rajma', quantity: 80, unit: 'g'),
      NewIngredient(name: 'Onion', quantity: 40, unit: 'g'),
      NewIngredient(name: 'Tomato', quantity: 60, unit: 'g'),
      NewIngredient(name: 'Curd', quantity: 100, unit: 'g'),
    ],
  ),
  MealSeedTemplate(
    name: 'Rice + Sambar + Egg Curry',
    mealType: MealType.lunch,
    description: 'Rice, sambar, egg curry (2 eggs)',
    calories: 660,
    protein: 28,
    carbs: 90,
    fat: 18,
    ingredients: [
      NewIngredient(name: 'Rice', quantity: 150, unit: 'g'),
      NewIngredient(name: 'Toor dal', quantity: 50, unit: 'g'),
      NewIngredient(name: 'Egg', quantity: 2, unit: 'pcs'),
      NewIngredient(name: 'Onion', quantity: 40, unit: 'g'),
      NewIngredient(name: 'Tomato', quantity: 60, unit: 'g'),
    ],
  ),
  MealSeedTemplate(
    name: 'Curd Rice + Pickle + Papad',
    mealType: MealType.lunch,
    description: 'Curd rice with pickle and roasted papad',
    calories: 480,
    protein: 14,
    carbs: 78,
    fat: 10,
    ingredients: [
      NewIngredient(name: 'Rice', quantity: 130, unit: 'g'),
      NewIngredient(name: 'Curd', quantity: 150, unit: 'g'),
      NewIngredient(name: 'Pickle', quantity: 10, unit: 'g'),
      NewIngredient(name: 'Papad', quantity: 2, unit: 'pcs'),
    ],
  ),
  MealSeedTemplate(
    name: 'Rice + Fish Curry + Poriyal',
    mealType: MealType.lunch,
    description: 'Rice, fish curry, vegetable poriyal',
    calories: 650,
    protein: 36,
    carbs: 82,
    fat: 16,
    ingredients: [
      NewIngredient(name: 'Rice', quantity: 150, unit: 'g'),
      NewIngredient(name: 'Fish', quantity: 120, unit: 'g'),
      NewIngredient(name: 'Carrot', quantity: 60, unit: 'g'),
      NewIngredient(name: 'Onion', quantity: 40, unit: 'g'),
      NewIngredient(name: 'Tomato', quantity: 60, unit: 'g'),
    ],
  ),
  MealSeedTemplate(
    name: 'Rice + Chicken Curry + Kootu',
    mealType: MealType.lunch,
    description: 'Rice, chicken curry, vegetable kootu',
    calories: 690,
    protein: 40,
    carbs: 84,
    fat: 18,
    ingredients: [
      NewIngredient(name: 'Rice', quantity: 150, unit: 'g'),
      NewIngredient(name: 'Chicken', quantity: 130, unit: 'g'),
      NewIngredient(name: 'Chana dal', quantity: 30, unit: 'g'),
      NewIngredient(name: 'Mixed vegetables (kootu)', quantity: 80, unit: 'g'),
    ],
  ),
];

const _snacks = <MealSeedTemplate>[
  MealSeedTemplate(
    name: 'Guava + Buttermilk',
    mealType: MealType.snack,
    description: '1 guava and a glass of buttermilk',
    calories: 130,
    protein: 4,
    carbs: 22,
    fat: 2,
    ingredients: [
      NewIngredient(name: 'Guava', quantity: 1, unit: 'pcs'),
      NewIngredient(name: 'Buttermilk', quantity: 200, unit: 'ml'),
    ],
  ),
  MealSeedTemplate(
    name: 'Sundal + Green Tea',
    mealType: MealType.snack,
    description: 'Boiled chickpea sundal with green tea',
    calories: 180,
    protein: 9,
    carbs: 26,
    fat: 4,
    ingredients: [
      NewIngredient(name: 'Chickpea (sundal)', quantity: 60, unit: 'g'),
      NewIngredient(name: 'Grated coconut', quantity: 10, unit: 'g'),
      NewIngredient(name: 'Green tea', quantity: 1, unit: 'cup'),
    ],
  ),
  MealSeedTemplate(
    name: 'Roasted Chana + Buttermilk',
    mealType: MealType.snack,
    description: 'Roasted chana with buttermilk',
    calories: 200,
    protein: 10,
    carbs: 28,
    fat: 5,
    ingredients: [
      NewIngredient(name: 'Roasted chana', quantity: 50, unit: 'g'),
      NewIngredient(name: 'Buttermilk', quantity: 200, unit: 'ml'),
    ],
  ),
  MealSeedTemplate(
    name: 'Almonds + Walnuts + Green Tea',
    mealType: MealType.snack,
    description: 'A handful of almonds and walnuts with green tea',
    calories: 190,
    protein: 6,
    carbs: 8,
    fat: 16,
    ingredients: [
      NewIngredient(name: 'Almonds', quantity: 15, unit: 'g'),
      NewIngredient(name: 'Walnuts', quantity: 15, unit: 'g'),
      NewIngredient(name: 'Green tea', quantity: 1, unit: 'cup'),
    ],
  ),
  MealSeedTemplate(
    name: 'Fruit Bowl + Sundal',
    mealType: MealType.snack,
    description: 'Mixed seasonal fruit with sundal',
    calories: 210,
    protein: 7,
    carbs: 34,
    fat: 4,
    ingredients: [
      NewIngredient(name: 'Mixed fruit', quantity: 150, unit: 'g'),
      NewIngredient(name: 'Chickpea (sundal)', quantity: 40, unit: 'g'),
    ],
  ),
  MealSeedTemplate(
    name: 'Buttermilk + Roasted Chana',
    mealType: MealType.snack,
    description: 'Spiced buttermilk with roasted chana',
    calories: 170,
    protein: 8,
    carbs: 22,
    fat: 4,
    ingredients: [
      NewIngredient(name: 'Buttermilk', quantity: 200, unit: 'ml'),
      NewIngredient(name: 'Roasted chana', quantity: 40, unit: 'g'),
    ],
  ),
  MealSeedTemplate(
    name: 'Apple + Green Tea',
    mealType: MealType.snack,
    description: '1 apple with green tea',
    calories: 110,
    protein: 1,
    carbs: 25,
    fat: 0,
    ingredients: [
      NewIngredient(name: 'Apple', quantity: 1, unit: 'pcs'),
      NewIngredient(name: 'Green tea', quantity: 1, unit: 'cup'),
    ],
  ),
  MealSeedTemplate(
    name: 'Roasted Chana + Fruit',
    mealType: MealType.snack,
    description: 'Roasted chana with a banana',
    calories: 220,
    protein: 9,
    carbs: 36,
    fat: 4,
    ingredients: [
      NewIngredient(name: 'Roasted chana', quantity: 50, unit: 'g'),
      NewIngredient(name: 'Banana', quantity: 1, unit: 'pcs'),
    ],
  ),
];

const _dinners = <MealSeedTemplate>[
  MealSeedTemplate(
    name: '2 Chapati + Vegetable Kurma + Salad',
    mealType: MealType.dinner,
    description: '2 chapati, vegetable kurma, salad',
    calories: 550,
    protein: 16,
    carbs: 76,
    fat: 16,
    ingredients: [
      NewIngredient(name: 'Wheat flour (chapati)', quantity: 80, unit: 'g'),
      NewIngredient(name: 'Mixed vegetables (kurma)', quantity: 120, unit: 'g'),
      NewIngredient(name: 'Grated coconut', quantity: 20, unit: 'g'),
      NewIngredient(name: 'Cucumber', quantity: 50, unit: 'g'),
    ],
  ),
  MealSeedTemplate(
    name: '2 Chapati + Dal + Salad',
    mealType: MealType.dinner,
    description: '2 chapati, dal tadka, salad',
    calories: 500,
    protein: 20,
    carbs: 70,
    fat: 12,
    ingredients: [
      NewIngredient(name: 'Wheat flour (chapati)', quantity: 80, unit: 'g'),
      NewIngredient(name: 'Toor dal', quantity: 50, unit: 'g'),
      NewIngredient(name: 'Tomato', quantity: 40, unit: 'g'),
      NewIngredient(name: 'Cucumber', quantity: 50, unit: 'g'),
    ],
  ),
  MealSeedTemplate(
    name: '2 Chapati + Egg Curry + Salad',
    mealType: MealType.dinner,
    description: '2 chapati, egg curry (2 eggs), salad',
    calories: 580,
    protein: 26,
    carbs: 68,
    fat: 18,
    ingredients: [
      NewIngredient(name: 'Wheat flour (chapati)', quantity: 80, unit: 'g'),
      NewIngredient(name: 'Egg', quantity: 2, unit: 'pcs'),
      NewIngredient(name: 'Onion', quantity: 40, unit: 'g'),
      NewIngredient(name: 'Tomato', quantity: 40, unit: 'g'),
    ],
  ),
  MealSeedTemplate(
    name: '2 Chapati + Chicken Curry + Soup',
    mealType: MealType.dinner,
    description: '2 chapati, chicken curry, vegetable soup',
    calories: 620,
    protein: 34,
    carbs: 66,
    fat: 18,
    ingredients: [
      NewIngredient(name: 'Wheat flour (chapati)', quantity: 80, unit: 'g'),
      NewIngredient(name: 'Chicken', quantity: 120, unit: 'g'),
      NewIngredient(name: 'Mixed vegetables (soup)', quantity: 100, unit: 'g'),
    ],
  ),
  MealSeedTemplate(
    name: 'Millet Dishes + Dal',
    mealType: MealType.dinner,
    description: 'Millet upma/kanji with dal',
    calories: 460,
    protein: 16,
    carbs: 70,
    fat: 10,
    ingredients: [
      NewIngredient(name: 'Millet flour', quantity: 80, unit: 'g'),
      NewIngredient(name: 'Toor dal', quantity: 40, unit: 'g'),
    ],
  ),
  MealSeedTemplate(
    name: '2 Chapati + Fish Curry + Salad',
    mealType: MealType.dinner,
    description: '2 chapati, fish curry, salad',
    calories: 560,
    protein: 30,
    carbs: 64,
    fat: 16,
    ingredients: [
      NewIngredient(name: 'Wheat flour (chapati)', quantity: 80, unit: 'g'),
      NewIngredient(name: 'Fish', quantity: 110, unit: 'g'),
      NewIngredient(name: 'Cucumber', quantity: 50, unit: 'g'),
    ],
  ),
  MealSeedTemplate(
    name: 'Vegetable Soup + Chapati + Kootu',
    mealType: MealType.dinner,
    description: 'Vegetable soup, 1 chapati, kootu',
    calories: 430,
    protein: 14,
    carbs: 58,
    fat: 10,
    ingredients: [
      NewIngredient(name: 'Mixed vegetables (soup)', quantity: 120, unit: 'g'),
      NewIngredient(name: 'Wheat flour (chapati)', quantity: 40, unit: 'g'),
      NewIngredient(name: 'Chana dal', quantity: 30, unit: 'g'),
    ],
  ),
  MealSeedTemplate(
    name: '2 Chapati + Egg Bhurji + Salad',
    mealType: MealType.dinner,
    description: '2 chapati, egg bhurji, salad',
    calories: 560,
    protein: 24,
    carbs: 66,
    fat: 18,
    ingredients: [
      NewIngredient(name: 'Wheat flour (chapati)', quantity: 80, unit: 'g'),
      NewIngredient(name: 'Egg', quantity: 2, unit: 'pcs'),
      NewIngredient(name: 'Onion', quantity: 40, unit: 'g'),
      NewIngredient(name: 'Cucumber', quantity: 50, unit: 'g'),
    ],
  ),
];

class MealSeedData {
  MealSeedData._();

  static const List<MealSeedTemplate> breakfasts = _breakfasts;
  static const List<MealSeedTemplate> lunches = _lunches;
  static const List<MealSeedTemplate> snacks = _snacks;
  static const List<MealSeedTemplate> dinners = _dinners;

  static List<MealSeedTemplate> forType(MealType type) {
    switch (type) {
      case MealType.breakfast:
        return breakfasts;
      case MealType.lunch:
        return lunches;
      case MealType.snack:
        return snacks;
      case MealType.dinner:
        return dinners;
    }
  }
}
