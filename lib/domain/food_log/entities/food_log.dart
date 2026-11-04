class FoodLog {
  final String id;
  final String profileId;
  final String productName;
  final double weight;
  final bool planned;
  final double calories;
  final double protein;
  final double fat;
  final double carbs;
  final DateTime date;
  final DateTime createdAt;

  FoodLog({
    required this.id,
    required this.profileId,
    required this.productName,
    required this.weight,
    required this.planned,
    required this.calories,
    required this.protein,
    required this.fat,
    required this.carbs,
    required this.date,
    required this.createdAt,
  });

  factory FoodLog.fromJson(Map<String, dynamic> json) {
    return FoodLog(
      id: json['id'] as String,
      profileId: json['profileId'] as String,
      productName: json['productName'] as String,
      weight: (json['weight'] as num).toDouble(),
      planned: json['planned'] as bool,
      calories: (json['calories'] as num).toDouble(),
      protein: (json['protein'] as num).toDouble(),
      fat: (json['fat'] as num).toDouble(),
      carbs: (json['carbs'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
