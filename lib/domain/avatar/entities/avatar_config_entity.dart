class AvatarConfigEntity {
  final String gender; // 'Male', 'Female', or ''
  final String stageId;
  final String? equippedTopId;
  final String? equippedBottomId;
  final String? equippedShoesId;
  final List<String> equippedAccessoryIds;

  const AvatarConfigEntity({
    required this.gender,
    required this.stageId,
    this.equippedTopId,
    this.equippedBottomId,
    this.equippedShoesId,
    this.equippedAccessoryIds = const [],
  });

  AvatarConfigEntity copyWith({
    String? gender,
    String? stageId,
    String? equippedTopId,
    String? equippedBottomId,
    String? equippedShoesId,
    List<String>? equippedAccessoryIds,
  }) {
    return AvatarConfigEntity(
      gender: gender ?? this.gender,
      stageId: stageId ?? this.stageId,
      equippedTopId: equippedTopId ?? this.equippedTopId,
      equippedBottomId: equippedBottomId ?? this.equippedBottomId,
      equippedShoesId: equippedShoesId ?? this.equippedShoesId,
      equippedAccessoryIds: equippedAccessoryIds ?? this.equippedAccessoryIds,
    );
  }
}
