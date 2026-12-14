import 'dart:convert';
import 'dart:io';
import '../../../core/constants/app_assets.dart';
import '../../../domain/avatar/entities/avatar_item_entity.dart';
import '../../../domain/avatar/entities/transformation_stage_entity.dart';
import '../models/avatar_config_model.dart';

abstract class AvatarLocalDataSource {
  Future<AvatarConfigModel> getAvatarConfig(String gender);
  Future<bool> saveAvatarConfig(AvatarConfigModel config);
  Future<List<TransformationStageEntity>> getTransformationStages();
  Future<List<AvatarItemEntity>> getLockerItems({String? gender});
  Future<List<AvatarItemEntity>> getRecentUnlocks({String? gender});
}

class AvatarLocalDataSourceImpl implements AvatarLocalDataSource {
  static final Map<String, AvatarConfigModel> _inMemoryConfigs = {};

  static void resetForTesting() {
    _inMemoryConfigs.clear();
    try {
      final dir = Directory.systemTemp;
      final file = File('${dir.path}/fitto_avatar_config.json');
      if (file.existsSync()) {
        file.deleteSync();
      }
    } catch (_) {}
  }

  File? _getConfigFile() {
    try {
      final dir = Directory.systemTemp;
      return File('${dir.path}/fitto_avatar_config.json');
    } catch (_) {
      return null;
    }
  }

  @override
  Future<AvatarConfigModel> getAvatarConfig(String gender) async {
    final key = gender.toLowerCase().trim();
    if (_inMemoryConfigs.containsKey(key)) {
      return _inMemoryConfigs[key]!;
    }

    try {
      final file = _getConfigFile();
      if (file != null && await file.exists()) {
        final content = await file.readAsString();
        final Map<String, dynamic> data = jsonDecode(content);
        if (data.containsKey(key)) {
          final model = AvatarConfigModel.fromJson(Map<String, dynamic>.from(data[key]));
          _inMemoryConfigs[key] = model;
          return model;
        }
      }
    } catch (_) {
      // Fallback to default
    }

    // Default configuration matching the reference UI
    final defaultConfig = AvatarConfigModel(
      gender: gender.isEmpty ? 'Male' : gender,
      stageId: 'start',
      equippedTopId: 'top_perf_tee',
      equippedBottomId: 'bottom_training_joggers',
      equippedShoesId: 'shoes_fitto_runner',
      equippedAccessoryIds: const [],
    );
    _inMemoryConfigs[key] = defaultConfig;
    return defaultConfig;
  }

  @override
  Future<bool> saveAvatarConfig(AvatarConfigModel config) async {
    final key = config.gender.toLowerCase().trim();
    _inMemoryConfigs[key] = config;

    try {
      final file = _getConfigFile();
      if (file != null) {
        Map<String, dynamic> allData = {};
        if (await file.exists()) {
          try {
            allData = jsonDecode(await file.readAsString());
          } catch (_) {}
        }
        allData[key] = config.toJson();
        await file.writeAsString(jsonEncode(allData));
      }
      return true;
    } catch (_) {
      return true; // Still preserved in memory
    }
  }

