class UserEntity {
  final String id;
  final String name;
  final String email;
  final String avatarUrl;
  final bool isMember;
  final String gender;
  final int age;
  final int heightCm;
  final int weightKg;
  final String activityLevel;
  final String fitnessExperience;
  final String goal;
  final double goalProgress;

  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.avatarUrl,
    this.isMember = true,
    this.gender = 'Male',
    this.age = 24,
    this.heightCm = 175,
    this.weightKg = 65,
    this.activityLevel = 'Moderate',
    this.fitnessExperience = 'Beginner',
    this.goal = 'Build a Healthier You',
    this.goalProgress = 0.70,
  });

  UserEntity copyWith({
    String? id,
    String? name,
    String? email,
    String? avatarUrl,
    bool? isMember,
    String? gender,
    int? age,
    int? heightCm,
    int? weightKg,
    String? activityLevel,
    String? fitnessExperience,
    String? goal,
    double? goalProgress,
  }) {
    return UserEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isMember: isMember ?? this.isMember,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      activityLevel: activityLevel ?? this.activityLevel,
      fitnessExperience: fitnessExperience ?? this.fitnessExperience,
      goal: goal ?? this.goal,
      goalProgress: goalProgress ?? this.goalProgress,
    );
  }
}

class WorkoutEntity {
  final String id;
  final String title;
  final String category;
  final String description;
  final String about;
  final String imagePath;
  final int durationMinutes;
  final int calories;
  final String difficulty;
  final String targetMuscles;
  final String targetMusclesImage;
  final List<ExerciseEntity> exercises;

  const WorkoutEntity({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.about,
    required this.imagePath,
    required this.durationMinutes,
    required this.calories,
    required this.difficulty,
    required this.targetMuscles,
    required this.targetMusclesImage,
    required this.exercises,
  });
}

class ExerciseEntity {
  final int id;
  final String name;
  final String setsReps;
  final int sets;
  final int reps;
  final int durationSeconds;
  final int restSeconds;
  final String targetAreas;
  final String thumbnailPath;
  final String? heroImagePath;
  final String? animationPath;
  final String? videoPath;
  final String? diagramPath;
  final List<String> instructions;

  const ExerciseEntity({
    required this.id,
    required this.name,
    required this.setsReps,
    this.sets = 3,
    this.reps = 15,
    this.durationSeconds = 30,
    this.restSeconds = 30,
    this.targetAreas = 'Legs • Glutes • Core',
    required this.thumbnailPath,
    this.heroImagePath,
    this.animationPath,
    this.videoPath,
    this.diagramPath,
    required this.instructions,
  });
}

class MealEntity {
  final String id;
  final String title;
  final String category; // Breakfast, Lunch, Dinner, Snacks
  final String description;
  final int calories;
  final int carbs;
  final int protein;
  final int fats;
  final String imagePath;
  final List<String> tags;
  final List<IngredientEntity> ingredients;
  final Map<String, String> nutritionFacts;

  const MealEntity({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.calories,
    required this.carbs,
    required this.protein,
    required this.fats,
    required this.imagePath,
    required this.tags,
    required this.ingredients,
    required this.nutritionFacts,
  });
}

class IngredientEntity {
  final String name;
  final String amount;
  final int calories;
  final String imagePath;

  const IngredientEntity({
    required this.name,
    required this.amount,
    required this.calories,
    required this.imagePath,
  });
}

class ActivityItemEntity {
  final String id;
  final String time;
  final String title;
  final String subtitle;
  final String valueText;
  final String type; // workout, meal, water, walking

  const ActivityItemEntity({
    required this.id,
    required this.time,
    required this.title,
    required this.subtitle,
    required this.valueText,
    required this.type,
  });
}

class ProductEntity {
  final String id;
  final String title;
  final String subtitle;
  final String category;
  final double rating;
  final int reviewsCount;
  final double price;
  final double? originalPrice;
  final String imagePath;
  final bool isBestseller;
  final List<String> flavorOptions;
  final List<String> sizeOptions;
  final List<String> galleryImages;
  final Map<String, String> nutritionFacts;
  final List<String> benefits;

  const ProductEntity({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.rating,
    required this.reviewsCount,
    required this.price,
    this.originalPrice,
    required this.imagePath,
    this.isBestseller = false,
    this.flavorOptions = const [],
    this.sizeOptions = const [],
    this.galleryImages = const [],
    this.nutritionFacts = const {},
    this.benefits = const [],
  });
}

class CartItemEntity {
  final String id;
  final ProductEntity product;
  final String flavor;
  final String size;
  int quantity;

  CartItemEntity({
    required this.id,
    required this.product,
    this.flavor = 'Standard',
    this.size = 'Standard',
    this.quantity = 1,
  });

  double get totalPrice => product.price * quantity;
}

