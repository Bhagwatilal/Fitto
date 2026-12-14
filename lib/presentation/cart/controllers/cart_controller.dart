import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/routes/app_routes.dart';
import '../../../data/datasources/local/mock_data_source.dart';
import '../../../domain/entities/fitto_entities.dart';
import '../../shop/controllers/shop_controller.dart';

class CartController extends GetxController {
  static CartController get to => Get.find<CartController>();

  final cartItems = <CartItemEntity>[].obs;
  final promoCode = 'FITTO20'.obs;
  final isPromoApplied = true.obs;
  final promoDiscount = 200.0.obs;

  @override
  void onInit() {
    super.onInit();
    _initDefaultItems();
  }

  void _initDefaultItems() {
    // Populate with 3 initial items to match initial badge '3'
    if (MockDataSource.products.length >= 5) {
      cartItems.addAll([
        CartItemEntity(
          id: 'cart_1',
          product: MockDataSource.products[0], // Fitto Whey Protein
          flavor: 'Chocolate',
          size: '1 kg',
          quantity: 1,
        ),
        CartItemEntity(
          id: 'cart_2',
          product: MockDataSource.products[1], // Fitto Creatine
          flavor: 'Unflavored',
          size: '300g',
          quantity: 1,
        ),
        CartItemEntity(
          id: 'cart_3',
          product: MockDataSource.products[4], // Protein Bars
          flavor: 'Choco Crunch',
          size: 'Pack of 6',
          quantity: 1,
        ),
      ]);
    }
  }

  int get totalItemCount => cartItems.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);

  double get deliveryFee => (subtotal > 999 || subtotal == 0) ? 0.0 : 49.0;

  double get totalSavings => (isPromoApplied.value ? promoDiscount.value : 0.0);

  double get grandTotal {
    if (subtotal == 0) return 0.0;
    final total = subtotal - totalSavings + deliveryFee;
    return total < 0 ? 0 : total;
  }

  void addToCart(
    ProductEntity product, {
    String flavor = 'Standard',
    String size = 'Standard',
    int qty = 1,
  }) {
    final existingIndex = cartItems.indexWhere(
      (item) => item.product.id == product.id && item.flavor == flavor && item.size == size,
    );

    if (existingIndex != -1) {
      cartItems[existingIndex].quantity += qty;
      cartItems.refresh();
    } else {
      cartItems.add(
        CartItemEntity(
          id: 'cart_${DateTime.now().millisecondsSinceEpoch}',
          product: product,
          flavor: flavor,
          size: size,
          quantity: qty,
        ),
      );
    }

    _syncShopBadge();

    Get.snackbar(
      'Added to Cart! 🛒',
      '${product.title} has been added to your cart.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.darkCharcoal,
      colorText: AppColors.white,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
      mainButton: TextButton(
        onPressed: () => Get.toNamed(AppRoutes.cart),
        style: TextButton.styleFrom(
          backgroundColor: AppColors.primaryMint,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        ),
        child: const Text(
          'VIEW CART',
          style: TextStyle(
            color: AppColors.black,
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  void incrementItem(CartItemEntity item) {
    item.quantity++;
    cartItems.refresh();
    _syncShopBadge();
  }

  void decrementItem(CartItemEntity item) {
    if (item.quantity > 1) {
      item.quantity--;
      cartItems.refresh();
      _syncShopBadge();
    } else {
      removeItem(item);
    }
  }

  void removeItem(CartItemEntity item) {
    cartItems.remove(item);
    _syncShopBadge();
    Get.snackbar(
      'Item Removed',
      '${item.product.title} removed from cart.',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  void applyPromo(String code) {
    if (code.trim().toUpperCase() == 'FITTO20' || code.trim().toUpperCase() == 'FITTO30') {
      isPromoApplied.value = true;
      promoCode.value = code.trim().toUpperCase();
      promoDiscount.value = promoCode.value == 'FITTO30' ? 300.0 : 200.0;
      Get.snackbar(
        'Promo Applied! 🎉',
        'Coupon ${promoCode.value} applied successfully! You saved ₹${promoDiscount.value.toInt()}.',
        backgroundColor: AppColors.primaryMintLight,
        colorText: AppColors.primaryMintDark,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } else {
      Get.snackbar(
        'Invalid Promo Code',
        'Try code FITTO20 or FITTO30 for extra discount!',
        backgroundColor: AppColors.peachLight,
        colorText: AppColors.peach,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    }
  }

  void removePromo() {
    isPromoApplied.value = false;
  }

  void clearCart() {
    cartItems.clear();
    _syncShopBadge();
  }

  void _syncShopBadge() {
    if (Get.isRegistered<ShopController>()) {
      Get.find<ShopController>().cartCount.value = totalItemCount;
    }
  }
}
