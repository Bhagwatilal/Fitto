import 'package:get/get.dart';

class MainController extends GetxController {
  static MainController get to => Get.find();

  final currentIndex = 0.obs;

  void changeTab(int index) {
    if (index >= 0 && index < 5) {
      currentIndex.value = index;
    }
  }
}
