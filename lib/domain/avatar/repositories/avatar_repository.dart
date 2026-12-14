import '../entities/avatar_config_entity.dart';
import '../entities/avatar_item_entity.dart';
import '../entities/transformation_stage_entity.dart';

abstract class AvatarRepository {
  Future<AvatarConfigEntity> getAvatarConfig(String gender);
  Future<bool> saveAvatarConfig(AvatarConfigEntity config);
  Future<List<TransformationStageEntity>> getTransformationStages();
  Future<List<AvatarItemEntity>> getLockerItems({String? gender});
  Future<List<AvatarItemEntity>> getRecentUnlocks({String? gender});
}
