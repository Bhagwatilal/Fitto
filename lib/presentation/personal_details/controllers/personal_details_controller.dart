import 'package:get/get.dart';
import '../../../core/routes/app_routes.dart';
import '../../../data/datasources/local/mock_data_source.dart';

class PersonalDetailsController extends GetxController {
  final selectedGender = 'Male'.obs;
  final age = 24.obs;
  final heightCm = 175.obs;
  final weightKg = 65.obs;
  final activityLevel = 'Moderate'.obs;
  final fitnessExperience = 'Beginner'.obs;

  final ageOptions = List.generate(60, (index) => index + 16);
  final heightOptions = List.generate(80, (index) => index + 140);
  final weightOptions = List.generate(100, (index) => index + 40);
  final activityLevels = ['Sedentary', 'Light', 'Moderate', 'Very Active'];
  final experiences = ['Beginner', 'Intermediate', 'Advanced'];

  void setGender(String gender) {
    selectedGender.value = gender;
  }

  void setExperience(String exp) {
    fitnessExperience.value = exp;
  }

  void onNext() {
    MockDataSource.currentUser = MockDataSource.currentUser.copyWith(
      gender: selectedGender.value,
      age: age.value,
      heightCm: heightCm.value,
      weightKg: weightKg.value,
      activityLevel: activityLevel.value,
      fitnessExperience: fitnessExperience.value,
    );
    Get.toNamed(AppRoutes.signUp);
  }
}
