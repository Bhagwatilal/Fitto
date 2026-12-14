class TransformationStageEntity {
  final String id;
  final String title;
  final String shortLabel;
  final String thumbnailPath;
  final String baseModelImagePath;
  final int stageIndex;
  final String subtitle;
  final int level;
  final int xp;
  final int maxXp;
  final int streakDays;
  final int workouts;
  final int activeDays;

  const TransformationStageEntity({
    required this.id,
    required this.title,
    required this.shortLabel,
    required this.thumbnailPath,
    required this.baseModelImagePath,
    required this.stageIndex,
    required this.subtitle,
    required this.level,
    required this.xp,
    required this.maxXp,
    required this.streakDays,
    required this.workouts,
    required this.activeDays,
  });
}
