import 'dart:async';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/routes/app_routes.dart';
import '../../../domain/entities/fitto_entities.dart';
import '../../../data/datasources/local/mock_data_source.dart';

class ExerciseDetailsController extends GetxController {
  final currentExerciseIndex = 0.obs;
  final remainingSeconds = 25.obs;
  final isPaused = false.obs;
  final isVideoTab = true.obs;
  final isMuted = false.obs;
  final workoutTitle = 'Full Body Workout'.obs;
  final workoutExercises = <ExerciseEntity>[].obs;

  VideoPlayerController? videoPlayerController;
  final isVideoInitialized = false.obs;

  Timer? _timer;

  List<ExerciseEntity> get exercises =>
      workoutExercises.isNotEmpty ? workoutExercises : MockDataSource.fullBodyExercises;

  ExerciseEntity get currentExercise =>
      exercises[currentExerciseIndex.value.clamp(0, (exercises.length - 1).clamp(0, 999))];

  @override
  void onInit() {
    super.onInit();
    _loadArguments();
    remainingSeconds.value = currentExercise.durationSeconds;
    _initializeVideoPlayer();
    startTimer();
  }

  void _loadArguments() {
    final args = Get.arguments;
    if (args == null) return;

    if (args is WorkoutEntity) {
      workoutTitle.value = args.title;
      if (args.exercises.isNotEmpty) {
        workoutExercises.assignAll(args.exercises);
      }
      currentExerciseIndex.value = 0;
    } else if (args is Map) {
      if (args['workout'] is WorkoutEntity) {
        final w = args['workout'] as WorkoutEntity;
        workoutTitle.value = w.title;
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

  void _initializeVideoPlayer() {
    final oldController = videoPlayerController;
    videoPlayerController = null;
    isVideoInitialized.value = false;
    oldController?.dispose();

    final videoPath = currentExercise.videoPath ?? AppAssets.squatVideo;
    if (videoPath.isNotEmpty) {
      final controller = VideoPlayerController.asset(videoPath);
      videoPlayerController = controller;
      controller.initialize().then((_) {
        if (videoPlayerController == controller) {
          isVideoInitialized.value = true;
          controller.setLooping(true);
          controller.setVolume(isMuted.value ? 0.0 : 1.0);
          if (!isPaused.value && isVideoTab.value) {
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

  void toggleMute() {
    isMuted.value = !isMuted.value;
    videoPlayerController?.setVolume(isMuted.value ? 0.0 : 1.0);
  }

  void startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!isPaused.value) {
        if (remainingSeconds.value > 0) {
          remainingSeconds.value--;
        } else {
          onNextExercise();
        }
      }
    });
  }

  void togglePause() {
    isPaused.value = !isPaused.value;
    if (isPaused.value) {
      videoPlayerController?.pause();
    } else {
      if (isVideoTab.value) {
        videoPlayerController?.play();
      }
    }
  }

  void onNextExercise() {
    if (currentExerciseIndex.value < exercises.length - 1) {
      currentExerciseIndex.value++;
      remainingSeconds.value = currentExercise.durationSeconds;
      _initializeVideoPlayer();
    } else {
      endWorkout();
    }
  }

  void onPreviousExercise() {
    if (currentExerciseIndex.value > 0) {
      currentExerciseIndex.value--;
      remainingSeconds.value = currentExercise.durationSeconds;
      _initializeVideoPlayer();
    }
  }

  void toggleTab(bool isVideo) {
    isVideoTab.value = isVideo;
    if (isVideoTab.value) {
      if (!isPaused.value) {
        videoPlayerController?.play();
      }
    } else {
      videoPlayerController?.pause();
    }
  }

  void endWorkout() {
    _timer?.cancel();
    videoPlayerController?.pause();
    Get.offNamed(AppRoutes.workoutCompleted);
  }

  @override
  void onClose() {
    _timer?.cancel();
    videoPlayerController?.dispose();
    super.onClose();
  }
}
