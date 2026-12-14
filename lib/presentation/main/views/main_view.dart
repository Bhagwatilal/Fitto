import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/fitto_bottom_navigation.dart';
import '../controllers/main_controller.dart';
import '../../home/views/home_view.dart';
import '../../workouts/views/workouts_view.dart';
import '../../nutrition/views/nutrition_view.dart';
import '../../progress/views/progress_view.dart';
import '../../shop/views/shop_view.dart';

class MainView extends GetView<MainController> {
  final int initialIndex;
  const MainView({super.key, this.initialIndex = 0});

  @override
  Widget build(BuildContext context) {
    if (initialIndex != 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (controller.currentIndex.value != initialIndex) {
          controller.changeTab(initialIndex);
        }
      });
    }

    return Obx(
      () => PopScope(
        canPop: controller.currentIndex.value == 0,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          if (controller.currentIndex.value != 0) {
            controller.changeTab(0);
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.scaffoldBackground,
          body: IndexedStack(
            index: controller.currentIndex.value,
            children: const [
              HomeView(isEmbedded: true),
              WorkoutsView(isEmbedded: true),
              NutritionView(isEmbedded: true),
              ProgressView(isEmbedded: true),
              ShopView(isEmbedded: true),
            ],
          ),
          bottomNavigationBar: FittoBottomNavigation(
            currentIndex: controller.currentIndex.value,
            onTap: controller.changeTab,
          ),
        ),
      ),
    );
  }
}
