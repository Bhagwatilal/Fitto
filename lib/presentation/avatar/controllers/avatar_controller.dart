import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../domain/avatar/entities/avatar_config_entity.dart';
import '../../../domain/avatar/entities/avatar_item_entity.dart';
import '../../../domain/avatar/entities/transformation_stage_entity.dart';
import '../../../domain/avatar/usecases/avatar_usecases.dart';
import '../../profile/controllers/profile_controller.dart';
import '../../../data/datasources/local/mock_data_source.dart';

class AvatarController extends GetxController {
  final GetAvatarConfigUseCase getAvatarConfigUseCase;
  final SaveAvatarConfigUseCase saveAvatarConfigUseCase;
  final GetTransformationStagesUseCase getTransformationStagesUseCase;
  final GetLockerItemsUseCase getLockerItemsUseCase;
  final GetRecentUnlocksUseCase getRecentUnlocksUseCase;

  AvatarController({
    required this.getAvatarConfigUseCase,
    required this.saveAvatarConfigUseCase,
    required this.getTransformationStagesUseCase,
    required this.getLockerItemsUseCase,
    required this.getRecentUnlocksUseCase,
  });

  // Loading & State
  final isLoading = true.obs;
  final isSaving = false.obs;

  // Gender & 3D Model
  final userGender = ''.obs;
  final rotationAngle = 0.0.obs;

  // Stages & Stats
  final stages = <TransformationStageEntity>[].obs;
  final selectedStageId = 'start'.obs;
  final level = 4.obs;
  final xp = 320.obs;
  final maxXp = 500.obs;
  final streakDays = 18.obs;
  final workoutsCount = 42.obs;
  final activeDays = 56.obs;

  // Locker & Outfits
  final lockerItems = <AvatarItemEntity>[].obs;
  final recentUnlocks = <AvatarItemEntity>[].obs;
  final selectedCategory = AvatarItemCategory.all.obs;

  // Equipped Items
  final equippedTop = Rxn<AvatarItemEntity>();
  final equippedBottom = Rxn<AvatarItemEntity>();
  final equippedShoes = Rxn<AvatarItemEntity>();
  final equippedAccessories = <AvatarItemEntity>[].obs;

  TransformationStageEntity? get currentStage {
    return stages.firstWhereOrNull((s) => s.id == selectedStageId.value) ??
        stages.firstOrNull;
  }

  bool get isMale => userGender.value.toLowerCase().trim() == 'male';
  bool get isFemale => userGender.value.toLowerCase().trim() == 'female';
  bool get isGenderMissing => !isMale && !isFemale;

  String get glbModelPath => isFemale ? AppAssets.modelFemale : AppAssets.modelMale;

  String get baseModelImage {
    final stage = currentStage;
    if (stage != null && stage.baseModelImagePath.isNotEmpty) {
      return stage.baseModelImagePath;
    }
    return AppAssets.avatarStageStart;
  }

  @override
  void onInit() {
    super.onInit();
    _syncGenderFromProfile();
    loadData();
  }

  void _syncGenderFromProfile() {
    try {
      if (Get.isRegistered<ProfileController>()) {
        final profileCtrl = Get.find<ProfileController>();
        final gender = profileCtrl.userGender.value.trim();
        userGender.value = gender;
        // Listen for external gender changes in profile
        ever(profileCtrl.userGender, (String newGender) {
          if (userGender.value != newGender) {
            userGender.value = newGender;
            loadData();
          }
        });
      } else {
        userGender.value = MockDataSource.currentUser.gender;
      }
    } catch (_) {
      userGender.value = MockDataSource.currentUser.gender;
    }
  }

