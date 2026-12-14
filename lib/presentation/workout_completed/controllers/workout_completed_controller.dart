import 'package:get/get.dart';
import '../../../core/routes/app_routes.dart';
import '../../../data/datasources/local/mock_data_source.dart';

class WorkoutCompletedController extends GetxController {
  final exercises = MockDataSource.fullBodyExercises;

  void doItAgain() {
    Get.offNamed(AppRoutes.activeWorkout);
  }

  void finish() {
    Get.offAllNamed(AppRoutes.home);
  }
}
