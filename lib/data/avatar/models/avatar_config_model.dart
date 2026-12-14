import '../../../domain/avatar/entities/avatar_config_entity.dart';

class AvatarConfigModel extends AvatarConfigEntity {
  const AvatarConfigModel({
    required super.gender,
    required super.stageId,
    super.equippedTopId,
    super.equippedBottomId,
    super.equippedShoesId,
    super.equippedAccessoryIds,
  });

  factory AvatarConfigModel.fromJson(Map<String, dynamic> json) {
    return AvatarConfigModel(
      gender: json['gender'] as String? ?? 'Male',
      stageId: json['stageId'] as String? ?? 'start',
      equippedTopId: json['equippedTopId'] as String?,
      equippedBottomId: json['equippedBottomId'] as String?,
      equippedShoesId: json['equippedShoesId'] as String?,
      equippedAccessoryIds: (json['equippedAccessoryIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'gender': gender,
      'stageId': stageId,
      'equippedTopId': equippedTopId,
      'equippedBottomId': equippedBottomId,
      'equippedShoesId': equippedShoesId,
      'equippedAccessoryIds': equippedAccessoryIds,
    };
  }

  factory AvatarConfigModel.fromEntity(AvatarConfigEntity entity) {
    return AvatarConfigModel(
      gender: entity.gender,
      stageId: entity.stageId,
      equippedTopId: entity.equippedTopId,
      equippedBottomId: entity.equippedBottomId,
      equippedShoesId: entity.equippedShoesId,
      equippedAccessoryIds: entity.equippedAccessoryIds,
    );
  }
}
