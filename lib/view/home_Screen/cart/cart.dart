import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emart_app/Widget_common/app_cached_image.dart';
import 'package:emart_app/consts/consts.dart';
import 'package:emart_app/firebase/services/firestore_services.dart';
import 'package:emart_app/view/auth_screen/login_screen.dart';
import 'package:emart_app/view/home_Screen/cart/component/cart_controller.dart';
import 'package:emart_app/view/home_Screen/cart/shipping_screen.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class CartScreen extends StatelessWidget {
  CartScreen({super.key});

  final CartController controller = Get.find<CartController>();

  Future<void> _updateQuantity(
    QueryDocumentSnapshot item,
    int currentQty,
    int currentTotal,
    int delta,
  ) async {
    final nextQty = currentQty + delta;
    if (nextQty <= 0) {
      await FireStoreServices.deleteDocument(item.id);
      return;
    }
    final unitPrice = currentQty > 0 ? (currentTotal ~/ currentQty) : currentTotal;
    await firestore.collection(cartCollection).doc(item.id).update({
      'qty': nextQty,
      'tprice': unitPrice * nextQty,
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final photoBg = isDark ? const Color(0xFF232834) : const Color(0xFFF1ECE7);
    final stepperBg =
        isDark ? const Color(0xFF232834) : const Color(0xFFF6F2EE);
    final canPop = Navigator.canPop(context);

    if (currentUser == null) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                canPop ? AppSpacing.lg : 96,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      LucideIcons.shoppingBag,
                      size: 32,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Please login',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Sign in to view your cart and place orders.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () => Get.to(() => const LoginScreen()),
                    child: const Text('Login'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        bottom: canPop,
        child: StreamBuilder<QuerySnapshot>(
          stream: FireStoreServices.getcart(currentUser?.uid ?? ''),
          builder: (context, snapshot) {
            final data = snapshot.hasData ? snapshot.data!.docs : <QueryDocumentSnapshot>[];
            final itemCount = data.length;

            return Column(
              children: [
                // Header with live item count pill
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      if (canPop) ...[
                        Material(
                          color: colorScheme.surfaceContainerLowest,
                          shape: const CircleBorder(),
                          child: InkWell(
                            onTap: () => Get.back(),
                            customBorder: const CircleBorder(),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: colorScheme.outlineVariant,
                                ),
                              ),
                              child: const Icon(LucideIcons.arrowLeft, size: 18),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your bag',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              'Shopping cart',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (snapshot.hasData && itemCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            '$itemCount ${itemCount == 1 ? 'item' : 'items'}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Cart Body
                Expanded(
                  child: !snapshot.hasData
                      ? Center(
                          child: CircularProgressIndicator(
                            color: colorScheme.primary,
                          ),
                        )
                      : data.isEmpty
                          ? Center(
                              child: Padding(
                                padding: EdgeInsets.only(bottom: canPop ? 0 : 80),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 76,
                                      height: 76,
                                      decoration: BoxDecoration(
                                        color: colorScheme.primary
                                            .withValues(alpha: 0.1),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        LucideIcons.shoppingBag,
                                        size: 34,
                                        color: colorScheme.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'Your cart is empty',
                                      style:
                                          theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Add items you like to see them here',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : Builder(
                              builder: (context) {
                                controller.calculate(data);
                                controller.productSnapshot = data;

                                return Column(
                                  children: [
                                    Expanded(
                                      child: ListView.separated(
                                        physics: const BouncingScrollPhysics(),
                                        padding: const EdgeInsets.fromLTRB(
                                          AppSpacing.md,
                                          AppSpacing.xs,
                                          AppSpacing.md,
                                          AppSpacing.md,
                                        ),
                                        itemCount: data.length,
                                        separatorBuilder: (_, __) =>
                                            const SizedBox(height: 12),
                                        itemBuilder: (context, index) {
                                          final item = data[index];
                                          final qty = int.tryParse(
                                                '${item['qty']}',
                                              ) ??
                                              1;
                                          final tprice = int.tryParse(
                                                '${item['tprice']}',
                                              ) ??
                                              0;

                                          return Container(
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: colorScheme
                                                  .surfaceContainerLowest,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                AppRadius.xl,
                                              ),
                                              border: Border.all(
                                                color:
                                                    colorScheme.outlineVariant,
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                Container(
                                                  width: 82,
                                                  height: 82,
                                                  decoration: BoxDecoration(
                                                    color: photoBg,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      AppRadius.lg,
                                                    ),
                                                  ),
                                                  clipBehavior: Clip.antiAlias,
                                                  child: AppCachedImage(
                                                    imageUrl: '${item['img']}',
                                                    width: 82,
                                                    height: 82,
                                                    fit: BoxFit.cover,
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          Expanded(
                                                            child: Text(
                                                              '${item['title']}',
                                                              maxLines: 1,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              style: theme
                                                                  .textTheme
                                                                  .titleSmall
                                                                  ?.copyWith(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
                                                              ),
                                                            ),
                                                          ),
                                                          InkWell(
                                                            onTap: () =>
                                                                FireStoreServices
                                                                    .deleteDocument(
                                                              item.id,
                                                            ),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                              8,
                                                            ),
                                                            child: Padding(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .all(4),
                                                              child: Icon(
                                                                LucideIcons
                                                                    .trash2,
                                                                size: 18,
                                                                color:
                                                                    colorScheme
                                                                        .primary,
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(height: 12),
                                                      Row(
                                                        children: [
                                                          Text(
                                                            '₹$tprice',
                                                            style: theme
                                                                .textTheme
                                                                .titleMedium
                                                                ?.copyWith(
                                                              color: colorScheme
                                                                  .primary,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w800,
                                                            ),
                                                          ),
                                                          const Spacer(),
                                                          Container(
                                                            padding:
                                                                const EdgeInsets
                                                                    .all(3),
                                                            decoration:
                                                                BoxDecoration(
                                                              color: stepperBg,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                AppRadius.pill,
                                                              ),
                                                            ),
                                                            child: Row(
                                                              mainAxisSize:
                                                                  MainAxisSize
                                                                      .min,
                                                              children: [
                                                                _StepperBtn(
                                                                  icon:
                                                                      LucideIcons
                                                                          .minus,
                                                                  filled: false,
                                                                  onTap: () =>
                                                                      _updateQuantity(
                                                                    item,
                                                                    qty,
                                                                    tprice,
                                                                    -1,
                                                                  ),
                                                                ),
                                                                Padding(
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .symmetric(
                                                                    horizontal:
                                                                        10,
                                                                  ),
                                                                  child: Text(
                                                                    '$qty',
                                                                    style: theme
                                                                        .textTheme
                                                                        .labelLarge
                                                                        ?.copyWith(
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                    ),
                                                                  ),
                                                                ),
                                                                _StepperBtn(
                                                                  icon:
                                                                      LucideIcons
                                                                          .plus,
                                                                  filled: true,
                                                                  onTap: () =>
                                                                      _updateQuantity(
                                                                    item,
                                                                    qty,
                                                                    tprice,
                                                                    1,
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          )
                                              .animate(
                                                delay: Duration(
                                                  milliseconds:
                                                      (index % 6) * 40,
                                                ),
                                              )
                                              .fadeIn(duration: 240.ms)
                                              .slideY(begin: 0.04, end: 0);
                                        },
                                      ),
                                    ),

                                    // Price Breakdown + Proceed to Ship
                                    Container(
                                      margin: EdgeInsets.fromLTRB(
                                        AppSpacing.md,
                                        0,
                                        AppSpacing.md,
                                        canPop ? AppSpacing.md : 96,
                                      ),
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color:
                                            colorScheme.surfaceContainerLowest,
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.xl,
                                        ),
                                        border: Border.all(
                                          color: colorScheme.outlineVariant,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.05),
                                            blurRadius: 16,
                                            offset: const Offset(0, -4),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Subtotal ($itemCount ${itemCount == 1 ? 'item' : 'items'})',
                                                style: theme
                                                    .textTheme.bodyMedium
                                                    ?.copyWith(
                                                  color: colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                              ),
                                              Obx(
                                                () => Text(
                                                  '₹${controller.totalP.value}',
                                                  style: theme
                                                      .textTheme.bodyMedium
                                                      ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Delivery',
                                                style: theme
                                                    .textTheme.bodyMedium
                                                    ?.copyWith(
                                                  color: colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                              ),
                                              Text(
                                                'Calculated at next step',
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(
                                                  color: colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const Padding(
                                            padding: EdgeInsets.symmetric(
                                              vertical: 12,
                                            ),
                                            child: Divider(),
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Total',
                                                style: theme
                                                    .textTheme.titleMedium
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              Obx(
                                                () => Text(
                                                  '₹${controller.totalP.value}',
                                                  style: theme
                                                      .textTheme.titleLarge
                                                      ?.copyWith(
                                                    color: colorScheme.primary,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 14),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              minimumSize:
                                                  const Size.fromHeight(52),
                                              shape: const StadiumBorder(),
                                            ),
                                            onPressed: () => Get.to(
                                              () => ShippingDetails(),
                                            ),
                                            child: const Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text('Proceed to ship'),
                                                SizedBox(width: 8),
                                                Icon(
                                                  LucideIcons.arrowRight,
                                                  size: 18,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StepperBtn extends StatelessWidget {
  const _StepperBtn({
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
        width: 28,
        height: 28,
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
