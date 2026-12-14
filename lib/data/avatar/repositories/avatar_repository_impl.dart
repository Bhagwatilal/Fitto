import '../../../domain/avatar/entities/avatar_config_entity.dart';
import '../../../domain/avatar/entities/avatar_item_entity.dart';
import '../../../domain/avatar/entities/transformation_stage_entity.dart';
import '../../../domain/avatar/repositories/avatar_repository.dart';
import '../datasources/avatar_local_datasource.dart';
import '../models/avatar_config_model.dart';

class AvatarRepositoryImpl implements AvatarRepository {
  final AvatarLocalDataSource localDataSource;

  AvatarRepositoryImpl(this.localDataSource);

  @override
  Future<AvatarConfigEntity> getAvatarConfig(String gender) {
    return localDataSource.getAvatarConfig(gender);
  }

  @override
  Future<bool> saveAvatarConfig(AvatarConfigEntity config) {
    return localDataSource.saveAvatarConfig(AvatarConfigModel.fromEntity(config));
  }

  @override
  Future<List<TransformationStageEntity>> getTransformationStages() {
    return localDataSource.getTransformationStages();
  }

  @override
  Future<List<AvatarItemEntity>> getLockerItems({String? gender}) {
    return localDataSource.getLockerItems(gender: gender);
  }

  @override
  Future<List<AvatarItemEntity>> getRecentUnlocks({String? gender}) {
    return localDataSource.getRecentUnlocks(gender: gender);
  }
}
