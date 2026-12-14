import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/fitto_bottom_navigation.dart';
import '../../../core/widgets/fitto_section_header.dart';
import '../../../domain/entities/fitto_entities.dart';
import '../../../core/widgets/fitto_app_bar.dart';
import '../../cart/controllers/cart_controller.dart';
import '../controllers/shop_controller.dart';

class ShopView extends GetView<ShopController> {
  final bool isEmbedded;
  const ShopView({super.key, this.isEmbedded = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      bottomNavigationBar: isEmbedded
          ? null
          : const FittoBottomNavigation(currentIndex: 4),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingScreen,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),

              // Top Bar: Fitto Logo, Cart Badge, Avatar with Elevation
              FittoAppBar.shopHeader(
                onCartTap: controller.openCart,
                onProfileTap: () => Get.toNamed(AppRoutes.profile),
                cartBadge: Obx(() {
                  final count = Get.isRegistered<CartController>()
                      ? CartController.to.totalItemCount
                      : controller.cartCount.value;
                  if (count <= 0) return const SizedBox.shrink();
                  return Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppColors.coral,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$count',
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 12),

              // Search Bar
              Container(
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.inputBackground,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search_rounded,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        onChanged: controller.onSearchChanged,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: 'Search supplements, snacks, gear...',
                          hintStyle: GoogleFonts.outfit(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Categories Selector Row
              SizedBox(
                height: 72,
                child: Obx(
                  () => ListView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    children: controller.categories.map((cat) {
                      final name = cat['name']!;
                      final isSelected =
                          controller.selectedCategory.value == name;
                      return GestureDetector(
                        onTap: () => controller.selectCategory(name),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 90,
                          margin: const EdgeInsets.only(right: 10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primaryMintLight
                                : AppColors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primaryMint
                                  : Colors.transparent,
                              width: 1.5,
                            ),
                            boxShadow: AppColors.softCardShadow,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _getCategoryIcon(cat['icon']!, isSelected),
                              const SizedBox(height: 4),
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.outfit(
                                  fontSize: 11,
                                  fontWeight: isSelected
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? AppColors.primaryMintDark
                                      : AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Hero Promotional Banner Carousel Slider
              _buildHeroBannerSlider(),
              const SizedBox(height: 18),

              // Reactive Category Content
              Obx(() => _buildDynamicContent()),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroBannerSlider() {
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 700 / 260,
          child: PageView.builder(
            controller: controller.bannerPageController,
            itemCount: controller.banners.length,
            onPageChanged: controller.onBannerPageChanged,
            physics: const BouncingScrollPhysics(),
            itemBuilder: (context, index) {
              final banner = controller.banners[index];
              return _buildBannerCard(banner);
            },
          ),
        ),
        const SizedBox(height: 10),
        // Dots Indicator
        Obx(
          () => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(controller.banners.length, (index) {
              final isSelected = controller.currentBannerIndex.value == index;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: isSelected ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primaryMint : AppColors.divider,
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildBannerCard(ShopBannerItem banner) {
    return GestureDetector(
      onTap: () => controller.onBannerTap(banner),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          boxShadow: AppColors.softCardShadow,
          image: DecorationImage(
            image: AssetImage(banner.imagePath),
            fit: BoxFit.fill,
          ),
        ),
      ),
    );
  }

  Widget _buildDynamicContent() {
    // If user is searching
    if (controller.searchQuery.value.isNotEmpty) {
      final results = controller.filteredProducts;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittoSectionHeader(
            title: 'Search Results (${results.length})',
            actionText: 'Clear',
            onActionTap: () => controller.onSearchChanged(''),
          ),
          const SizedBox(height: 12),
          if (results.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'No products found matching "${controller.searchQuery.value}"',
                  style: GoogleFonts.outfit(color: AppColors.textSecondary),
                ),
              ),
            )
          else
            _buildProductsGrid(results),
        ],
      );
    }

    // Default view for Supplements (Featured Best Sellers + Healthy Snacks)
    if (controller.selectedCategory.value == 'Supplements') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittoSectionHeader(
            title: 'Best Sellers',
            actionText: 'See All',
            onActionTap: () => controller.selectCategory('Supplements'),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 255,
            child: ListView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              children: controller.bestsellers.map((prod) {
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: _buildProductCard(prod),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 18),

          FittoSectionHeader(
            title: 'Supplements & Protein',
            actionText: '${controller.currentCategoryProducts.length} items',
            onActionTap: () {},
          ),
          const SizedBox(height: 8),
          _buildProductsGrid(controller.currentCategoryProducts),
          const SizedBox(height: 18),

          FittoSectionHeader(
            title: 'Healthy Snacks',
            actionText: 'See All',
            onActionTap: () => controller.selectCategory('Snacks'),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 240,
            child: ListView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              children: controller.snacks.map((snack) {
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: _buildSnackCard(snack),
                );
              }).toList(),
            ),
          ),
        ],
      );
    }

    // Category Selected (Healthy Food, Snacks, Fitness Gear, Accessories, Offers)
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittoSectionHeader(
          title: controller.selectedCategory.value,
          actionText: '${controller.currentCategoryProducts.length} items',
          onActionTap: () {},
        ),
        const SizedBox(height: 12),
        _buildProductsGrid(controller.currentCategoryProducts),
      ],
    );
  }

  Widget _buildProductsGrid(List<ProductEntity> list) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.64,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: list.length,
      itemBuilder: (context, index) {
        return _buildGridProductCard(list[index]);
      },
    );
  }

  Widget _buildGridProductCard(ProductEntity prod) {
    return GestureDetector(
      onTap: () => controller.openProductDetails(prod),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: AppColors.softCardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    height: 110,
                    width: double.infinity,
                    color: Colors.transparent,
                    padding: const EdgeInsets.all(6),
                    child: Image.asset(
                      prod.imagePath,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.fitness_center_rounded, size: 40),
                    ),
                  ),
                ),
                if (prod.isBestseller)
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.coral,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Bestseller',
                        style: GoogleFonts.outfit(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                      boxShadow: AppColors.softCardShadow,
                    ),
                    child: const Icon(
                      Icons.favorite_border_rounded,
                      size: 15,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              prod.title,
              style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              prod.subtitle,
              style: GoogleFonts.outfit(
                fontSize: 10,
                color: AppColors.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(
                  Icons.star_rounded,
                  size: 12,
                  color: Color(0xFFF59E0B),
                ),
                const SizedBox(width: 3),
                Text(
                  '${prod.rating} (${prod.reviewsCount})',
                  style: GoogleFonts.outfit(
                    fontSize: 9,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Row(
              children: [
                Text(
                  '₹${prod.price.toInt()}',
                  style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (prod.originalPrice != null) ...[
                  const SizedBox(width: 5),
                  Text(
                    '₹${prod.originalPrice!.toInt()}',
                    style: GoogleFonts.outfit(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 6),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => controller.addToCart(prod),
                borderRadius: BorderRadius.circular(12),
                child: Ink(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: AppColors.primaryMint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.shopping_cart_outlined,
                        size: 13,
                        color: AppColors.black,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Add to Cart',
                        style: GoogleFonts.outfit(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _getCategoryIcon(String iconType, bool isSelected) {
    final color = isSelected
        ? AppColors.primaryMintDark
        : AppColors.textPrimary;
    switch (iconType) {
      case 'jar':
        return Icon(Icons.sanitizer_outlined, color: color, size: 22);
      case 'bowl':
        return Icon(Icons.ramen_dining_outlined, color: color, size: 22);
      case 'leaf':
        return Icon(Icons.eco_outlined, color: color, size: 22);
      case 'dumbbell':
        return Icon(Icons.fitness_center_rounded, color: color, size: 22);
      case 'bottle':
        return Icon(Icons.sports_bar_outlined, color: color, size: 22);
      default:
        return Icon(Icons.percent_rounded, color: color, size: 22);
    }
  }

  Widget _buildProductCard(ProductEntity prod) {
    return GestureDetector(
      onTap: () => controller.openProductDetails(prod),
      child: Container(
        width: 175,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: AppColors.softCardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Stack
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    height: 110,
                    width: double.infinity,
                    color: Colors.transparent,
                    padding: const EdgeInsets.all(6),
                    child: Image.asset(
                      prod.imagePath,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.fitness_center_rounded, size: 40),
                    ),
                  ),
                ),
                if (prod.isBestseller)
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.coral,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Bestseller',
                        style: GoogleFonts.outfit(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                      boxShadow: AppColors.softCardShadow,
                    ),
                    child: const Icon(
                      Icons.favorite_border_rounded,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            Text(
              prod.title,
              style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              prod.subtitle,
              style: GoogleFonts.outfit(
                fontSize: 10,
                color: AppColors.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),

            // Rating
            Row(
              children: [
                ...List.generate(
                  5,
                  (index) => const Icon(
                    Icons.star_rounded,
                    size: 12,
                    color: Color(0xFFF59E0B),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '${prod.rating} (${(prod.reviewsCount / 1000).toStringAsFixed(1)}K)',
                  style: GoogleFonts.outfit(
                    fontSize: 9,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const Spacer(),

            // Price & Add to Cart
            Row(
              children: [
                Text(
                  '₹${prod.price.toInt()} ',
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (prod.originalPrice != null)
                  Text(
                    '₹${prod.originalPrice!.toInt()}',
                    style: GoogleFonts.outfit(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => controller.addToCart(prod),
                borderRadius: BorderRadius.circular(14),
                child: Ink(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: AppColors.primaryMint,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.shopping_cart_outlined,
                        size: 14,
                        color: AppColors.black,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Add to Cart',
                        style: GoogleFonts.outfit(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSnackCard(ProductEntity snack) {
    return GestureDetector(
      onTap: () => controller.openProductDetails(snack),
      child: Container(
        width: 155,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppColors.softCardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    height: 95,
                    width: double.infinity,
                    color: Colors.transparent,
                    padding: const EdgeInsets.all(4),
                    child: Image.asset(
                      snack.imagePath,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.fitness_center_rounded, size: 30),
                    ),
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                      boxShadow: AppColors.softCardShadow,
                    ),
                    child: const Icon(
                      Icons.favorite_border_rounded,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              snack.title,
              style: GoogleFonts.outfit(
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              snack.subtitle,
              style: GoogleFonts.outfit(
                fontSize: 9,
                color: AppColors.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 3),
            Row(
              children: [
                ...List.generate(
                  5,
                  (_) => const Icon(
                    Icons.star_rounded,
                    size: 10,
                    color: Color(0xFFF59E0B),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '${snack.rating} (${snack.reviewsCount})',
                  style: GoogleFonts.outfit(
                    fontSize: 8,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              '₹${snack.price.toInt()}',
              style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => controller.addToCart(snack),
                borderRadius: BorderRadius.circular(12),
                child: Ink(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primaryMintLight,
                    border: Border.all(
                      color: AppColors.primaryMint,
                      width: 1.2,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.shopping_cart_outlined,
                        size: 12,
                        color: AppColors.primaryMintDark,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Add to Cart',
                        style: GoogleFonts.outfit(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryMintDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
