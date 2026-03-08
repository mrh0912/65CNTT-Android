class Meal {
  final String name;
  final String thumbnail;
  final String? area;

  Meal({required this.name, required this.thumbnail, this.area});

  factory Meal.fromJson(Map<String, dynamic> json) {
    return Meal(
      name: json['strMeal'] as String? ?? 'No name',
      thumbnail: json['strMealThumb'] as String? ?? '',
      area: json['strArea'] as String?,
    );
  }
}
