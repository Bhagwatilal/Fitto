import 'package:get/get.dart';
import '../../../core/routes/app_routes.dart';
import '../../../domain/entities/fitto_entities.dart';
import '../../../domain/usecases/fitto_usecases.dart';

class ActivityController extends GetxController {
  final GetActivityDataUseCase getActivityDataUseCase;
  ActivityController(this.getActivityDataUseCase);

  final selectedDay = 27.obs;
  final chartMetric = 'Calories'.obs;
  final activities = <ActivityItemEntity>[].obs;

  final weekDays = [
    {'name': 'Mon', 'day': 22},
    {'name': 'Tue', 'day': 23},
    {'name': 'Wed', 'day': 24},
    {'name': 'Thu', 'day': 25},
    {'name': 'Fri', 'day': 26},
    {'name': 'Sat', 'day': 27},
    {'name': 'Sun', 'day': 28},
  ];

  @override
  void onInit() {
    super.onInit();
    loadActivityData();
  }

  void loadActivityData() async {
    try {
      final list = await getActivityDataUseCase.getTimeline(DateTime.now());
      activities.value = list;
    } catch (_) {}
  }

  void selectDay(int day) {
    selectedDay.value = day;
  }

  void selectChartMetric(String metric) {
    chartMetric.value = metric;
  }

  void openHistory() {
    Get.toNamed(AppRoutes.activityHistory);
  }
}
