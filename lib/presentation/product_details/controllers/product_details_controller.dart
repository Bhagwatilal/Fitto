import 'package:get/get.dart';
import '../../../core/routes/app_routes.dart';
import '../../../domain/entities/fitto_entities.dart';
import '../../../data/datasources/local/mock_data_source.dart';
import '../../cart/controllers/cart_controller.dart';

class ProductDetailsController extends GetxController {
  final product = Rx<ProductEntity>(MockDataSource.products.first);
  final selectedFlavor = 'Chocolate'.obs;
  final selectedSize = '1 kg'.obs;
  final quantity = 1.obs;
  final isFavorite = false.obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments is ProductEntity) {
      product.value = Get.arguments as ProductEntity;
    }
  }

  void selectFlavor(String flavor) {
    selectedFlavor.value = flavor;
  }

  void selectSize(String size) {
    selectedSize.value = size;
  }

  void incrementQty() {
    quantity.value++;
  }

  void decrementQty() {
    if (quantity.value > 1) {
      quantity.value--;
    }
  }

  void toggleFavorite() {
    isFavorite.value = !isFavorite.value;
  }

  void addToCart() {
    final qty = quantity.value;
    if (!Get.isRegistered<CartController>()) {
      Get.put(CartController(), permanent: true);
    }
    CartController.to.addToCart(
      product.value,
      flavor: selectedFlavor.value,
      size: selectedSize.value,
      qty: qty,
    );
  }

  void buyNow() {
    addToCart();
    Get.toNamed(AppRoutes.cart);
  }
}
