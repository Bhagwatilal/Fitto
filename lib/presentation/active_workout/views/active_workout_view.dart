import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/widgets/fitto_circular_progress.dart';
import '../../../domain/entities/fitto_entities.dart';
import 'package:video_player/video_player.dart';
import '../controllers/active_workout_controller.dart';

class ActiveWorkoutView extends GetView<ActiveWorkoutController> {
  const ActiveWorkoutView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Top Dark App Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  _buildDarkIconButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => Get.back(),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          'Active Workout',
                          style: GoogleFonts.outfit(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.white,
                          ),
                        ),
                        Obx(
                          () => Text(
                            '${controller.workoutTitle.value} • ${controller.currentExerciseIndex.value + 1} of ${controller.exercises.length}',
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              color: const Color(0xFFBAC0CF),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      _buildDarkIconButton(icon: Icons.music_note_rounded),
                      const SizedBox(width: 6),
                      Obx(
                        () => _buildDarkIconButton(
                          icon: controller.isMuted.value
                              ? Icons.volume_off_rounded
                              : Icons.volume_up_rounded,
                          onTap: controller.toggleMute,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Obx(
                        () => _buildDarkIconButton(
                          icon: controller.isVideo.value
                              ? Icons.videocam_rounded
                              : Icons.image_rounded,
                          onTap: controller.toggleVideo,
                        ),
                      ),
                      const SizedBox(width: 6),
                      _buildDarkIconButton(
                        icon: Icons.fullscreen_rounded,
                        onTap: () {
                          Get.dialog(
                            Dialog(
                              backgroundColor: Colors.black,
                              insetPadding: EdgeInsets.zero,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Center(
                                    child: Obx(() {
                                      final ex = controller.currentExercise;
                                      final isVideo = controller.isVideo.value;
                                      final isInitialized = controller.isVideoInitialized.value;
                                      final vpc = controller.videoPlayerController;

                                      if (isVideo && isInitialized && vpc != null && vpc.value.isInitialized) {
                                        return AspectRatio(
                                          aspectRatio: vpc.value.aspectRatio,
                                          child: VideoPlayer(vpc),
                                        );
                                      }

                                      final path = ex.heroImagePath ?? ex.thumbnailPath;
                                      return Image.asset(path, fit: BoxFit.contain);
                                    }),
                                  ),
                                  Positioned(
                                    top: 40,
                                    right: 20,
                                    child: IconButton(
                                      icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
                                      onPressed: () => Get.back(),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingScreen),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),

                    // Active Exercise Photo / Video Area
                    Container(
                      height: 280,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.4),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // Dynamic Video / Animation or Hero Photo for CURRENT EXERCISE
                          Obx(() {
                            final ex = controller.currentExercise;
                            final isVideo = controller.isVideo.value;
                            final isInitialized = controller.isVideoInitialized.value;
                            final vpc = controller.videoPlayerController;

                            if (isVideo && isInitialized && vpc != null && vpc.value.isInitialized) {
                              return FittedBox(
                                fit: BoxFit.cover,
                                clipBehavior: Clip.hardEdge,
                                child: SizedBox(
                                  width: vpc.value.size.width > 0 ? vpc.value.size.width : 720,
                                  height: vpc.value.size.height > 0 ? vpc.value.size.height : 480,
                                  child: VideoPlayer(vpc),
                                ),
                              );
                            }

                            final mediaPath = ex.heroImagePath ?? ex.thumbnailPath;

                            return Image.asset(
                              mediaPath,
                              key: ValueKey('${ex.id}_$isVideo'),
                              fit: BoxFit.cover,
                              gaplessPlayback: false,
                              errorBuilder: (context, error, stackTrace) => Image.asset(
                                ex.heroImagePath ?? AppAssets.activeSquatHero,
                                fit: BoxFit.cover,
                              ),
                            );
                          }),

                          // Cinematic gradient overlay
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.black.withValues(alpha: 0.35),
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.8),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),

                          // Pause tap overlay with play button in center
                          Positioned.fill(
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: controller.togglePause,
                                child: Obx(() {
                                  if (!controller.isPaused.value) {
                                    return const SizedBox.shrink();
                                  }
                                  return Container(
                                    color: Colors.black.withValues(alpha: 0.4),
                                    child: Center(
                                      child: Container(
                                        width: 56,
                                        height: 56,
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryMint.withValues(alpha: 0.95),
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withValues(alpha: 0.35),
                                              blurRadius: 12,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: const Icon(
                                          Icons.play_arrow_rounded,
                                          color: AppColors.white,
                                          size: 36,
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ),
                          ),

                          // Exercise badge & title & tags
                          Positioned(
                            left: 16,
                            top: 16,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Obx(
                                  () => Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryMint,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'Exercise ${controller.currentExerciseIndex.value + 1} of ${controller.exercises.length}',
                                      style: GoogleFonts.outfit(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.white,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Obx(
                                  () => Text(
                                    controller.currentExercise.name,
                                    style: GoogleFonts.outfit(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Obx(() {
                                  final tags = controller.currentExercise.targetAreas
                                      .split('•')
                                      .map((t) => t.trim())
                                      .where((t) => t.isNotEmpty)
                                      .toList();
                                  return Row(
                                    children: tags.map((tag) {
                                      return Container(
                                        margin: const EdgeInsets.only(right: 6),
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(alpha: 0.5),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          tag,
                                          style: GoogleFonts.outfit(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.white,
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  );
                                }),
                              ],
                            ),
                          ),

                          // Circular countdown on bottom left
                          Positioned(
                            left: 16,
                            bottom: 16,
                            child: Column(
                              children: [
                                Obx(
                                  () => FittoCircularProgress(
                                    percentage: controller.remainingSeconds.value /
                                        controller.currentExercise.durationSeconds.toDouble(),
                                    size: 80,
                                    strokeWidth: 8,
                                    backgroundColor: const Color(0xFF2C3038),
                                    progressColor: AppColors.primaryMint,
                                    centerWidget: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          '${controller.remainingSeconds.value}',
                                          style: GoogleFonts.outfit(
                                            fontSize: 22,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.white,
                                          ),
                                        ),
                                        Text(
                                          'sec',
                                          style: GoogleFonts.outfit(
                                            fontSize: 10,
                                            color: const Color(0xFFBAC0CF),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Obx(
                                  () => Text(
                                    controller.isPaused.value ? 'Paused' : 'Active...',
                                    style: GoogleFonts.outfit(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Reps counter pill on bottom right
                          Positioned(
                            right: 16,
                            bottom: 24,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.65),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                              ),
                              child: Column(
                                children: [
                                  Obx(
                                    () => Text(
                                      '${controller.currentRep.value} / ${controller.targetReps.value}',
                                      style: GoogleFonts.outfit(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.white,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    'Reps',
                                    style: GoogleFonts.outfit(
                                      fontSize: 10,
                                      color: const Color(0xFFBAC0CF),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // "How to do it?" White Container Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'How to do it?',
                            style: GoogleFonts.outfit(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Obx(() {
                                final ex = controller.currentExercise;
                                final diagram = ex.diagramPath ?? AppAssets.howToSquat;
                                return SizedBox(
                                  width: 105,
                                  height: 95,
                                  child: Image.asset(
                                    diagram,
                                    key: ValueKey('diagram_${ex.id}'),
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stackTrace) => Image.asset(
                                      AppAssets.howToSquat,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                );
                              }),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Obx(
                                  () => Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: controller.currentExercise.instructions.map((inst) {
                                      return Padding(
                                        padding: const EdgeInsets.only(bottom: 6),
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Icon(
                                              Icons.check_circle_rounded,
                                              size: 14,
                                              color: AppColors.primaryMint,
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                inst,
                                                style: GoogleFonts.outfit(
                                                  fontSize: 11,
                                                  color: AppColors.textSecondary,
                                                  height: 1.25,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Player Controls (Previous, Pause, Next)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: controller.previousExercise,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                            decoration: BoxDecoration(
                              color: AppColors.cardDark,
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.skip_previous_rounded, color: AppColors.white, size: 20),
                                const SizedBox(width: 6),
                                Text(
                                  'Previous',
                                  style: GoogleFonts.outfit(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Big mint circular pause button
                        Obx(
                          () => GestureDetector(
                            onTap: controller.togglePause,
                            child: Column(
                              children: [
                                Container(
                                  width: 62,
                                  height: 62,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primaryMint,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    controller.isPaused.value
                                        ? Icons.play_arrow_rounded
                                        : Icons.pause_rounded,
                                    color: AppColors.white,
                                    size: 34,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  controller.isPaused.value ? 'Resume' : 'Pause',
                                  style: GoogleFonts.outfit(
                                    fontSize: 11,
                                    color: AppColors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        GestureDetector(
                          onTap: controller.nextExercise,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            decoration: BoxDecoration(
                              color: AppColors.cardDark,
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  'Next',
                                  style: GoogleFonts.outfit(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.white,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(Icons.skip_next_rounded, color: AppColors.white, size: 20),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Horizontal Up Next Exercise Previews
                    Obx(() {
                      final next1 = controller.nextUpcomingExercise;
                      final next2 = controller.thirdUpcomingExercise;
                      if (next1 == null && next2 == null) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.cardDark,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: const BoxDecoration(
                                  color: AppColors.primaryMint,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.flag_rounded, color: AppColors.white, size: 16),
                              ),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Final Exercise!',
                                    style: GoogleFonts.outfit(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.white,
                                    ),
                                  ),
                                  Text(
                                    'Give it your all to complete the workout!',
                                    style: GoogleFonts.outfit(
                                      fontSize: 10,
                                      color: const Color(0xFFBAC0CF),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }

                      return Row(
                        children: [
                          if (next1 != null)
                            Expanded(
                              child: _buildUpNextCard(
                                index: controller.currentExerciseIndex.value + 2,
                                exercise: next1,
                                isPrimary: true,
                              ),
                            ),
                          if (next1 != null && next2 != null)
                            const SizedBox(width: 10),
                          if (next2 != null)
                            Expanded(
                              child: _buildUpNextCard(
                                index: controller.currentExerciseIndex.value + 3,
                                exercise: next2,
                                isPrimary: false,
                              ),
                            )
                          else if (next1 != null)
                            const Spacer(),
                        ],
                      );
                    }),
                    const SizedBox(height: 16),

                    // Bottom Stats Bar (Calories, Total Time, Exercises)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.cardDark,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.local_fire_department_rounded, color: AppColors.peach, size: 22),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${controller.caloriesBurned.value} kcal',
                                    style: GoogleFonts.outfit(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.white,
                                    ),
                                  ),
                                  Text(
                                    'Calories',
                                    style: GoogleFonts.outfit(fontSize: 10, color: const Color(0xFFBAC0CF)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Container(width: 1, height: 26, color: Colors.white.withValues(alpha: 0.1)),
                          Row(
                            children: [
                              const Icon(Icons.access_time_rounded, color: AppColors.white, size: 20),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Obx(
                                    () => Text(
                                      controller.formattedTotalTime,
                                      style: GoogleFonts.outfit(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.white,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    'Total Time',
                                    style: GoogleFonts.outfit(fontSize: 10, color: const Color(0xFFBAC0CF)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Container(width: 1, height: 26, color: Colors.white.withValues(alpha: 0.1)),
                          Row(
                            children: [
                              const Icon(Icons.list_alt_rounded, color: AppColors.white, size: 20),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${controller.exercises.length}',
                                    style: GoogleFonts.outfit(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.white,
                                    ),
                                  ),
                                  Text(
                                    'Exercises',
                                    style: GoogleFonts.outfit(fontSize: 10, color: const Color(0xFFBAC0CF)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDarkIconButton({required IconData icon, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: AppColors.cardDark,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.white, size: 16),
      ),
    );
  }

  Widget _buildUpNextCard({
    required int index,
    required ExerciseEntity exercise,
    required bool isPrimary,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              color: Color(0xFF33363F),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$index',
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 44,
              height: 34,
              child: Image.asset(
                exercise.thumbnailPath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: Colors.white10,
                  child: const Icon(Icons.fitness_center, size: 16, color: Colors.white54),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isPrimary)
                  Text(
                    'Up Next',
                    style: GoogleFonts.outfit(fontSize: 9, color: AppColors.primaryMint),
                  ),
                Text(
                  exercise.name,
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${exercise.sets} sets × ${exercise.reps} reps',
                  style: GoogleFonts.outfit(fontSize: 9, color: const Color(0xFFBAC0CF)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
