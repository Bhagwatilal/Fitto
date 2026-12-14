import 'package:get/get.dart';
import '../controllers/active_workout_controller.dart';

class ActiveWorkoutBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ActiveWorkoutController>(() => ActiveWorkoutController());
  }
}
