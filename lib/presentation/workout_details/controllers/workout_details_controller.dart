import 'package:get/get.dart';
import '../../../core/routes/app_routes.dart';
import '../../../domain/entities/fitto_entities.dart';
import '../../../domain/usecases/fitto_usecases.dart';

class WorkoutDetailsController extends GetxController {
  final GetWorkoutDetailsUseCase getWorkoutDetailsUseCase;
  WorkoutDetailsController(this.getWorkoutDetailsUseCase);

  final workout = Rxn<WorkoutEntity>();
  final selectedExerciseIndex = 0.obs;
  final isBookmarked = false.obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    loadWorkout(args);
  }

  void loadWorkout([dynamic args]) async {
    isLoading.value = true;
    try {
      if (args is WorkoutEntity) {
        workout.value = args;
        return;
      }
      final query = (args is String && args.isNotEmpty) ? args : 'Full Body Workout';
      final loaded = await getWorkoutDetailsUseCase.execute(query);
      workout.value = loaded;
    } catch (_) {
    } finally {
      isLoading.value = false;
    }
  }

  void toggleBookmark() {
    isBookmarked.value = !isBookmarked.value;
  }

  void selectExercise(int index) {
    selectedExerciseIndex.value = index;
  }

  void startWorkout([int? startIndex]) {
    final currentWorkout = workout.value;
    final list = currentWorkout?.exercises ?? [];
    final initialIdx = startIndex ?? selectedExerciseIndex.value;
    Get.toNamed(AppRoutes.activeWorkout, arguments: {
      'workout': currentWorkout,
      'exercises': list,
      'initialIndex': (initialIdx >= 0 && initialIdx < list.length) ? initialIdx : 0,
      'workoutTitle': currentWorkout?.title ?? 'Workout',
    });
  }

  void openExercise(ExerciseEntity exercise) {
    final list = workout.value?.exercises ?? [];
    final index = list.indexWhere((e) => e.id == exercise.id);
    final chosenIdx = index >= 0 ? index : 0;
    selectedExerciseIndex.value = chosenIdx;
    startWorkout(chosenIdx);
  }
}
