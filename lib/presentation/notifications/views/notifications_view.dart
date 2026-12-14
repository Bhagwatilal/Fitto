import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/widgets/fitto_secondary_button.dart';
import '../../../domain/entities/notification_entity.dart';
import '../controllers/notifications_controller.dart';

class NotificationsView extends GetView<NotificationsController> {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),

            // Top Header Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingScreen),
              child: Row(
                children: [
                  FittoIconButton(
                    size: 40,
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      size: 20,
                      color: AppColors.textPrimary,
                    ),
                    onPressed: () => Get.back(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Notifications',
                              style: GoogleFonts.outfit(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Obx(() {
                              final count = controller.unreadCount;
                              if (count == 0) return const SizedBox.shrink();
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryMint,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '$count New',
                                  style: GoogleFonts.outfit(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.black,
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                        Text(
                          'Stay updated with your daily fitness progress',
                          style: GoogleFonts.outfit(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Obx(() {
                    final hasUnread = controller.unreadCount > 0;
                    if (!hasUnread) return const SizedBox.shrink();
                    return Tooltip(
                      message: 'Mark all as read',
                      child: FittoIconButton(
                        size: 38,
                        icon: const Icon(
                          Icons.done_all_rounded,
                          size: 19,
                          color: AppColors.primaryMintDark,
                        ),
                        onPressed: controller.markAllAsRead,
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Filter Chips Bar
            SizedBox(
              height: 38,
              child: Obx(
                () => ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingScreen),
                  children: [
                    _buildFilterChip('All', NotificationCategory.all),
                    const SizedBox(width: 8),
                    _buildFilterChip('Workouts', NotificationCategory.workout),
                    const SizedBox(width: 8),
                    _buildFilterChip('Nutrition', NotificationCategory.nutrition),
                    const SizedBox(width: 8),
                    _buildFilterChip('Shop', NotificationCategory.shop),
                    const SizedBox(width: 8),
                    _buildFilterChip('System', NotificationCategory.system),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Main Notification List
            Expanded(
              child: Obx(() {
                final list = controller.filteredList;
                if (list.isEmpty) {
                  return _buildEmptyState();
                }

                // Group items by sections
                final sections = <String, List<NotificationEntity>>{};
                for (final item in list) {
                  sections.putIfAbsent(item.section, () => []).add(item);
                }

                return ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.paddingScreen,
                    vertical: 6,
                  ),
                  itemCount: sections.length,
                  itemBuilder: (context, sectionIdx) {
                    final sectionTitle = sections.keys.elementAt(sectionIdx);
                    final sectionItems = sections[sectionTitle]!;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 8, bottom: 8, left: 4),
                          child: Text(
                            sectionTitle,
                            style: GoogleFonts.outfit(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                        ...sectionItems.map((item) => _buildNotificationCard(item)),
                        const SizedBox(height: 6),
                      ],
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, NotificationCategory category) {
    final isSelected = controller.selectedCategory.value == category;
    return GestureDetector(
      onTap: () => controller.selectCategory(category),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryMint : AppColors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected ? AppColors.softCardShadow : null,
          border: isSelected ? null : Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              color: isSelected ? AppColors.black : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationCard(NotificationEntity item) {
    final (icon, bgCol, iconCol) = _getCategoryStyle(item);

    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => controller.deleteNotification(item.id),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFFEE2E2),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: Color(0xFFDC2626),
          size: 22,
        ),
      ),
      child: GestureDetector(
        onTap: () => controller.onNotificationTap(item),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: AppColors.softCardShadow,
            border: item.isRead
                ? null
                : Border.all(
                    color: AppColors.primaryMint.withValues(alpha: 0.5),
                    width: 1.2,
                  ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category Icon Container
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: bgCol,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: iconCol, size: 22),
              ),
              const SizedBox(width: 12),

              // Title, Message & Timestamp
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: GoogleFonts.outfit(
                              fontSize: 13,
                              fontWeight: item.isRead ? FontWeight.w600 : FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (!item.isRead) ...[
                          const SizedBox(width: 6),
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: AppColors.coral,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.message,
                      style: GoogleFonts.outfit(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          item.timeAgo,
                          style: GoogleFonts.outfit(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF9CA3AF),
                          ),
                        ),
                        if (item.route != null)
                          Row(
                            children: [
                              Text(
                                'View',
                                style: GoogleFonts.outfit(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryMintDark,
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                size: 14,
                                color: AppColors.primaryMintDark,
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  (IconData, Color, Color) _getCategoryStyle(NotificationEntity item) {
    if (item.title.contains('Water')) {
      return (
        Icons.water_drop_rounded,
        const Color(0xFFE0F2FE),
        const Color(0xFF0284C7),
      );
    }
    if (item.title.contains('Streak')) {
      return (
        Icons.local_fire_department_rounded,
        const Color(0xFFFEF3C7),
        const Color(0xFFD97706),
      );
    }
    switch (item.category) {
      case NotificationCategory.workout:
        return (
          Icons.fitness_center_rounded,
          const Color(0xFFE6FBF2),
          AppColors.primaryMintDark,
        );
      case NotificationCategory.nutrition:
        return (
          Icons.restaurant_rounded,
          const Color(0xFFFFECE5),
          AppColors.coral,
        );
      case NotificationCategory.shop:
        return (
          Icons.shopping_bag_outlined,
          const Color(0xFFF3E8FF),
          const Color(0xFF8B5CF6),
        );
      case NotificationCategory.system:
        return (
          Icons.insights_rounded,
          const Color(0xFFEEF2FF),
          const Color(0xFF6366F1),
        );
      case NotificationCategory.all:
        return (
          Icons.notifications_active_rounded,
          const Color(0xFFE6FBF2),
          AppColors.primaryMintDark,
        );
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: AppColors.primaryMint.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_off_outlined,
              size: 36,
              color: AppColors.primaryMintDark,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'All Caught Up!',
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'No notifications to show in this category.',
            style: GoogleFonts.outfit(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
