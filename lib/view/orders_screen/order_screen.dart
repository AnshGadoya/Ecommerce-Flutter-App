import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emart_app/Widget_common/app_cached_image.dart';
import 'package:emart_app/consts/consts.dart';
import 'package:emart_app/firebase/services/firestore_services.dart';
import 'package:emart_app/view/orders_screen/order_detail_screen.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class OrderScreen extends StatelessWidget {
  const OrderScreen({super.key});

  ({String label, Color color}) _resolveStatus(QueryDocumentSnapshot doc) {
    final map = doc.data() as Map<String, dynamic>? ?? {};
    if (map['order_delivered'] == true) {
      return (label: 'Delivered', color: const Color(0xFF16A34A));
    }
    if (map['order_on_delivery'] == true) {
      return (label: 'On Delivery', color: const Color(0xFF2563EB));
    }
    if (map['order_confirmed'] == true) {
      return (label: 'Confirmed', color: const Color(0xFFD97706));
    }
    return (label: 'Placed', color: AppTheme.brandPrimary);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot>(
          stream: FireStoreServices.getAllOrders(),
          builder: (context, snapshot) {
            final data = snapshot.hasData
                ? snapshot.data!.docs
                : <QueryDocumentSnapshot>[];

            return Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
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
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'History',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              'My Orders',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (snapshot.hasData && data.isNotEmpty)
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
                            '${data.length} ${data.length == 1 ? 'order' : 'orders'}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Body
                Expanded(
                  child: !snapshot.hasData
                      ? Center(
                          child: CircularProgressIndicator(
                            color: colorScheme.primary,
                          ),
                        )
                      : data.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 72,
                                    height: 72,
                                    decoration: BoxDecoration(
                                      color: colorScheme.primary
                                          .withValues(alpha: 0.10),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      LucideIcons.package,
                                      size: 32,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    'No orders yet',
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Your placed orders will appear here',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.separated(
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.all(AppSpacing.md),
                              itemCount: data.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final doc = data[index];
                                final map =
                                    doc.data() as Map<String, dynamic>? ?? {};
                                final status = _resolveStatus(doc);
                                final ordersList = map['orders'] as List?;
                                final itemCount = ordersList?.length ?? 0;
                                final paymentMethod =
                                    '${map['payment_method'] ?? ''}';
                                final firstItem = (ordersList != null &&
                                        ordersList.isNotEmpty)
                                    ? ordersList.first as Map<String, dynamic>?
                                    : null;
                                final firstTitle =
                                    '${firstItem?['title'] ?? 'Order #${map['order_code'] ?? ''}'}';
                                final displayTitle = itemCount > 1
                                    ? '$firstTitle + ${itemCount - 1} more'
                                    : firstTitle;
                                final thumbUrl = '${firstItem?['img'] ?? ''}';

                                return Material(
                                  color: colorScheme.surfaceContainerLowest,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.xl),
                                  child: InkWell(
                                    onTap: () => Get.to(
                                      () => OrderDetailscreen(data: doc),
                                    ),
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.xl),
                                    child: Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.xl,
                                        ),
                                        border: Border.all(
                                          color: colorScheme.outlineVariant,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 56,
                                            height: 56,
                                            decoration: BoxDecoration(
                                              color: status.color
                                                  .withValues(alpha: 0.12),
                                              borderRadius:
                                                  BorderRadius.circular(
                                                AppRadius.md,
                                              ),
                                            ),
                                            clipBehavior: Clip.antiAlias,
                                            child: thumbUrl.isNotEmpty
                                                ? AppCachedImage(
                                                    imageUrl: thumbUrl,
                                                    width: 56,
                                                    height: 56,
                                                    fit: BoxFit.cover,
                                                  )
                                                : Icon(
                                                    LucideIcons.packageCheck,
                                                    size: 24,
                                                    color: status.color,
                                                  ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  displayTitle,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: theme
                                                      .textTheme.titleSmall
                                                      ?.copyWith(
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                                const SizedBox(height: 5),
                                                Row(
                                                  children: [
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 8,
                                                        vertical: 2,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: status.color
                                                            .withValues(
                                                          alpha: 0.12,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                          AppRadius.pill,
                                                        ),
                                                      ),
                                                      child: Text(
                                                        status.label,
                                                        style: theme.textTheme
                                                            .labelSmall
                                                            ?.copyWith(
                                                          color: status.color,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Flexible(
                                                      child: Text(
                                                        '#${map['order_code'] ?? ''}${paymentMethod.isNotEmpty ? ' · $paymentMethod' : ''}',
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: theme
                                                            .textTheme.bodySmall
                                                            ?.copyWith(
                                                          color: colorScheme
                                                              .onSurfaceVariant,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              Text(
                                                '₹${map['total_amount'] ?? 0}',
                                                style: theme
                                                    .textTheme.titleSmall
                                                    ?.copyWith(
                                                  color: colorScheme.primary,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Icon(
                                                LucideIcons.chevronRight,
                                                size: 16,
                                                color: colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                )
                                    .animate(
                                      delay: Duration(
                                        milliseconds: (index % 6) * 40,
                                      ),
                                    )
                                    .fadeIn(duration: 240.ms)
                                    .slideY(begin: 0.04, end: 0);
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
