import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/fitto_logo.dart';
import '../../../core/widgets/fitto_secondary_button.dart';
import '../../cart/controllers/cart_controller.dart';
import '../controllers/product_details_controller.dart';

class ProductDetailsView extends GetView<ProductDetailsController> {
  const ProductDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Obx(() {
        final prod = controller.product.value;
        return SafeArea(
          child: Column(
            children: [
              // Top Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    FittoIconButton(
                      size: 40,
                      icon: const Icon(Icons.arrow_back_rounded, size: 20, color: AppColors.textPrimary),
                      onPressed: () => Get.back(),
                    ),
                    const FittoLogo(fontSize: 22, showSubtitle: false),
                    Row(
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            FittoIconButton(
                              size: 38,
                              icon: const Icon(Icons.shopping_cart_outlined, size: 20, color: AppColors.textPrimary),
                              onPressed: () => Get.toNamed(AppRoutes.cart),
                            ),
                            Positioned(
                              top: -2,
                              right: -2,
                              child: IgnorePointer(
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: AppColors.coral,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Obx(() {
                                    final count = Get.isRegistered<CartController>()
                                        ? CartController.to.totalItemCount
                                        : 0;
                                    return Text(
                                      '$count',
                                      style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white),
                                    );
                                  }),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 8),
                        FittoIconButton(
                          size: 38,
                          icon: Icon(
                            controller.isFavorite.value ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            size: 20,
                            color: controller.isFavorite.value ? AppColors.coral : AppColors.textPrimary,
                          ),
                          onPressed: controller.toggleFavorite,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Scrollable Content
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingScreen),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 6),

                      // Main Product Image Card
                      Container(
                        height: 240,
                        decoration: BoxDecoration(
                          color: AppColors.scaffoldBackground,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Stack(
                          children: [
                            Center(
                              child: Image.asset(AppAssets.productDetailsHero, fit: BoxFit.contain),
                            ),
                            Positioned(
                              top: 12,
                              left: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.coral,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'Bestseller',
                                  style: GoogleFonts.outfit(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 12,
                              right: 12,
                              child: Column(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      shape: BoxShape.circle,
                                      boxShadow: AppColors.softCardShadow,
                                    ),
                                    child: const Icon(Icons.share_outlined, size: 16),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      shape: BoxShape.circle,
                                      boxShadow: AppColors.softCardShadow,
                                    ),
                                    child: const Icon(Icons.favorite_border_rounded, size: 16),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Thumbnail Gallery Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildThumb(AppAssets.pdThumb1, isSelected: true),
                          _buildThumb(AppAssets.pdThumb2),
                          _buildThumb(AppAssets.pdThumb3),
                          _buildThumb(AppAssets.pdThumb4),
                          _buildThumb(AppAssets.pdThumb5),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Breadcrumbs
                      Text(
                        'Supplements  >  Protein  >  Whey Protein',
                        style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 6),

                      // Product Title & Subtitle
                      Text(
                        prod.title,
                        style: GoogleFonts.outfit(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        prod.subtitle,
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Rating Row
                      Row(
                        children: [
                          ...List.generate(
                            5,
                            (_) => const Icon(Icons.star_rounded, size: 16, color: Color(0xFFF59E0B)),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${prod.rating} (2.1K reviews)',
                            style: GoogleFonts.outfit(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Price Row
                      Row(
                        children: [
                          Text(
                            '₹${prod.price.toInt()} ',
                            style: GoogleFonts.outfit(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            '₹2,999 ',
                            style: GoogleFonts.outfit(
                              fontSize: 15,
                              color: AppColors.textSecondary,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.coralLight,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '17% OFF',
                              style: GoogleFonts.outfit(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.coral,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // 3 Value Badges (Authentic, Free Delivery, Returns)
                      Row(
                        children: [
                          _buildValueBadge(Icons.verified_rounded, '100%\nAuthentic'),
                          const SizedBox(width: 8),
                          _buildValueBadge(Icons.local_shipping_outlined, 'Free\nDelivery'),
                          const SizedBox(width: 8),
                          _buildValueBadge(Icons.assignment_return_outlined, 'Easy\nReturns'),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Flavor Selection Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Flavor',
                            style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700),
                          ),
                          Obx(
                            () => Text(
                              controller.selectedFlavor.value,
                              style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildFlavorOption('Chocolate', AppAssets.flavorChocolate),
                          const SizedBox(width: 8),
                          _buildFlavorOption('Vanilla', AppAssets.flavorVanilla),
                          const SizedBox(width: 8),
                          _buildFlavorOption('Strawberry', AppAssets.flavorStrawberry),
                          const SizedBox(width: 8),
                          _buildFlavorOption('Cookies & Cream', AppAssets.flavorCookies),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Size Selection
                      Text(
                        'Size',
                        style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildSizeCard('1 kg', '₹2,499', '25 servings'),
                          const SizedBox(width: 8),
                          _buildSizeCard('2 kg', '₹4,499', '50 servings'),
                          const SizedBox(width: 8),
                          _buildSizeCard('5 kg', '₹9,999', '125 servings'),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Quantity Selector
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Quantity',
                            style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.inputBackground,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                GestureDetector(
                                  onTap: controller.decrementQty,
                                  child: Container(
                                    width: 26,
                                    height: 26,
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.remove_rounded, size: 16),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 14),
                                  child: Obx(
                                    () => Text(
                                      '${controller.quantity.value}',
                                      style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: controller.incrementQty,
                                  child: Container(
                                    width: 26,
                                    height: 26,
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.add_rounded, size: 16),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Add to Cart & Buy Now Buttons
                      Row(
                        children: [
                          Expanded(
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: controller.addToCart,
                                borderRadius: BorderRadius.circular(25),
                                child: Ink(
                                  height: 50,
                                  decoration: BoxDecoration(
                                    border: Border.all(color: AppColors.primaryMint, width: 1.5),
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.shopping_cart_outlined, color: AppColors.primaryMintDark, size: 18),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Add to Cart',
                                        style: GoogleFonts.outfit(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primaryMintDark,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: controller.buyNow,
                                borderRadius: BorderRadius.circular(25),
                                child: Ink(
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryMint,
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Buy Now',
                                      style: GoogleFonts.outfit(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // "Why Choose Fitto Whey?" Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.primaryMintLight.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Why Choose Fitto Whey?',
                              style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 12),
                            _buildBenefitItem(Icons.fitness_center_rounded, '25g High Quality Protein', 'Builds & repairs muscles'),
                            const SizedBox(height: 8),
                            _buildBenefitItem(Icons.eco_rounded, '5.5g BCAA', 'Supports faster recovery'),
                            const SizedBox(height: 8),
                            _buildBenefitItem(Icons.inventory_2_outlined, 'Zero Added Sugar', 'Stay lean & healthy'),
                            const SizedBox(height: 8),
                            _buildBenefitItem(Icons.emoji_emotions_outlined, 'Great Taste', "Delicious flavors you'll love"),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // "Fuel Recover Grow Repeat" Banner
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: SizedBox(
                          height: 130,
                          width: double.infinity,
                          child: Image.asset(AppAssets.bannerFuelRecover, fit: BoxFit.cover),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildThumb(String asset, {bool isSelected = false}) {
    return Container(
      width: 58,
      height: 58,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBackground,
        borderRadius: BorderRadius.circular(14),
        border: isSelected ? Border.all(color: AppColors.primaryMint, width: 1.8) : null,
      ),
      child: Image.asset(asset, fit: BoxFit.contain),
    );
  }

  Widget _buildValueBadge(IconData icon, String text) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: AppColors.primaryMintLight.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.primaryMintDark),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                text,
                style: GoogleFonts.outfit(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFlavorOption(String flavor, String asset) {
    return Expanded(
      child: Obx(() {
        final isSelected = controller.selectedFlavor.value == flavor;
        return GestureDetector(
          onTap: () => controller.selectFlavor(flavor),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primaryMintLight : AppColors.scaffoldBackground,
              borderRadius: BorderRadius.circular(16),
              border: isSelected ? Border.all(color: AppColors.primaryMint, width: 1.5) : null,
            ),
            child: Column(
              children: [
                SizedBox(height: 36, child: Image.asset(asset, fit: BoxFit.contain)),
                const SizedBox(height: 4),
                Text(
                  flavor,
                  style: GoogleFonts.outfit(
                    fontSize: 9,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildSizeCard(String size, String price, String servings) {
    return Expanded(
      child: Obx(() {
        final isSelected = controller.selectedSize.value == size;
        return GestureDetector(
          onTap: () => controller.selectSize(size),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primaryMintLight : AppColors.scaffoldBackground,
              borderRadius: BorderRadius.circular(16),
              border: isSelected ? Border.all(color: AppColors.primaryMint, width: 1.5) : null,
            ),
            child: Column(
              children: [
                Text(
                  size,
                  style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w800),
                ),
                Text(
                  price,
                  style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
                Text(
                  servings,
                  style: GoogleFonts.outfit(fontSize: 9, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildBenefitItem(IconData icon, String title, String subtitle) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: AppColors.primaryMint.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.primaryMintDark, size: 16),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w700),
            ),
            Text(
              subtitle,
              style: GoogleFonts.outfit(fontSize: 10, color: AppColors.textSecondary),
            ),
          ],
        ),
      ],
    );
  }
}
