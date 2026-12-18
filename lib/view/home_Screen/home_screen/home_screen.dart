import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emart_app/Widget_common/product_card.dart';
import 'package:emart_app/consts/consts.dart';
import 'package:emart_app/controller/address_controller.dart';
import 'package:emart_app/controller/home_controlller.dart';
import 'package:emart_app/firebase/services/firestore_services.dart';
import 'package:emart_app/view/home_Screen/cart/cart.dart';
import 'package:emart_app/view/home_Screen/category/category.dart';
import 'package:emart_app/view/home_Screen/category/category_detail.dart';
import 'package:emart_app/view/home_Screen/category/item_detail.dart';
import 'package:emart_app/view/home_Screen/home_screen/search_screen.dart';
import 'package:emart_app/view/home_Screen/profile/saved_addresses_screen.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shimmer/shimmer.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final HomeController controller = Get.put(HomeController());
  final AddressController addressController = Get.put(AddressController());
  final ValueNotifier<int> _bannerIndex = ValueNotifier<int>(0);

  static const _heroBanners = [
    (
      title: 'UHD TV\ndeals',
      subtitle: 'Big screen, sharp picture',
      bgColor: Color(0xFFCCE4F7),
      icon: LucideIcons.tv,
      category: compAccess,
    ),
    (
      title: 'Season\nFashion',
      subtitle: 'Up to 40% off new styles',
      bgColor: Color(0xFFFFE5D9),
      icon: LucideIcons.sparkles,
      category: womenDress,
    ),
    (
      title: 'Smart\nPhones',
      subtitle: 'Latest flagships & deals',
      bgColor: Color(0xFFDCEEE5),
      icon: LucideIcons.smartphone,
      category: cellphone,
    ),
  ];

  static const _featuredCategories = [
    (label: 'Dresses', query: womenDress, icon: LucideIcons.shirt),
    (label: 'Furniture', query: furniture, icon: LucideIcons.armchair),
    (label: 'Jewellery', query: jewelery, icon: LucideIcons.gem),
    (label: 'Phones', query: cellphone, icon: LucideIcons.smartphone),
    (label: 'Watches', query: girlsWatches, icon: LucideIcons.watch),
    (label: 'Sports', query: sports, icon: LucideIcons.dumbbell),
  ];

  @override
  void dispose() {
    _bannerIndex.dispose();
    super.dispose();
  }

  void _submitSearch() {
    final query = controller.searchController.text.trim();
    if (query.isNotEmpty) {
      Get.to(() => SearchScreen(title: query));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Top Deliver-to header + Bell
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Get.to(() => SavedAddressesScreen()),
                        behavior: HitTestBehavior.opaque,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Deliver to',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Icon(
                                  LucideIcons.mapPin,
                                  size: 15,
                                  color: colorScheme.primary,
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Obx(
                                    () => Text(
                                      addressController.shortDisplayAddress,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  LucideIcons.chevronDown,
                                  size: 16,
                                  color: colorScheme.onSurface,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    Material(
                      color: colorScheme.surfaceContainerLowest,
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: () => Get.to(() => CartScreen()),
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: colorScheme.outlineVariant),
                          ),
                          child: Icon(
                            LucideIcons.bell,
                            size: 20,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Pill Search Bar with circular burnt-orange action button
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  4,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                child: Container(
                  padding: const EdgeInsets.only(left: 16, right: 6),
                  height: 52,
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(color: colorScheme.outlineVariant),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.search,
                        size: 20,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: controller.searchController,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (_) => _submitSearch(),
                          decoration: InputDecoration(
                            hintText: searchAnything,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: _submitSearch,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            LucideIcons.slidersHorizontal,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Hero Promo Carousel + Dots
            SliverToBoxAdapter(
              child: Column(
                children: [
                  CarouselSlider.builder(
                    itemCount: _heroBanners.length,
                    options: CarouselOptions(
                      height: 168,
                      viewportFraction: 0.92,
                      enlargeCenterPage: true,
                      enlargeFactor: 0.12,
                      autoPlay: true,
                      autoPlayInterval: const Duration(seconds: 4),
                      onPageChanged: (index, _) => _bannerIndex.value = index,
                    ),
                    itemBuilder: (context, index, _) {
                      final banner = _heroBanners[index];
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: banner.bgColor,
                          borderRadius: BorderRadius.circular(AppRadius.xl),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    banner.title,
                                    style:
                                        theme.textTheme.headlineSmall?.copyWith(
                                      color: AppTheme.darkNavy,
                                      fontWeight: FontWeight.w800,
                                      height: 1.1,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    banner.subtitle,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: AppTheme.darkNavy
                                          .withValues(alpha: 0.78),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  InkWell(
                                    onTap: () => Get.to(
                                      () => CategoryDetail(
                                        title: banner.category,
                                      ),
                                    ),
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.pill),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 18,
                                        vertical: 9,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppTheme.darkNavy,
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.pill,
                                        ),
                                      ),
                                      child: Text(
                                        'Shop now',
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              width: 96,
                              height: 96,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.45),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.lg),
                              ),
                              child: Icon(
                                banner.icon,
                                size: 48,
                                color: AppTheme.darkNavy,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  ValueListenableBuilder<int>(
                    valueListenable: _bannerIndex,
                    builder: (context, activeIndex, _) {
                      return AnimatedSmoothIndicator(
                        activeIndex: activeIndex,
                        count: _heroBanners.length,
                        effect: ExpandingDotsEffect(
                          dotHeight: 6,
                          dotWidth: 6,
                          expansionFactor: 3.5,
                          spacing: 6,
                          activeDotColor: colorScheme.primary,
                          dotColor: colorScheme.outlineVariant,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Quick Action Pills (Today's deals & Top categories)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  0,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _TintedActionPill(
                        icon: LucideIcons.calendarCheck,
                        title: todayDeal,
                        backgroundColor: isDark
                            ? const Color(0xFF2D2218)
                            : const Color(0xFFFFEAD7),
                        iconColor: const Color(0xFFD97706),
                        onTap: () => Get.to(() => CartScreen()),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _TintedActionPill(
                        icon: LucideIcons.layoutGrid,
                        title: topCategories,
                        backgroundColor: isDark
                            ? const Color(0xFF2D1B1C)
                            : const Color(0xFFFCE1E1),
                        iconColor: colorScheme.primary,
                        onTap: () => Get.to(() => CategoryScreen()),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Featured Categories (Circular icon buttons + See all)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: AppSpacing.lg),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      child: Row(
                        children: [
                          Text(
                            featuredCategories,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () => Get.to(() => CategoryScreen()),
                            child: Text(
                              'See all',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 92,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        scrollDirection: Axis.horizontal,
                        itemCount: _featuredCategories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 16),
                        itemBuilder: (context, index) {
                          final item = _featuredCategories[index];
                          return GestureDetector(
                            onTap: () => Get.to(
                              () => CategoryDetail(title: item.query),
                            ),
                            child: Column(
                              children: [
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: colorScheme.surfaceContainerLowest,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: colorScheme.outlineVariant,
                                    ),
                                  ),
                                  child: Icon(
                                    item.icon,
                                    size: 24,
                                    color: colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  item.label,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Dark Navy Mid-Page Promo Banner ("Best deals on cars")
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  0,
                ),
                child: InkWell(
                  onTap: () => Get.to(
                    () => CategoryDetail(title: automobile),
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.darkNavy,
                      borderRadius: BorderRadius.circular(AppRadius.xl),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Best deals\non cars',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  height: 1.15,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Book from trusted hosts',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.72),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 82,
                          height: 64,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                          ),
                          child: const Icon(
                            LucideIcons.car,
                            size: 40,
                            color: AppTheme.brandSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Featured Products Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.md,
                  12,
                ),
                child: Text(
                  featuredProduct,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),

            // Featured Products 2-Column Grid (or falls back to All Products if none featured)
            StreamBuilder<QuerySnapshot>(
              stream: FireStoreServices.getFeaturedProduct(),
              builder: (context, featuredSnap) {
                if (!featuredSnap.hasData) {
                  return const SliverToBoxAdapter(
                    child: _GridProductShimmer(),
                  );
                }
                final featuredDocs = featuredSnap.data!.docs;
                if (featuredDocs.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: 18,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: Border.all(color: colorScheme.outlineVariant),
                        ),
                        child: Center(
                          child: Text(
                            'No featured products yet',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }
                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      mainAxisExtent: 230,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final doc = featuredDocs[index];
                        final images = doc['p_images'] as List?;
                        final imageUrl =
                            (images != null && images.isNotEmpty)
                                ? images[0].toString()
                                : '';
                        return ProductCard(
                          imageHeight: 132,
                          imageUrl: imageUrl,
                          title: '${doc['p_name']}',
                          price: '${doc['p_prices']}',
                          animationIndex: index,
                          onTap: () => Get.to(
                            () => ItemDetails(
                              title: '${doc['p_name']}',
                              data: doc,
                            ),
                          ),
                        );
                      },
                      childCount: featuredDocs.length,
                    ),
                  ),
                );
              },
            ),

            // Explore All Products Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.md,
                  12,
                ),
                child: Text(
                  'All products',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),

            _AllProductsSliverGrid(),

            // Bottom clearance for the floating pill navigation bar
            const SliverToBoxAdapter(
              child: SizedBox(height: 100),
            ),
          ],
        ),
      ),
    );
  }
}

class _AllProductsSliverGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return StreamBuilder<QuerySnapshot>(
      stream: FireStoreServices.allProduct(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SliverToBoxAdapter(child: _GridProductShimmer());
        }
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Center(
                child: Text(
                  'No products available yet',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          );
        }

        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: 230,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final doc = docs[index];
                final images = doc['p_images'] as List?;
                final imageUrl = (images != null && images.isNotEmpty)
                    ? images[0].toString()
                    : '';
                return ProductCard(
                  imageHeight: 132,
                  imageUrl: imageUrl,
                  title: '${doc['p_name']}',
                  price: '${doc['p_prices']}',
                  animationIndex: index,
                  onTap: () => Get.to(
                    () => ItemDetails(
                      title: '${doc['p_name']}',
                      data: doc,
                    ),
                  ),
                );
              },
              childCount: docs.length,
            ),
          ),
        );
      },
    );
  }
}

class _TintedActionPill extends StatelessWidget {
  const _TintedActionPill({
    required this.icon,
    required this.title,
    required this.backgroundColor,
    required this.iconColor,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final Color backgroundColor;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: iconColor),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GridProductShimmer extends StatelessWidget {
  const _GridProductShimmer();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? const Color(0xFF232834) : const Color(0xFFE5E7EB);
    final highlight =
        isDark ? const Color(0xFF2F3646) : const Color(0xFFF3F4F6);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: 2,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          mainAxisExtent: 230,
        ),
        itemBuilder: (_, __) => Shimmer.fromColors(
          baseColor: base,
          highlightColor: highlight,
          child: Container(
            decoration: BoxDecoration(
              color: base,
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
          ),
        ),
      ),
    );
  }
}
