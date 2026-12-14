import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/routes/app_routes.dart';

class OnboardingController extends GetxController {
  final pageController = PageController();
  final currentPage = 0.obs;

  // Selected goal on Page 3
  final selectedGoal = 'Build Muscle'.obs;

  void onPageChanged(int index) {
    currentPage.value = index;
  }

  void nextPage() {
    if (currentPage.value < 2) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    } else {
      Get.toNamed(AppRoutes.personalDetails);
    }
  }

  void previousPage() {
    if (currentPage.value > 0) {
      pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void skip() {
    Get.toNamed(AppRoutes.personalDetails);
  }

  void completeOnboarding() {
    Get.toNamed(AppRoutes.personalDetails);
  }

  void selectGoal(String goal) {
    selectedGoal.value = goal;
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
