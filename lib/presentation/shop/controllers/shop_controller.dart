import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/routes/app_routes.dart';
import '../../../domain/entities/fitto_entities.dart';
import '../../../domain/usecases/fitto_usecases.dart';
import '../../cart/controllers/cart_controller.dart';

class ShopBannerItem {
  final String imagePath;
  final String targetCategory;
  final String altTitle;

  const ShopBannerItem({
    required this.imagePath,
    required this.targetCategory,
    this.altTitle = '',
  });
}

class ShopController extends GetxController {
  final GetShopDataUseCase getShopDataUseCase;
  ShopController(this.getShopDataUseCase);

  final selectedCategory = 'Supplements'.obs;
  final cartCount = 3.obs;
  final allProducts = <ProductEntity>[].obs;
  final currentCategoryProducts = <ProductEntity>[].obs;
  final bestsellers = <ProductEntity>[].obs;
  final snacks = <ProductEntity>[].obs;
  final searchQuery = ''.obs;

  final currentBannerIndex = 0.obs;
  late final PageController bannerPageController;

  final categories = [
    {'name': 'Supplements', 'icon': 'jar'},
    {'name': 'Healthy Food', 'icon': 'bowl'},
    {'name': 'Snacks', 'icon': 'leaf'},
    {'name': 'Fitness Gear', 'icon': 'dumbbell'},
    {'name': 'Accessories', 'icon': 'bottle'},
    {'name': 'Offers', 'icon': 'percent'},
  ];

  final List<ShopBannerItem> banners = const [
    ShopBannerItem(
      imagePath: AppAssets.shopBanner,
      targetCategory: 'Supplements',
      altTitle: 'Fuel Your Goals',
    ),
    ShopBannerItem(
      imagePath: AppAssets.bannerFuelRecover,
      targetCategory: 'Supplements',
      altTitle: 'Fuel Recover Grow',
    ),
    ShopBannerItem(
      imagePath: AppAssets.bannerHealthyFood,
      targetCategory: 'Healthy Food',
      altTitle: 'Fuel Your Fitness',
    ),
    ShopBannerItem(
      imagePath: AppAssets.bannerGearFitness,
      targetCategory: 'Fitness Gear',
      altTitle: 'Level Up Your Gear',
    ),
  ];

  @override
  void onInit() {
    super.onInit();
    bannerPageController = PageController();
    _syncCartCount();
    if (Get.isRegistered<CartController>()) {
      ever(CartController.to.cartItems, (_) {
        cartCount.value = CartController.to.totalItemCount;
      });
    }
    loadProducts();
  }

  @override
  void onClose() {
    bannerPageController.dispose();
    super.onClose();
  }

  void _syncCartCount() {
    if (Get.isRegistered<CartController>()) {
      cartCount.value = CartController.to.totalItemCount;
    } else {
      Get.put(CartController(), permanent: true);
      cartCount.value = CartController.to.totalItemCount;
    }
  }

  void loadProducts() async {
    try {
      final all = await getShopDataUseCase.execute();
      allProducts.value = all;
      bestsellers.value = all.where((p) => p.isBestseller).toList();
      snacks.value = all.where((p) => p.category == 'Snacks').toList();
      _filterForCategory(selectedCategory.value);
    } catch (_) {}
  }

  void selectCategory(String cat) {
    selectedCategory.value = cat;
    _filterForCategory(cat);
  }

  void _filterForCategory(String cat) {
    if (allProducts.isEmpty) return;
    final filtered = allProducts
        .where((p) => p.category.toLowerCase() == cat.toLowerCase())
        .toList();
    currentCategoryProducts.value = filtered.isNotEmpty ? filtered : allProducts;
  }

  void onBannerPageChanged(int index) {
    currentBannerIndex.value = index;
  }

  void onBannerTap(ShopBannerItem banner) {
    selectCategory(banner.targetCategory);
  }

  void openProductDetails(ProductEntity product) {
    Get.toNamed(AppRoutes.productDetails, arguments: product);
  }

  void openCart() {
    Get.toNamed(AppRoutes.cart);
  }

  void addToCart(ProductEntity product) {
    if (!Get.isRegistered<CartController>()) {
      Get.put(CartController(), permanent: true);
    }
    CartController.to.addToCart(product);
    cartCount.value = CartController.to.totalItemCount;
  }

  void onSearchChanged(String query) {
    searchQuery.value = query.trim().toLowerCase();
  }

  List<ProductEntity> get filteredProducts {
    if (searchQuery.value.isEmpty) {
      return currentCategoryProducts;
    }
    return allProducts.where((p) {
      final query = searchQuery.value;
      return p.title.toLowerCase().contains(query) ||
          p.subtitle.toLowerCase().contains(query) ||
          p.category.toLowerCase().contains(query);
    }).toList();
  }
}