  @override
  Future<List<TransformationStageEntity>> getTransformationStages() async {
    return const [
      TransformationStageEntity(
        id: 'start',
        title: 'Start',
        shortLabel: 'Start',
        thumbnailPath: AppAssets.stageStart,
        baseModelImagePath: AppAssets.avatarStageStart,
        stageIndex: 0,
        subtitle: 'Initial foundation & baseline profile',
        level: 4,
        xp: 320,
        maxXp: 500,
        streakDays: 18,
        workouts: 42,
        activeDays: 56,
      ),
      TransformationStageEntity(
        id: '1m',
        title: '1 Month',
        shortLabel: '1M',
        thumbnailPath: AppAssets.stage1m,
        baseModelImagePath: AppAssets.avatarStage1m,
        stageIndex: 1,
        subtitle: 'Core conditioning & stamina boost',
        level: 5,
        xp: 410,
        maxXp: 600,
        streakDays: 30,
        workouts: 54,
        activeDays: 68,
      ),
      TransformationStageEntity(
        id: '2m',
        title: '2 Months',
        shortLabel: '2M',
        thumbnailPath: AppAssets.stage2m,
        baseModelImagePath: AppAssets.avatarStage2m,
        stageIndex: 2,
        subtitle: 'Visible lean definition & strength gains',
        level: 6,
        xp: 520,
        maxXp: 750,
        streakDays: 45,
        workouts: 72,
        activeDays: 85,
      ),
      TransformationStageEntity(
        id: '3m',
        title: '3 Months',
        shortLabel: '3M',
        thumbnailPath: AppAssets.stage3m,
        baseModelImagePath: AppAssets.avatarStage3m,
        stageIndex: 3,
        subtitle: 'Athletic muscle sculpting & posture perfection',
        level: 7,
        xp: 680,
        maxXp: 900,
        streakDays: 60,
        workouts: 98,
        activeDays: 110,
      ),
      TransformationStageEntity(
        id: '6m',
        title: '6 Months',
        shortLabel: '6M',
        thumbnailPath: AppAssets.stage6m,
        baseModelImagePath: AppAssets.avatarStage6m,
        stageIndex: 4,
        subtitle: 'Peak performance & ultimate physique transformation',
        level: 8,
        xp: 850,
        maxXp: 1000,
        streakDays: 90,
        workouts: 140,
        activeDays: 150,
      ),
    ];
  }

