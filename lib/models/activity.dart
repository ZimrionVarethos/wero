final class Activity {
  const Activity({
    required this.name,
    required this.imageUrl,
    required this.calories,
    required this.category,
  });

  final String name;
  final String imageUrl;

  final int calories;
  final ActivityCategory category;
}

enum ActivityCategory { popular, moderate, intensive }
