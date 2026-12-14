import 'package:get/get.dart';
import '../../../core/routes/app_routes.dart';
import '../../../domain/entities/notification_entity.dart';

class NotificationsController extends GetxController {
  final selectedCategory = NotificationCategory.all.obs;

  final RxList<NotificationEntity> notifications = <NotificationEntity>[
    const NotificationEntity(
      id: 'notif_1',
      title: 'Time for Morning Workout! 💪',
      message: 'Your Upper Body Power session is waiting. Crush your daily goal today!',
      timeAgo: '15m ago',
      section: 'Today',
      category: NotificationCategory.workout,
      isRead: false,
      route: AppRoutes.workoutDetails,
    ),
    const NotificationEntity(
      id: 'notif_2',
      title: 'Water Intake Reminder 💧',
      message: "You've logged 1,200ml so far. Drink 1 more glass to hit 50% of your hydration target.",
      timeAgo: '1h ago',
      section: 'Today',
      category: NotificationCategory.nutrition,
      isRead: false,
      route: AppRoutes.activity,
    ),
    const NotificationEntity(
      id: 'notif_3',
      title: '🔥 5-Day Streak Achieved!',
      message: 'Incredible dedication! You earned the Consistency Master badge.',
      timeAgo: '3h ago',
      section: 'Today',
      category: NotificationCategory.workout,
      isRead: false,
      route: AppRoutes.progress,
    ),
    const NotificationEntity(
      id: 'notif_4',
      title: 'Flash Sale: 20% Off Whey Protein ⚡',
      message: 'Fitto Gold Standard 100% Whey is on special offer for the next 24 hours.',
      timeAgo: 'Yesterday',
      section: 'Yesterday',
      category: NotificationCategory.shop,
      isRead: true,
      route: AppRoutes.shop,
    ),
    const NotificationEntity(
      id: 'notif_5',
      title: 'Dinner Macro Balance 🥗',
      message: "You have 35g of protein remaining to meet your 100g target for today.",
      timeAgo: 'Yesterday',
      section: 'Yesterday',
      category: NotificationCategory.nutrition,
      isRead: true,
      route: AppRoutes.mealLog,
    ),
    const NotificationEntity(
      id: 'notif_6',
      title: 'Weekly Progress Report Ready 📊',
      message: 'You burned 3,420 kcal and completed 4 workouts this past week. Tap to see insights.',
      timeAgo: '3d ago',
      section: 'Earlier',
      category: NotificationCategory.system,
      isRead: true,
      route: AppRoutes.progress,
    ),
    const NotificationEntity(
      id: 'notif_7',
      title: 'New Fitness Gear In Stock 🎒',
      message: 'Fitto Pro Duffel Bag and Neoprene Lifting Straps are back in store.',
      timeAgo: '4d ago',
      section: 'Earlier',
      category: NotificationCategory.shop,
      isRead: true,
      route: AppRoutes.shop,
    ),
  ].obs;

  List<NotificationEntity> get filteredList {
    if (selectedCategory.value == NotificationCategory.all) {
      return notifications;
    }
    return notifications
        .where((n) => n.category == selectedCategory.value)
        .toList();
  }

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  void selectCategory(NotificationCategory category) {
    selectedCategory.value = category;
  }

  void markAllAsRead() {
    for (int i = 0; i < notifications.length; i++) {
      if (!notifications[i].isRead) {
        notifications[i] = notifications[i].copyWith(isRead: true);
      }
    }
  }

  void toggleRead(String id) {
    final index = notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      final current = notifications[index];
      notifications[index] = current.copyWith(isRead: !current.isRead);
    }
  }

  void deleteNotification(String id) {
    notifications.removeWhere((n) => n.id == id);
  }

  void clearAll() {
    notifications.clear();
  }

  void onNotificationTap(NotificationEntity item) {
    // Mark as read
    final index = notifications.indexWhere((n) => n.id == item.id);
    if (index != -1 && !notifications[index].isRead) {
      notifications[index] = notifications[index].copyWith(isRead: true);
    }

    // Navigate if route is specified
    if (item.route != null && item.route!.isNotEmpty) {
      Get.toNamed(item.route!, arguments: item.arguments);
    }
  }
}
