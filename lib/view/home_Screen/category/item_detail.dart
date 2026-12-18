import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emart_app/Widget_common/app_cached_image.dart';
import 'package:emart_app/Widget_common/product_card.dart';
import 'package:emart_app/consts/consts.dart';
import 'package:emart_app/controller/product_controller.dart';
import 'package:emart_app/firebase/services/firestore_services.dart';
import 'package:emart_app/view/auth_screen/login_screen.dart';
import 'package:emart_app/view/chat_screen/chat_screen.dart';
import 'package:emart_app/view/home_Screen/cart/cart.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:share_plus/share_plus.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:url_launcher/url_launcher.dart';

class ItemDetails extends StatefulWidget {
  final String? title;
  final dynamic data;
  const ItemDetails({super.key, this.title, this.data});

  @override
  State<ItemDetails> createState() => _ItemDetailsState();
}

class _ItemDetailsState extends State<ItemDetails> {
  final ProductController controller = Get.find<ProductController>();
  final ValueNotifier<int> _imageIndex = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    if (controller.quentity.value < 1) {
      controller.quentity.value = 1;
    }
    final unitPrice = int.tryParse('${widget.data['p_prices']}') ?? 0;
    controller.totalMoney(unitPrice);
  }

  @override
  void dispose() {
    _imageIndex.dispose();
    super.dispose();
  }

  Future<void> _launchUrlBrowser(Uri url) async {
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  List<dynamic> _imagesForColor(dynamic data, List colors) {
    final fallback = (data['p_images'] as List?) ?? [];
    if (colors.isEmpty) return fallback;
    final selectedColor = colors[controller.colorIndex.value % colors.length];
    final rawMap = (data.data() as Map<String, dynamic>?)?['p_color_images'];
    if (rawMap is Map) {
      final list = rawMap[selectedColor.toString()];
      if (list is List && list.isNotEmpty) return list;
    }
    return fallback;
  }

  void _showLoginPrompt(String actionText) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    showDialog(
      context: context,
      builder: (dialogCtx) => Dialog(
        backgroundColor: colorScheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  LucideIcons.logIn,
                  size: 24,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Please login',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Sign in to $actionText.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                        shape: const StadiumBorder(),
                        side: BorderSide(color: colorScheme.outlineVariant),
                      ),
                      onPressed: () => Navigator.pop(dialogCtx),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                        shape: const StadiumBorder(),
                      ),
                      onPressed: () {
                        Navigator.pop(dialogCtx);
                        Get.to(() => const LoginScreen());
                      },
                      child: const Text('Login'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _addToCart() {
    if (currentUser == null) {
      _showLoginPrompt('add items to your cart');
      return;
    }
    final data = widget.data;
    if (controller.quentity.value > 0) {
      final colors = (data['p_color'] as List?) ?? [];
      final selectedColor = colors.isNotEmpty
          ? colors[controller.colorIndex.value % colors.length]
          : 0xFF000000;
      final images = _imagesForColor(data, colors);
      final img = images.isNotEmpty ? '${images[0]}' : '';

      final unitPrice = int.tryParse('${data['p_prices']}') ?? 0;
      final tprice = controller.totalPrice.value > 0
          ? controller.totalPrice.value
          : unitPrice * controller.quentity.value;

      controller.addToCart(
        vendorId: data['vendor_id'],
        color: selectedColor,
        context: context,
        title: data['p_name'],
        img: img,
        qty: controller.quentity.value,
        sellerName: data['p_seller'],
        tprice: tprice,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Added to Cart'),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'Go to Cart',
            onPressed: () => Get.to(() => CartScreen()),
          ),
        ),
      );
    } else {
      VxToast.show(context, msg: 'Minimum 1 product is required');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final photoBg = isDark ? const Color(0xFF232834) : const Color(0xFFF1ECE7);
    final stepperBg =
        isDark ? const Color(0xFF232834) : const Color(0xFFF6F2EE);

    final data = widget.data;
    final colors = (data['p_color'] as List?) ?? [];
    final unitPrice = int.tryParse('${data['p_prices']}') ?? 0;
    final maxQty = int.tryParse('${data['p_quentity']}') ?? 1;
    final rating = double.tryParse('${data['p_rating'] ?? 5.0}') ?? 5.0;
    final sellerName = '${data['p_seller'] ?? ''}'.trim();

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) controller.resetValue();
      },
      child: Scaffold(
        body: Column(
          children: [
            Expanded(
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // Image Gallery + Top Actions (scrolls with gallery)
                  SliverToBoxAdapter(
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.sm,
                          AppSpacing.md,
                          0,
                        ),
                        child: Column(
                          children: [
                            Stack(
                              children: [
                                Container(
                                  height: 320,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: photoBg,
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.xl),
                                    border: Border.all(
                                      color: colorScheme.outlineVariant,
                                    ),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: Obx(() {
                                    final colorImgs =
                                        _imagesForColor(data, colors);
                                    final activeColorKey = colors.isNotEmpty
                                        ? colors[controller.colorIndex.value %
                                            colors.length]
                                        : 0;
                                    if (colorImgs.isEmpty) {
                                      return const AppCachedImage(imageUrl: '');
                                    }
                                    return CarouselSlider.builder(
                                      key: ValueKey(activeColorKey),
                                      itemCount: colorImgs.length,
                                      options: CarouselOptions(
                                        height: 320,
                                        viewportFraction: 1.0,
                                        autoPlay: colorImgs.length > 1,
                                        onPageChanged: (i, _) =>
                                            _imageIndex.value = i,
                                      ),
                                      itemBuilder: (context, index, _) {
                                        return AppCachedImage(
                                          imageUrl: '${colorImgs[index]}',
                                          width: double.infinity,
                                          height: 320,
                                          fit: BoxFit.cover,
                                        );
                                      },
                                    );
                                  }),
                                ),
                                Positioned(
                                  top: 12,
                                  left: 12,
                                  child: _CircleActionBtn(
                                    icon: LucideIcons.arrowLeft,
                                    onTap: () {
                                      controller.resetValue();
                                      Get.back();
                                    },
                                  ),
                                ),
                                Positioned(
                                  top: 12,
                                  right: 12,
                                  child: Row(
                                    children: [
                                      _CircleActionBtn(
                                        icon: LucideIcons.share2,
                                        onTap: () {
                                          SharePlus.instance.share(
                                            ShareParams(
                                              text:
                                                  'Check out ${widget.title ?? ''} on $appname!',
                                            ),
                                          );
                                        },
                                      ),
                                      const SizedBox(width: 8),
                                      Obx(
                                        () => _CircleActionBtn(
                                          icon: Icons.favorite,
                                          iconColor: controller.isFav.value
                                              ? colorScheme.primary
                                              : colorScheme.onSurfaceVariant,
                                          onTap: () {
                                            if (currentUser == null) {
                                              _showLoginPrompt(
                                                'save items to your wishlist',
                                              );
                                              return;
                                            }
                                            if (controller.isFav.value) {
                                              controller.removeFromWishList(
                                                data.id,
                                                context,
                                              );
                                              controller.isFav(false);
                                            } else {
                                              controller.addToWishList(
                                                data.id,
                                                context,
                                              );
                                              controller.isFav(true);
                                            }
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                                Obx(() {
                                  final colorImgs =
                                      _imagesForColor(data, colors);
                                  if (colorImgs.length <= 1) {
                                    return const SizedBox.shrink();
                                  }
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 10),
                                    child: ValueListenableBuilder<int>(
                                      valueListenable: _imageIndex,
                                      builder: (context, idx, _) {
                                        return AnimatedSmoothIndicator(
                                          activeIndex:
                                              idx % colorImgs.length,
                                          count: colorImgs.length,
                                          effect: ExpandingDotsEffect(
                                            dotHeight: 6,
                                            dotWidth: 6,
                                            expansionFactor: 3,
                                            spacing: 6,
                                            activeDotColor: colorScheme.primary,
                                            dotColor:
                                                colorScheme.outlineVariant,
                                          ),
                                        );
                                      },
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ),
                      ),

                  // Product Info, Seller, Color/Qty, Description, Policies, Recommendations
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title & Price
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  widget.title ?? '${data['p_name'] ?? ''}',
                                  style:
                                      theme.textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF16A34A)
                                      .withValues(alpha: 0.12),
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.pill),
                                ),
                                child: Text(
                                  '$maxQty in stock',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: const Color(0xFF16A34A),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text(
                                '₹$unitPrice',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const Spacer(),
                              RatingBarIndicator(
                                rating: rating,
                                itemCount: 5,
                                itemSize: 18,
                                unratedColor: colorScheme.outlineVariant,
                                itemBuilder: (_, __) => const Icon(
                                  Icons.star_rounded,
                                  color: AppTheme.brandSecondary,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                rating.toStringAsFixed(1),
                                style: theme.textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),

                          // Seller Card
                          FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                            future: '${data['vendor_id'] ?? ''}'.isNotEmpty
                                ? firestore
                                    .collection('Vendors')
                                    .doc('${data['vendor_id']}')
                                    .get()
                                : null,
                            builder: (context, vendorSnap) {
                              final vData = vendorSnap.data?.data();
                              final liveShop =
                                  '${vData?['shop_name'] ?? ''}'.trim();
                              final liveVendor =
                                  '${vData?['vendor_name'] ?? ''}'.trim();
                              final resolvedSeller = liveShop.isNotEmpty
                                  ? liveShop
                                  : (liveVendor.isNotEmpty
                                      ? liveVendor
                                      : (sellerName.isNotEmpty
                                          ? sellerName
                                          : 'UrbanCart'));
                              final shopMobile =
                                  '${vData?['shopmobile'] ?? ''}'.trim();

                              return Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: colorScheme.surfaceContainerLowest,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.xl),
                                  border: Border.all(
                                      color: colorScheme.outlineVariant),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 42,
                                      height: 42,
                                      decoration: BoxDecoration(
                                        color: AppTheme.darkNavy,
                                        borderRadius: BorderRadius.circular(
                                            AppRadius.md),
                                      ),
                                      child: const Icon(
                                        LucideIcons.store,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Sold by',
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                              color:
                                                  colorScheme.onSurfaceVariant,
                                            ),
                                          ),
                                          Text(
                                            resolvedSeller,
                                            style: theme.textTheme.titleSmall
                                                ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    _CircleActionBtn(
                                      icon: LucideIcons.phone,
                                      onTap: () => _launchUrlBrowser(
                                        Uri.parse(
                                          'tel://${shopMobile.isNotEmpty ? shopMobile : '9714003441'}',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    _CircleActionBtn(
                                      icon: LucideIcons.messageCircle,
                                      iconColor: colorScheme.primary,
                                      onTap: () {
                                        if (currentUser == null) {
                                          _showLoginPrompt(
                                            'chat with the seller',
                                          );
                                          return;
                                        }
                                        Get.to(
                                          () => const ChatScreen(),
                                          arguments: [
                                            resolvedSeller,
                                            data['vendor_id'],
                                          ],
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: AppSpacing.md),

                          // Color & Quantity Card
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: colorScheme.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(AppRadius.xl),
                              border:
                                  Border.all(color: colorScheme.outlineVariant),
                            ),
                            child: Column(
                              children: [
                                if (colors.isNotEmpty) ...[
                                  Row(
                                    children: [
                                      Text(
                                        'Color',
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const Spacer(),
                                      Obx(
                                        () => Row(
                                          children: List.generate(
                                            colors.length,
                                            (index) {
                                              final isSelected =
                                                  controller.colorIndex.value ==
                                                      index;
                                              final c = Color(colors[index]);
                                              return GestureDetector(
                                                onTap: () {
                                                  controller
                                                      .chageColorIndex(index);
                                                  _imageIndex.value = 0;
                                                },
                                                child: Container(
                                                  margin: const EdgeInsets.only(
                                                    left: 8,
                                                  ),
                                                  padding:
                                                      const EdgeInsets.all(2),
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    border: Border.all(
                                                      color: isSelected
                                                          ? colorScheme.primary
                                                          : colorScheme
                                                              .outlineVariant,
                                                      width: isSelected ? 2 : 1,
                                                    ),
                                                  ),
                                                  child: CircleAvatar(
                                                    radius: 14,
                                                    backgroundColor: c,
                                                    child: isSelected
                                                        ? const Icon(
                                                            Icons.check,
                                                            size: 14,
                                                            color: Colors.white,
                                                          )
                                                        : null,
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 12),
                                    child: Divider(),
                                  ),
                                ],
                                Row(
                                  children: [
                                    Text(
                                      'Quantity',
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const Spacer(),
                                    Container(
                                      padding: const EdgeInsets.all(3),
                                      decoration: BoxDecoration(
                                        color: stepperBg,
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.pill,
                                        ),
                                      ),
                                      child: Obx(
                                        () => Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            _QtyBtn(
                                              icon: LucideIcons.minus,
                                              filled: false,
                                              onTap: () {
                                                controller.quentityDecrease();
                                                controller
                                                    .totalMoney(unitPrice);
                                              },
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 14,
                                              ),
                                              child: Text(
                                                '${controller.quentity.value}',
                                                style: theme
                                                    .textTheme.titleSmall
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                            _QtyBtn(
                                              icon: LucideIcons.plus,
                                              filled: true,
                                              onTap: () {
                                                controller.quentityIncrease(
                                                  totalQuentity: maxQty,
                                                );
                                                controller
                                                    .totalMoney(unitPrice);
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),

                          // Description Card
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: colorScheme.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(AppRadius.xl),
                              border:
                                  Border.all(color: colorScheme.outlineVariant),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Description',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${data['p_description'] ?? ''}',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                    height: 1.45,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),

                          // Policies Card
                          Container(
                            decoration: BoxDecoration(
                              color: colorScheme.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(AppRadius.xl),
                              border:
                                  Border.all(color: colorScheme.outlineVariant),
                            ),
                            child: Column(
                              children: List.generate(
                                itemDetailButtonList.length,
                                (index) {
                                  final urls = [
                                    'https://www.youtube.com/watch?v=WnzM5iOYoTE&ab_channel=PoojaJain',
                                    'https://www.freeprivacypolicy.com/live/d79a3d2a-d34c-4f94-971c-915b3f182863',
                                    'https://www.amazon.in/gp/help/customer/display.html/ref=cs_ret_rfp_q_3/?nodeId=202111770',
                                    'https://themeforest.net/page/item_support_policy',
                                  ];
                                  return Column(
                                    children: [
                                      ListTile(
                                        dense: true,
                                        title: Text(
                                          itemDetailButtonList[index],
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        trailing: Icon(
                                          LucideIcons.chevronRight,
                                          size: 17,
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                        onTap: () => _launchUrlBrowser(
                                          Uri.parse(urls[index]),
                                        ),
                                      ),
                                      if (index <
                                          itemDetailButtonList.length - 1)
                                        const Divider(indent: 16, endIndent: 16),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),

                          // Products You May Like
                          Text(
                            productsMayYouLike,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 230,
                            child: StreamBuilder<QuerySnapshot>(
                              stream: FireStoreServices.getFeaturedProduct(),
                              builder: (context, snapshot) {
                                if (!snapshot.hasData) {
                                  return Center(
                                    child: CircularProgressIndicator(
                                      color: colorScheme.primary,
                                    ),
                                  );
                                }
                                final docs = snapshot.data!.docs;
                                if (docs.isEmpty) {
                                  return Center(
                                    child: Text(
                                      'No recommendations yet',
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  );
                                }
                                return ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: docs.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(width: 12),
                                  itemBuilder: (context, index) {
                                    final doc = docs[index];
                                    final imgs = doc['p_images'] as List?;
                                    final url = (imgs != null && imgs.isNotEmpty)
                                        ? '${imgs[0]}'
                                        : '';
                                    return ProductCard(
                                      width: 162,
                                      imageHeight: 132,
                                      imageUrl: url,
                                      title: '${doc['p_name']}',
                                      price: '${doc['p_prices']}',
                                      animationIndex: index,
                                      onTap: () => Get.to(
                                        () => ItemDetails(
                                          title: '${doc['p_name']}',
                                          data: doc,
                                        ),
                                        preventDuplicates: false,
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Sticky Bottom Bar (Total + Add to Cart)
            Container(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                12,
                AppSpacing.md,
                MediaQuery.of(context).padding.bottom + 12,
              ),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLowest,
                border: Border(
                  top: BorderSide(color: colorScheme.outlineVariant),
                ),
              ),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Total price',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Obx(
                        () => Text(
                          '₹${controller.totalPrice.value > 0 ? controller.totalPrice.value : unitPrice}',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  _CircleActionBtn(
                    icon: LucideIcons.shoppingCart,
                    iconColor: colorScheme.primary,
                    onTap: () => Get.to(() => CartScreen()),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        shape: const StadiumBorder(),
                      ),
                      onPressed: _addToCart,
                      icon: const Icon(LucideIcons.shoppingBag, size: 18),
                      label: const Text('Add to Cart'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleActionBtn extends StatelessWidget {
  const _CircleActionBtn({
    required this.icon,
    required this.onTap,
    this.iconColor,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: colorScheme.surfaceContainerLowest,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: Icon(
            icon,
            size: 18,
            color: iconColor ?? colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _QtyBtn extends StatelessWidget {
  const _QtyBtn({
    required this.icon,
    required this.filled,
    required this.onTap,
  });

  final IconData icon;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: filled
              ? (isDark ? colorScheme.primary : const Color(0xFF1C1C1E))
              : colorScheme.surfaceContainerLowest,
        ),
        child: Icon(
          icon,
          size: 14,
          color: filled ? Colors.white : colorScheme.onSurface,
        ),
      ),
    );
  }
}