  @override
  Future<List<AvatarItemEntity>> getLockerItems({String? gender}) async {
    return const [
      // TOPS
      AvatarItemEntity(
        id: 'top_perf_tee',
        name: 'Performance Tee',
        category: AvatarItemCategory.tops,
        imagePath: AppAssets.topPerfTee,
        layerPath: AppAssets.layerTopPerfTee,
        genderCompatibility: 'Both',
      ),
      AvatarItemEntity(
        id: 'top_training_hoodie',
        name: 'Training Hoodie',
        category: AvatarItemCategory.tops,
        imagePath: AppAssets.topTrainingHoodie,
        layerPath: AppAssets.layerTopTrainingHoodie,
        genderCompatibility: 'Both',
      ),
      AvatarItemEntity(
        id: 'top_oversized_tee',
        name: 'Oversized Tee',
        category: AvatarItemCategory.tops,
        imagePath: AppAssets.topOversizedTee,
        layerPath: AppAssets.layerTopOversizedTee,
        genderCompatibility: 'Both',
      ),
      AvatarItemEntity(
        id: 'top_fitto_hoodie',
        name: 'Fitto Hoodie',
        category: AvatarItemCategory.tops,
        imagePath: AppAssets.topFittoHoodie,
        layerPath: AppAssets.layerTopFittoHoodie,
        genderCompatibility: 'Both',
      ),

      // BOTTOMS
      AvatarItemEntity(
        id: 'bottom_training_shorts',
        name: 'Training Shorts',
        category: AvatarItemCategory.bottoms,
        imagePath: AppAssets.bottomTrainingShorts,
        layerPath: AppAssets.layerBottomTrainingShorts,
        genderCompatibility: 'Both',
      ),
      AvatarItemEntity(
        id: 'bottom_training_joggers',
        name: 'Training Joggers',
        category: AvatarItemCategory.bottoms,
        imagePath: AppAssets.bottomTrainingJoggers,
        layerPath: AppAssets.layerBottomTrainingJoggers,
        genderCompatibility: 'Both',
      ),
      AvatarItemEntity(
        id: 'bottom_perf_joggers',
        name: 'Performance Joggers',
        category: AvatarItemCategory.bottoms,
        imagePath: AppAssets.bottomPerfJoggers,
        layerPath: AppAssets.layerBottomPerfJoggers,
        genderCompatibility: 'Both',
      ),
      AvatarItemEntity(
        id: 'bottom_casual_shorts',
        name: 'Casual Shorts',
        category: AvatarItemCategory.bottoms,
        imagePath: AppAssets.bottomCasualShorts,
        layerPath: AppAssets.layerBottomCasualShorts,
        genderCompatibility: 'Both',
      ),

      // SHOES
      AvatarItemEntity(
        id: 'shoes_fitto_runner',
        name: 'Fitto Runner',
        category: AvatarItemCategory.shoes,
        imagePath: AppAssets.shoesFittoRunner,
        layerPath: AppAssets.layerShoesFittoRunner,
        genderCompatibility: 'Both',
      ),
      AvatarItemEntity(
        id: 'shoes_training_pro',
        name: 'Training Pro',
        category: AvatarItemCategory.shoes,
        imagePath: AppAssets.shoesTrainingPro,
        layerPath: AppAssets.layerShoesTrainingPro,
        genderCompatibility: 'Both',
      ),
      AvatarItemEntity(
        id: 'shoes_lifestyle_sneaker',
        name: 'Lifestyle Sneaker',
        category: AvatarItemCategory.shoes,
        imagePath: AppAssets.shoesLifestyleSneaker,
        layerPath: AppAssets.layerShoesLifestyleSneaker,
        genderCompatibility: 'Both',
      ),
      AvatarItemEntity(
        id: 'shoes_high_top',
        name: 'High Top',
        category: AvatarItemCategory.shoes,
        imagePath: AppAssets.shoesHighTop,
        layerPath: AppAssets.layerShoesHighTop,
        genderCompatibility: 'Both',
      ),

      // ACCESSORIES
      AvatarItemEntity(
        id: 'acc_fitto_cap',
        name: 'Fitto Cap',
        category: AvatarItemCategory.accessories,
        imagePath: AppAssets.accFittoCap,
        layerPath: AppAssets.layerAccFittoCap,
        genderCompatibility: 'Both',
      ),
      AvatarItemEntity(
        id: 'acc_gym_bag',
        name: 'Fitto Gym Bag',
        category: AvatarItemCategory.accessories,
        imagePath: AppAssets.accGymBag,
        layerPath: AppAssets.layerAccGymBag,
        genderCompatibility: 'Both',
      ),
      AvatarItemEntity(
        id: 'acc_bottle',
        name: 'Fitto Bottle',
        category: AvatarItemCategory.accessories,
        imagePath: AppAssets.accBottle,
        layerPath: AppAssets.layerAccBottle,
        genderCompatibility: 'Both',
      ),
      AvatarItemEntity(
        id: 'acc_watch',
        name: 'Fitness Watch',
        category: AvatarItemCategory.accessories,
        imagePath: AppAssets.accWatch,
        layerPath: AppAssets.layerAccWatch,
        genderCompatibility: 'Both',
      ),
    ];
  }

  @override
  Future<List<AvatarItemEntity>> getRecentUnlocks({String? gender}) async {
    return const [
      AvatarItemEntity(
        id: 'top_perf_tee',
        name: 'Performance Tee',
        category: AvatarItemCategory.tops,
        imagePath: AppAssets.topPerfTee,
        layerPath: AppAssets.layerTopPerfTee,
        isEquipped: true,
        isLocked: false,
      ),
      AvatarItemEntity(
        id: 'bottom_training_joggers',
        name: 'Training Joggers',
        category: AvatarItemCategory.bottoms,
        imagePath: AppAssets.bottomTrainingJoggers,
        layerPath: AppAssets.layerBottomTrainingJoggers,
        isEquipped: true,
        isLocked: false,
      ),
      AvatarItemEntity(
        id: 'shoes_fitto_runner',
        name: 'Fitto Runner',
        category: AvatarItemCategory.shoes,
        imagePath: AppAssets.shoesFittoRunner,
        layerPath: AppAssets.layerShoesFittoRunner,
        isEquipped: false,
        isLocked: true,
      ),
      AvatarItemEntity(
        id: 'acc_fitto_cap',
        name: 'Fitto Cap',
        category: AvatarItemCategory.accessories,
        imagePath: AppAssets.accFittoCap,
        layerPath: AppAssets.layerAccFittoCap,
        isEquipped: false,
        isLocked: true,
      ),
    ];
  }
}
