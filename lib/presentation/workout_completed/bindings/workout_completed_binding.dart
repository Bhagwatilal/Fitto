import 'package:get/get.dart';
import '../controllers/workout_completed_controller.dart';

class WorkoutCompletedBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<WorkoutCompletedController>(() => WorkoutCompletedController());
  }
}
