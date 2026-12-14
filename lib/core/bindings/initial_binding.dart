import 'package:get/get.dart';
import '../../domain/repositories/fitto_repositories.dart';
import '../../data/repositories/fitto_repositories_impl.dart';
import '../../domain/usecases/fitto_usecases.dart';
import '../../presentation/cart/controllers/cart_controller.dart';
import '../../presentation/main/controllers/main_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<CartController>(CartController(), permanent: true);
    Get.lazyPut<MainController>(() => MainController(), fenix: true);
    // Repositories
    Get.lazyPut<FitnessRepository>(() => FitnessRepositoryImpl(), fenix: true);
    Get.lazyPut<WorkoutRepository>(() => WorkoutRepositoryImpl(), fenix: true);
    Get.lazyPut<NutritionRepository>(() => NutritionRepositoryImpl(), fenix: true);
    Get.lazyPut<ActivityRepository>(() => ActivityRepositoryImpl(), fenix: true);
    Get.lazyPut<ShopRepository>(() => ShopRepositoryImpl(), fenix: true);

    // UseCases
    Get.lazyPut(() => GetDashboardDataUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => GetWorkoutsUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => GetWorkoutDetailsUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => GetNutritionDataUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => GetActivityDataUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => GetShopDataUseCase(Get.find()), fenix: true);
    Get.lazyPut(() => GetUserProfileUseCase(Get.find()), fenix: true);
  }
}
