enum AvatarItemCategory {
  all,
  tops,
  bottoms,
  shoes,
  accessories,
}

extension AvatarItemCategoryExtension on AvatarItemCategory {
  String get label {
    switch (this) {
      case AvatarItemCategory.all:
        return 'ALL';
      case AvatarItemCategory.tops:
        return 'TOPS';
      case AvatarItemCategory.bottoms:
        return 'BOTTOMS';
      case AvatarItemCategory.shoes:
        return 'SHOES';
      case AvatarItemCategory.accessories:
        return 'ACCESSORIES';
    }
  }

  String get sectionTitle {
    switch (this) {
      case AvatarItemCategory.all:
        return 'All';
      case AvatarItemCategory.tops:
        return 'Tops';
      case AvatarItemCategory.bottoms:
        return 'Bottoms';
      case AvatarItemCategory.shoes:
        return 'Shoes';
      case AvatarItemCategory.accessories:
        return 'Accessories';
    }
  }
}

class AvatarItemEntity {
  final String id;
  final String name;
  final AvatarItemCategory category;
  final String imagePath;
  final String? layerPath;
  final String? glbPath;
  final bool isEquipped;
  final bool isLocked;
  final String? genderCompatibility; // 'Male', 'Female', or 'Both'

  const AvatarItemEntity({
    required this.id,
    required this.name,
    required this.category,
    required this.imagePath,
    this.layerPath,
    this.glbPath,
    this.isEquipped = false,
    this.isLocked = false,
    this.genderCompatibility = 'Both',
  });

  AvatarItemEntity copyWith({
    String? id,
    String? name,
    AvatarItemCategory? category,
    String? imagePath,
    String? layerPath,
    String? glbPath,
    bool? isEquipped,
    bool? isLocked,
    String? genderCompatibility,
  }) {
    return AvatarItemEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      imagePath: imagePath ?? this.imagePath,
      layerPath: layerPath ?? this.layerPath,
      glbPath: glbPath ?? this.glbPath,
      isEquipped: isEquipped ?? this.isEquipped,
      isLocked: isLocked ?? this.isLocked,
      genderCompatibility: genderCompatibility ?? this.genderCompatibility,
    );
  }
}
