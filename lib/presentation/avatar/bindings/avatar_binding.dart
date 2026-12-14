import 'package:get/get.dart';
import '../../../data/avatar/datasources/avatar_local_datasource.dart';
import '../../../data/avatar/repositories/avatar_repository_impl.dart';
import '../../../domain/avatar/repositories/avatar_repository.dart';
import '../../../domain/avatar/usecases/avatar_usecases.dart';
import '../controllers/avatar_controller.dart';

class AvatarBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AvatarLocalDataSource>()) {
      Get.lazyPut<AvatarLocalDataSource>(() => AvatarLocalDataSourceImpl());
    }
    if (!Get.isRegistered<AvatarRepository>()) {
      Get.lazyPut<AvatarRepository>(() => AvatarRepositoryImpl(Get.find<AvatarLocalDataSource>()));
    }

    Get.lazyPut(() => GetAvatarConfigUseCase(Get.find<AvatarRepository>()));
    Get.lazyPut(() => SaveAvatarConfigUseCase(Get.find<AvatarRepository>()));
    Get.lazyPut(() => GetTransformationStagesUseCase(Get.find<AvatarRepository>()));
    Get.lazyPut(() => GetLockerItemsUseCase(Get.find<AvatarRepository>()));
    Get.lazyPut(() => GetRecentUnlocksUseCase(Get.find<AvatarRepository>()));

    Get.lazyPut<AvatarController>(
      () => AvatarController(
        getAvatarConfigUseCase: Get.find<GetAvatarConfigUseCase>(),
        saveAvatarConfigUseCase: Get.find<SaveAvatarConfigUseCase>(),
        getTransformationStagesUseCase: Get.find<GetTransformationStagesUseCase>(),
        getLockerItemsUseCase: Get.find<GetLockerItemsUseCase>(),
        getRecentUnlocksUseCase: Get.find<GetRecentUnlocksUseCase>(),
      ),
    );
  }
}
