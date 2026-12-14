import 'package:get/get.dart';
import '../controllers/main_controller.dart';
import '../../home/controllers/home_controller.dart';
import '../../workouts/controllers/workouts_controller.dart';
import '../../nutrition/controllers/nutrition_controller.dart';
import '../../progress/controllers/progress_controller.dart';
import '../../shop/controllers/shop_controller.dart';

class MainBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MainController>(() => MainController(), fenix: true);
    Get.lazyPut<HomeController>(() => HomeController(Get.find()), fenix: true);
    Get.lazyPut<WorkoutsController>(() => WorkoutsController(), fenix: true);
    Get.lazyPut<NutritionController>(() => NutritionController(Get.find()), fenix: true);
    Get.lazyPut<ProgressController>(() => ProgressController(Get.find()), fenix: true);
    Get.lazyPut<ShopController>(() => ShopController(Get.find()), fenix: true);
  }
}
