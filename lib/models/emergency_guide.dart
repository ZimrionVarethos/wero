enum GuideCategory {
  earthquake,
  flood,
  fire,
  tsunami,
  landslide,
  firstAid,
  volcano,
}

final class GuideSource {
  const GuideSource({required this.label, required this.url});
  final String label;
  final String url;
}

final class GuidePhase {
  const GuidePhase({required this.phaseName, required this.instructions});

  final String phaseName;
  final List<String> instructions;
}

final class EmergencyGuide {
  const EmergencyGuide({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    required this.phases,
    required this.emergencyNumbers,
    required this.iconName,
    this.sources = const [],
    this.reviewedAt,
    this.revision,
    this.learningSlug,
  });

  final String id;
  final String title;
  final GuideCategory category;
  final String summary;
  final List<GuidePhase> phases;
  final List<String> emergencyNumbers;
  final String iconName;
  final List<GuideSource> sources;
  final String? reviewedAt;
  final String? revision;
  final String? learningSlug;

  String get categoryLabel {
    return switch (category) {
      GuideCategory.earthquake => 'Gempa Bumi',
      GuideCategory.flood => 'Banjir & Cuaca',
      GuideCategory.fire => 'Kebakaran',
      GuideCategory.tsunami => 'Tsunami',
      GuideCategory.landslide => 'Tanah Longsor',
      GuideCategory.firstAid => 'Pertolongan Pertama (P3K)',
      GuideCategory.volcano => 'Gunung Api',
    };
  }
}
