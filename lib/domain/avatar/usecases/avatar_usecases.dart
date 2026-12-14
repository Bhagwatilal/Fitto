import '../entities/avatar_config_entity.dart';
import '../entities/avatar_item_entity.dart';
import '../entities/transformation_stage_entity.dart';
import '../repositories/avatar_repository.dart';

class GetAvatarConfigUseCase {
  final AvatarRepository repository;
  GetAvatarConfigUseCase(this.repository);

  Future<AvatarConfigEntity> call(String gender) {
    return repository.getAvatarConfig(gender);
  }
}

class SaveAvatarConfigUseCase {
  final AvatarRepository repository;
  SaveAvatarConfigUseCase(this.repository);

  Future<bool> call(AvatarConfigEntity config) {
    return repository.saveAvatarConfig(config);
  }
}

class GetTransformationStagesUseCase {
  final AvatarRepository repository;
  GetTransformationStagesUseCase(this.repository);

  Future<List<TransformationStageEntity>> call() {
    return repository.getTransformationStages();
  }
}

class GetLockerItemsUseCase {
  final AvatarRepository repository;
  GetLockerItemsUseCase(this.repository);

  Future<List<AvatarItemEntity>> call({String? gender}) {
    return repository.getLockerItems(gender: gender);
  }
}

class GetRecentUnlocksUseCase {
  final AvatarRepository repository;
  GetRecentUnlocksUseCase(this.repository);

  Future<List<AvatarItemEntity>> call({String? gender}) {
    return repository.getRecentUnlocks(gender: gender);
  }
}
