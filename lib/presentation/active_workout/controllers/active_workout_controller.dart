import 'dart:async';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import '../../../core/routes/app_routes.dart';
import '../../../domain/entities/fitto_entities.dart';
import '../../../data/datasources/local/mock_data_source.dart';

class ActiveWorkoutController extends GetxController {
  final currentExerciseIndex = 0.obs;
  final remainingSeconds = 25.obs;
  final currentRep = 1.obs;
  final targetReps = 15.obs;
  final isPaused = false.obs;
  final isVideo = true.obs;
  final isMuted = false.obs;
  final totalElapsedSeconds = 0.obs;
  final caloriesBurned = 320.obs;
  final isVideoInitialized = false.obs;
  final workoutTitle = 'Full Body Workout'.obs;
  final workoutExercises = <ExerciseEntity>[].obs;

  VideoPlayerController? videoPlayerController;
  Timer? _timer;

  List<ExerciseEntity> get exercises =>
      workoutExercises.isNotEmpty ? workoutExercises : MockDataSource.fullBodyExercises;

  ExerciseEntity get currentExercise =>
      exercises[currentExerciseIndex.value.clamp(0, (exercises.length - 1).clamp(0, 999))];

  ExerciseEntity? get nextUpcomingExercise =>
      (currentExerciseIndex.value + 1 < exercises.length)
          ? exercises[currentExerciseIndex.value + 1]
          : null;

  ExerciseEntity? get thirdUpcomingExercise =>
      (currentExerciseIndex.value + 2 < exercises.length)
          ? exercises[currentExerciseIndex.value + 2]
          : null;

  @override
  void onInit() {
    super.onInit();
    _loadArguments();
    _syncExerciseState();
    startWorkoutTimer();
  }

  void _loadArguments() {
    final args = Get.arguments;
    if (args == null) return;

    if (args is WorkoutEntity) {
      workoutTitle.value = args.title;
      caloriesBurned.value = args.calories;
      if (args.exercises.isNotEmpty) {
        workoutExercises.assignAll(args.exercises);
      }
      currentExerciseIndex.value = 0;
    } else if (args is Map) {
      if (args['workout'] is WorkoutEntity) {
        final w = args['workout'] as WorkoutEntity;
        workoutTitle.value = w.title;
        caloriesBurned.value = w.calories;
        if (w.exercises.isNotEmpty && args['exercises'] == null) {
          workoutExercises.assignAll(w.exercises);
        }
      }
      if (args['workoutTitle'] is String) {
        workoutTitle.value = args['workoutTitle'] as String;
      }
      if (args['exercises'] is List<ExerciseEntity>) {
        final list = args['exercises'] as List<ExerciseEntity>;
        if (list.isNotEmpty) {
          workoutExercises.assignAll(list);
        }
      }
      if (args['initialIndex'] is int) {
        final idx = args['initialIndex'] as int;
        currentExerciseIndex.value = idx.clamp(0, (exercises.length - 1).clamp(0, 999));
      } else if (args['exercise'] is ExerciseEntity) {
        final targetEx = args['exercise'] as ExerciseEntity;
        final idx = exercises.indexWhere((e) => e.id == targetEx.id);
        if (idx >= 0) {
          currentExerciseIndex.value = idx;
        }
      }
    } else if (args is ExerciseEntity) {
      final idx = exercises.indexWhere((e) => e.id == args.id);
      if (idx >= 0) {
        currentExerciseIndex.value = idx;
      }
    }
  }

  void startWorkoutTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isPaused.value) return;

      totalElapsedSeconds.value++;

      if (remainingSeconds.value > 0) {
        remainingSeconds.value--;
        final duration = currentExercise.durationSeconds;
        if (duration > 0 && targetReps.value > 0) {
          final elapsed = duration - remainingSeconds.value;
          final calcReps = ((elapsed / duration) * targetReps.value).clamp(1, targetReps.value).toInt();
          currentRep.value = calcReps;
        }
      } else {
        nextExercise();
      }
    });
  }

  void _syncExerciseState() {
    remainingSeconds.value = currentExercise.durationSeconds;
    targetReps.value = currentExercise.reps;
    currentRep.value = 1;
    _initializeVideoPlayer();
  }

  void _initializeVideoPlayer() {
    final oldController = videoPlayerController;
    videoPlayerController = null;
    isVideoInitialized.value = false;
    oldController?.dispose();

    final videoPath = currentExercise.videoPath;
    if (videoPath != null && videoPath.isNotEmpty) {
      final controller = VideoPlayerController.asset(videoPath);
      videoPlayerController = controller;
      controller.initialize().then((_) {
        if (videoPlayerController == controller) {
          isVideoInitialized.value = true;
          controller.setLooping(true);
          controller.setVolume(isMuted.value ? 0.0 : 1.0);
          if (!isPaused.value && isVideo.value) {
            controller.play();
          }
        }
      }).catchError((_) {
        if (videoPlayerController == controller) {
          isVideoInitialized.value = false;
        }
      });
    }
  }

  void toggleVideo() {
    isVideo.value = !isVideo.value;
    if (isVideo.value) {
      if (!isPaused.value) {
        videoPlayerController?.play();
      }
    } else {
      videoPlayerController?.pause();
    }
  }

  void toggleMute() {
    isMuted.value = !isMuted.value;
    videoPlayerController?.setVolume(isMuted.value ? 0.0 : 1.0);
  }

  void togglePause() {
    isPaused.value = !isPaused.value;
    if (isPaused.value) {
      videoPlayerController?.pause();
    } else {
      if (isVideo.value) {
        videoPlayerController?.play();
      }
    }
  }

  void nextExercise() {
    if (currentExerciseIndex.value < exercises.length - 1) {
      currentExerciseIndex.value++;
      _syncExerciseState();
    } else {
      finishWorkout();
    }
  }

  void previousExercise() {
    if (currentExerciseIndex.value > 0) {
      currentExerciseIndex.value--;
      _syncExerciseState();
    }
  }

  void finishWorkout() {
    _timer?.cancel();
    videoPlayerController?.pause();
    Get.offNamed(AppRoutes.workoutCompleted);
  }

  String get formattedTotalTime {
    final mins = (totalElapsedSeconds.value ~/ 60).toString().padLeft(2, '0');
    final secs = (totalElapsedSeconds.value % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  void onClose() {
    _timer?.cancel();
    videoPlayerController?.dispose();
    videoPlayerController = null;
    super.onClose();
  }
}
