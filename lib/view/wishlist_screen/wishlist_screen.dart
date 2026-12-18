import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emart_app/Widget_common/app_cached_image.dart';
import 'package:emart_app/consts/consts.dart';
import 'package:emart_app/firebase/services/firestore_services.dart';
import 'package:emart_app/view/home_Screen/category/item_detail.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final photoBg = isDark ? const Color(0xFF232834) : const Color(0xFFF1ECE7);

    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot>(
          stream: FireStoreServices.getWishlist(),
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
                              'Saved items',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              'My Wishlist',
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
                            '${data.length} saved',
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
                                      LucideIcons.heart,
                                      size: 32,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    'Your wishlist is empty',
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Tap the heart on any product to save it',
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
                                final images = doc['p_images'] as List?;
                                final imageUrl =
                                    (images != null && images.isNotEmpty)
                                        ? '${images[0]}'
                                        : '';

                                return Material(
                                  color: colorScheme.surfaceContainerLowest,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.xl),
                                  child: InkWell(
                                    onTap: () => Get.to(
                                      () => ItemDetails(
                                        title: '${doc['p_name']}',
                                        data: doc,
                                      ),
                                    ),
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.xl),
                                    child: Container(
                                      padding: const EdgeInsets.all(12),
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
                                              imageUrl: imageUrl,
                                              width: 82,
                                              height: 82,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  '${doc['p_name']}',
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: theme
                                                      .textTheme.titleSmall
                                                      ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                const SizedBox(height: 6),
                                                Text(
                                                  '₹${doc['p_prices']}',
                                                  style: theme
                                                      .textTheme.titleMedium
                                                      ?.copyWith(
                                                    color: colorScheme.primary,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Material(
                                            color: colorScheme.primary
                                                .withValues(alpha: 0.10),
                                            shape: const CircleBorder(),
                                            child: InkWell(
                                              onTap: () async {
                                                final uid = currentUser?.uid;
                                                if (uid == null) return;
                                                await firestore
                                                    .collection(
                                                      productCollection,
                                                    )
                                                    .doc(doc.id)
                                                    .set({
                                                  'p_wishlist':
                                                      FieldValue.arrayRemove(
                                                    [uid],
                                                  ),
                                                }, SetOptions(merge: true));
                                              },
                                              customBorder:
                                                  const CircleBorder(),
                                              child: SizedBox(
                                                width: 40,
                                                height: 40,
                                                child: Icon(
                                                  Icons.favorite,
                                                  size: 20,
                                                  color: colorScheme.primary,
                                                ),
                                              ),
                                            ),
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
