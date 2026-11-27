import 'package:equatable/equatable.dart';

class Ingredient extends Equatable {
  const Ingredient({
    required this.id,
    required this.mealId,
    required this.name,
    required this.quantity,
    required this.unit,
  });

  final int id;
  final int mealId;
  final String name;
  final double quantity;
  final String unit;

  Ingredient scaledBy(double multiplier) => Ingredient(
    id: id,
    mealId: mealId,
    name: name,
    quantity: quantity * multiplier,
    unit: unit,
  );

  @override
  List<Object?> get props => [id, mealId, name, quantity, unit];
}

/// A shopping-list style aggregate: the same ingredient summed across
/// several meals/days.
class AggregatedIngredient extends Equatable {
  const AggregatedIngredient({
    required this.name,
    required this.quantity,
    required this.unit,
  });

  final String name;
  final double quantity;
  final String unit;

  AggregatedIngredient add(double moreQuantity) => AggregatedIngredient(
    name: name,
    quantity: quantity + moreQuantity,
    unit: unit,
  );

  @override
  List<Object?> get props => [name, quantity, unit];
}
