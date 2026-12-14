enum NotificationCategory {
  all,
  workout,
  nutrition,
  shop,
  system,
}

class NotificationEntity {
  final String id;
  final String title;
  final String message;
  final String timeAgo;
  final String section; // 'Today', 'Yesterday', 'Earlier'
  final NotificationCategory category;
  final bool isRead;
  final String? route;
  final dynamic arguments;

  const NotificationEntity({
    required this.id,
    required this.title,
    required this.message,
    required this.timeAgo,
    required this.section,
    required this.category,
    this.isRead = false,
    this.route,
    this.arguments,
  });

  NotificationEntity copyWith({
    String? id,
    String? title,
    String? message,
    String? timeAgo,
    String? section,
    NotificationCategory? category,
    bool? isRead,
    String? route,
    dynamic arguments,
  }) {
    return NotificationEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      timeAgo: timeAgo ?? this.timeAgo,
      section: section ?? this.section,
      category: category ?? this.category,
      isRead: isRead ?? this.isRead,
      route: route ?? this.route,
      arguments: arguments ?? this.arguments,
    );
  }
}