  Future<void> loadData() async {
    isLoading.value = true;
    try {
      // 1. Load transformation stages
      final loadedStages = await getTransformationStagesUseCase();
      stages.assignAll(loadedStages);

      // 2. Load locker catalog items
      final allLockerItems = await getLockerItemsUseCase(gender: userGender.value);
      lockerItems.assignAll(allLockerItems);

      // 3. Load recent unlocks
      final unlocks = await getRecentUnlocksUseCase(gender: userGender.value);
      recentUnlocks.assignAll(unlocks);

      // 4. Load persisted config
      final config = await getAvatarConfigUseCase(userGender.value);
      _applyConfig(config);
    } catch (e) {
      debugPrint('Error loading avatar data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _applyConfig(AvatarConfigEntity config) {
    selectedStageId.value = config.stageId;
    _updateStatsFromStage(config.stageId);

    if (config.equippedTopId != null) {
      equippedTop.value = lockerItems.firstWhereOrNull((i) => i.id == config.equippedTopId);
    }
    if (config.equippedBottomId != null) {
      equippedBottom.value = lockerItems.firstWhereOrNull((i) => i.id == config.equippedBottomId);
    }
    if (config.equippedShoesId != null) {
      equippedShoes.value = lockerItems.firstWhereOrNull((i) => i.id == config.equippedShoesId);
    }

    equippedAccessories.clear();
    for (final accId in config.equippedAccessoryIds) {
      final acc = lockerItems.firstWhereOrNull((i) => i.id == accId);
      if (acc != null) {
        equippedAccessories.add(acc);
      }
    }
  }

  void selectStage(String stageId) {
    selectedStageId.value = stageId;
    _updateStatsFromStage(stageId);
  }

  void _updateStatsFromStage(String stageId) {
    final stage = stages.firstWhereOrNull((s) => s.id == stageId);
    if (stage != null) {
      level.value = stage.level;
      xp.value = stage.xp;
      maxXp.value = stage.maxXp;
      streakDays.value = stage.streakDays;
      workoutsCount.value = stage.workouts;
      activeDays.value = stage.activeDays;
    }
  }

  void setCategory(AvatarItemCategory category) {
    selectedCategory.value = category;
  }

  bool isItemEquipped(String itemId) {
    if (equippedTop.value?.id == itemId) return true;
    if (equippedBottom.value?.id == itemId) return true;
    if (equippedShoes.value?.id == itemId) return true;
    return equippedAccessories.any((acc) => acc.id == itemId);
  }

  void equipItem(AvatarItemEntity item) {
    switch (item.category) {
      case AvatarItemCategory.tops:
        if (equippedTop.value?.id == item.id) {
          // If tapped again, remains equipped or toggle if desired
        } else {
          equippedTop.value = item;
        }
        break;

      case AvatarItemCategory.bottoms:
        if (equippedBottom.value?.id == item.id) {
          // Keep equipped
        } else {
          equippedBottom.value = item;
        }
        break;

      case AvatarItemCategory.shoes:
        if (equippedShoes.value?.id == item.id) {
          // Keep equipped
        } else {
          equippedShoes.value = item;
        }
        break;

      case AvatarItemCategory.accessories:
        final existingIndex = equippedAccessories.indexWhere((acc) => acc.id == item.id);
        if (existingIndex >= 0) {
          equippedAccessories.removeAt(existingIndex);
        } else {
          equippedAccessories.add(item);
        }
        break;

      case AvatarItemCategory.all:
        break;
    }

    _refreshRecentUnlocksStatus();
  }

  void _refreshRecentUnlocksStatus() {
    final updated = recentUnlocks.map((item) {
      return item.copyWith(isEquipped: isItemEquipped(item.id));
    }).toList();
    recentUnlocks.assignAll(updated);
  }

  Future<void> saveLook() async {
    isSaving.value = true;
    try {
      final config = AvatarConfigEntity(
        gender: userGender.value,
        stageId: selectedStageId.value,
        equippedTopId: equippedTop.value?.id,
        equippedBottomId: equippedBottom.value?.id,
        equippedShoesId: equippedShoes.value?.id,
        equippedAccessoryIds: equippedAccessories.map((a) => a.id).toList(),
      );

      final success = await saveAvatarConfigUseCase(config);
      if (success && Get.context != null) {
        Get.snackbar(
          'Look Saved!',
          'Your customized Fitto Avatar has been saved successfully.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.primaryMint,
          colorText: AppColors.black,
          margin: const EdgeInsets.all(16),
          borderRadius: 16,
          duration: const Duration(seconds: 2),
          icon: const Icon(Icons.check_circle_rounded, color: AppColors.black),
        );
      }
    } catch (e) {
      if (Get.context != null) {
        Get.snackbar(
          'Save Failed',
          'Could not save avatar look. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.coral,
          colorText: AppColors.white,
          margin: const EdgeInsets.all(16),
          borderRadius: 16,
        );
      }
    } finally {
      isSaving.value = false;
    }
  }

  void updateRotation(double delta) {
    rotationAngle.value = (rotationAngle.value + delta);
  }

  void setGenderAndReload(String newGender) {
    userGender.value = newGender;
    MockDataSource.currentUser = MockDataSource.currentUser.copyWith(gender: newGender);
    if (Get.isRegistered<ProfileController>()) {
      Get.find<ProfileController>().userGender.value = newGender;
    }
    loadData();
  }
}
