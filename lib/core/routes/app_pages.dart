import 'package:get/get.dart';
import 'app_routes.dart';

import '../../presentation/splash/bindings/splash_binding.dart';
import '../../presentation/splash/views/splash_view.dart';

import '../../presentation/onboarding/bindings/onboarding_binding.dart';
import '../../presentation/onboarding/views/onboarding_view.dart';

import '../../presentation/personal_details/bindings/personal_details_binding.dart';
import '../../presentation/personal_details/views/personal_details_view.dart';

import '../../presentation/authentication/bindings/auth_binding.dart';
import '../../presentation/authentication/views/login_view.dart';
import '../../presentation/authentication/views/sign_up_view.dart';

import '../../presentation/main/bindings/main_binding.dart';
import '../../presentation/main/views/main_view.dart';

import '../../presentation/workout_details/bindings/workout_details_binding.dart';
import '../../presentation/workout_details/views/workout_details_view.dart';

import '../../presentation/exercise_details/bindings/exercise_details_binding.dart';
import '../../presentation/exercise_details/views/exercise_details_view.dart';

import '../../presentation/active_workout/bindings/active_workout_binding.dart';
import '../../presentation/active_workout/views/active_workout_view.dart';

import '../../presentation/workout_completed/bindings/workout_completed_binding.dart';
import '../../presentation/workout_completed/views/workout_completed_view.dart';

import '../../presentation/nutrition/bindings/nutrition_binding.dart';
import '../../presentation/nutrition/views/meal_log_view.dart';
import '../../presentation/nutrition/views/recommended_meals_view.dart';
import '../../presentation/nutrition/views/nutrition_insights_view.dart';

import '../../presentation/meal_details/bindings/meal_details_binding.dart';
import '../../presentation/meal_details/views/meal_details_view.dart';

import '../../presentation/activity/bindings/activity_binding.dart';
import '../../presentation/activity/views/activity_view.dart';

import '../../presentation/activity_history/bindings/activity_history_binding.dart';
import '../../presentation/activity_history/views/activity_history_view.dart';

import '../../presentation/product_details/bindings/product_details_binding.dart';
import '../../presentation/product_details/views/product_details_view.dart';

import '../../presentation/cart/bindings/cart_binding.dart';
import '../../presentation/cart/views/cart_view.dart';

import '../../presentation/profile/bindings/profile_binding.dart';
import '../../presentation/profile/views/profile_view.dart';

import '../../presentation/settings/bindings/settings_binding.dart';
import '../../presentation/settings/views/settings_view.dart';

import '../../presentation/notifications/bindings/notifications_binding.dart';
import '../../presentation/notifications/views/notifications_view.dart';

import '../../presentation/avatar/bindings/avatar_binding.dart';
import '../../presentation/avatar/screens/avatar_screen.dart';
import '../../presentation/avatar/screens/fitto_locker_screen.dart';

class AppPages {
  AppPages._();

  static const initial = AppRoutes.splash;

  static final routes = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingView(),
      binding: OnboardingBinding(),
    ),
    GetPage(
      name: AppRoutes.personalDetails,
      page: () => const PersonalDetailsView(),
      binding: PersonalDetailsBinding(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.signUp,
      page: () => const SignUpView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const MainView(initialIndex: 0),
      binding: MainBinding(),
    ),
    GetPage(
      name: AppRoutes.workouts,
      page: () => const MainView(initialIndex: 1),
      binding: MainBinding(),
    ),
    GetPage(
      name: AppRoutes.workoutDetails,
      page: () => const WorkoutDetailsView(),
      binding: WorkoutDetailsBinding(),
    ),
    GetPage(
      name: AppRoutes.exerciseDetails,
      page: () => const ExerciseDetailsView(),
      binding: ExerciseDetailsBinding(),
    ),
    GetPage(
      name: AppRoutes.activeWorkout,
      page: () => const ActiveWorkoutView(),
      binding: ActiveWorkoutBinding(),
    ),
    GetPage(
      name: AppRoutes.workoutCompleted,
      page: () => const WorkoutCompletedView(),
      binding: WorkoutCompletedBinding(),
    ),
    GetPage(
      name: AppRoutes.nutrition,
      page: () => const MainView(initialIndex: 2),
      binding: MainBinding(),
    ),
    GetPage(
      name: AppRoutes.mealLog,
      page: () => const MealLogView(),
      binding: NutritionBinding(),
    ),
    GetPage(
      name: AppRoutes.recommendedMeals,
      page: () => const RecommendedMealsView(),
      binding: NutritionBinding(),
    ),
    GetPage(
      name: AppRoutes.nutritionInsights,
      page: () => const NutritionInsightsView(),
      binding: NutritionBinding(),
    ),
    GetPage(
      name: AppRoutes.mealDetails,
      page: () => const MealDetailsView(),
      binding: MealDetailsBinding(),
    ),
    GetPage(
      name: AppRoutes.activity,
      page: () => const ActivityView(),
      binding: ActivityBinding(),
    ),
    GetPage(
      name: AppRoutes.activityHistory,
      page: () => const ActivityHistoryView(),
      binding: ActivityHistoryBinding(),
    ),
    GetPage(
      name: AppRoutes.progress,
      page: () => const MainView(initialIndex: 3),
      binding: MainBinding(),
    ),
    GetPage(
      name: AppRoutes.shop,
      page: () => const MainView(initialIndex: 4),
      binding: MainBinding(),
    ),
    GetPage(
      name: AppRoutes.productDetails,
      page: () => const ProductDetailsView(),
      binding: ProductDetailsBinding(),
    ),
    GetPage(
      name: AppRoutes.cart,
      page: () => const CartView(),
      binding: CartBinding(),
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfileView(),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsView(),
      binding: SettingsBinding(),
    ),
    GetPage(
      name: AppRoutes.notifications,
      page: () => const NotificationsView(),
      binding: NotificationsBinding(),
    ),
    GetPage(
      name: AppRoutes.avatar,
      page: () => const AvatarScreen(),
      binding: AvatarBinding(),
    ),
    GetPage(
      name: AppRoutes.fittoLocker,
      page: () => const FittoLockerScreen(),
      binding: AvatarBinding(),
    ),
  ];
}
