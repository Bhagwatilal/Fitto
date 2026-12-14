import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:fitto/core/bindings/initial_binding.dart';
import 'package:fitto/domain/avatar/entities/avatar_item_entity.dart';
import 'package:fitto/data/avatar/datasources/avatar_local_datasource.dart';
import 'package:fitto/data/avatar/repositories/avatar_repository_impl.dart';
import 'package:fitto/domain/avatar/repositories/avatar_repository.dart';
import 'package:fitto/domain/avatar/usecases/avatar_usecases.dart';
import 'package:fitto/presentation/avatar/controllers/avatar_controller.dart';
import 'package:fitto/data/datasources/local/mock_data_source.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Avatar & Fitto Locker Unit Tests', () {
    late AvatarLocalDataSource localDataSource;
    late AvatarRepository repository;
    late AvatarController controller;

    setUp(() {
      Get.reset();
      InitialBinding().dependencies();
      AvatarLocalDataSourceImpl.resetForTesting();

      localDataSource = AvatarLocalDataSourceImpl();
      repository = AvatarRepositoryImpl(localDataSource);

      controller = AvatarController(
        getAvatarConfigUseCase: GetAvatarConfigUseCase(repository),
        saveAvatarConfigUseCase: SaveAvatarConfigUseCase(repository),
        getTransformationStagesUseCase: GetTransformationStagesUseCase(repository),
        getLockerItemsUseCase: GetLockerItemsUseCase(repository),
        getRecentUnlocksUseCase: GetRecentUnlocksUseCase(repository),
      );
    });

    test('Loads stages and default outfit items correctly', () async {
      await controller.loadData();

      expect(controller.stages.length, 5);
      expect(controller.lockerItems.length, 16);
      expect(controller.recentUnlocks.length, 4);

      // Verify default equipped outfit matching reference UI
      expect(controller.equippedTop.value?.id, 'top_perf_tee');
      expect(controller.equippedBottom.value?.id, 'bottom_training_joggers');
      expect(controller.equippedShoes.value?.id, 'shoes_fitto_runner');
      expect(controller.equippedAccessories.isEmpty, isTrue);
    });

    test('Transformation stage selection updates stats correctly', () async {
      await controller.loadData();

      // Default stage 'start'
      expect(controller.selectedStageId.value, 'start');
      expect(controller.level.value, 4);
      expect(controller.xp.value, 320);
      expect(controller.streakDays.value, 18);
      expect(controller.workoutsCount.value, 42);
      expect(controller.activeDays.value, 56);

      // Select '1m'
      controller.selectStage('1m');
      expect(controller.selectedStageId.value, '1m');
      expect(controller.level.value, 5);
      expect(controller.xp.value, 410);

      // Select '6m'
      controller.selectStage('6m');
      expect(controller.selectedStageId.value, '6m');
      expect(controller.level.value, 8);
      expect(controller.xp.value, 850);
      expect(controller.streakDays.value, 90);
    });

    test('Equipping tops replaces previous top', () async {
      await controller.loadData();

      final hoodie = controller.lockerItems.firstWhere((i) => i.id == 'top_training_hoodie');
      controller.equipItem(hoodie);

      expect(controller.equippedTop.value?.id, 'top_training_hoodie');
      expect(controller.isItemEquipped('top_training_hoodie'), isTrue);
      expect(controller.isItemEquipped('top_perf_tee'), isFalse);
    });

    test('Equipping accessories stacks them', () async {
      await controller.loadData();

      final bag = controller.lockerItems.firstWhere((i) => i.id == 'acc_gym_bag');
      final bottle = controller.lockerItems.firstWhere((i) => i.id == 'acc_bottle');

      controller.equipItem(bag);
      controller.equipItem(bottle);

      expect(controller.isItemEquipped('acc_gym_bag'), isTrue);
      expect(controller.isItemEquipped('acc_bottle'), isTrue);
      expect(controller.equippedAccessories.length, 2);
    });

    test('Save look persists and restores configuration', () async {
      await controller.loadData();

      // Change bottom and stage
      final shorts = controller.lockerItems.firstWhere((i) => i.id == 'bottom_casual_shorts');
      controller.equipItem(shorts);
      controller.selectStage('2m');

      await controller.saveLook();

      // Create new controller instance and load
      final newController = AvatarController(
        getAvatarConfigUseCase: GetAvatarConfigUseCase(repository),
        saveAvatarConfigUseCase: SaveAvatarConfigUseCase(repository),
        getTransformationStagesUseCase: GetTransformationStagesUseCase(repository),
        getLockerItemsUseCase: GetLockerItemsUseCase(repository),
        getRecentUnlocksUseCase: GetRecentUnlocksUseCase(repository),
      );

      await newController.loadData();
      expect(newController.selectedStageId.value, '2m');
      expect(newController.equippedBottom.value?.id, 'bottom_casual_shorts');
    });

    test('Gender source of truth determines correct GLB path', () async {
      controller.userGender.value = 'Male';
      expect(controller.isMale, isTrue);
      expect(controller.glbModelPath, 'assets/models/fitto_model_male.glb');

      controller.userGender.value = 'Female';
      expect(controller.isFemale, isTrue);
      expect(controller.glbModelPath, 'assets/models/fitto_model_female.glb');
    });
  });
}
