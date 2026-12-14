import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/routes/app_routes.dart';
import '../../../data/datasources/local/mock_data_source.dart';

class AuthController extends GetxController {
  final isLoginTab = true.obs;

  // Login Controllers
  final emailController = TextEditingController(text: 'bhagwatilal.joshi@gmail.com');
  final passwordController = TextEditingController(text: '••••••••');
  final isPasswordHidden = true.obs;

  // Sign Up Controllers
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final phoneController = TextEditingController();
  final signUpEmailController = TextEditingController();
  final signUpPasswordController = TextEditingController();
  final isSignUpPasswordHidden = true.obs;

  final isLoading = false.obs;

  void toggleTab(bool isLogin) {
    isLoginTab.value = isLogin;
  }

  void togglePasswordVisibility() {
    isPasswordHidden.value = !isPasswordHidden.value;
  }

  void toggleSignUpPasswordVisibility() {
    isSignUpPasswordHidden.value = !isSignUpPasswordHidden.value;
  }

  void login() async {
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 600));
    isLoading.value = false;
    Get.offAllNamed(AppRoutes.home);
  }

  void signUp() async {
    isLoading.value = true;
    final fullName = '${firstNameController.text.trim()} ${lastNameController.text.trim()}'.trim();
    if (fullName.isNotEmpty) {
      MockDataSource.currentUser = MockDataSource.currentUser.copyWith(
        name: fullName,
        email: signUpEmailController.text.trim().isNotEmpty
            ? signUpEmailController.text.trim()
            : MockDataSource.currentUser.email,
      );
    }
    await Future.delayed(const Duration(milliseconds: 600));
    isLoading.value = false;
    Get.offAllNamed(AppRoutes.home);
  }

  void socialLogin(String provider) async {
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 400));
    isLoading.value = false;
    Get.offAllNamed(AppRoutes.home);
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    phoneController.dispose();
    signUpEmailController.dispose();
    signUpPasswordController.dispose();
    super.onClose();
  }
}
