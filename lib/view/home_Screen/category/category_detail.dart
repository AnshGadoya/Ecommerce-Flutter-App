import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emart_app/Widget_common/product_card.dart';
import 'package:emart_app/consts/consts.dart';
import 'package:emart_app/controller/product_controller.dart';
import 'package:emart_app/firebase/services/firestore_services.dart';
import 'package:emart_app/view/home_Screen/category/item_detail.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shimmer/shimmer.dart';

class CategoryDetail extends StatefulWidget {
  final String? title;
  const CategoryDetail({super.key, required this.title});

  @override
  State<CategoryDetail> createState() => _CategoryDetailState();
}

class _CategoryDetailState extends State<CategoryDetail> {
  final ProductController controller = Get.find<ProductController>();
  late Stream<QuerySnapshot> _productStream;
  String? _selectedSubCat;

  @override
  void initState() {
    super.initState();
    // Ensure subcategories are populated even when opened directly from Home.
    if (controller.subCat.isEmpty && widget.title != null) {
      controller.getSubCategory(widget.title);
    }
    _switchCategory(widget.title);
  }

  void _switchCategory(String? title) {
    if (title != null && controller.subCat.contains(title)) {
      _selectedSubCat = title;
      _productStream = FireStoreServices.subCategoryProduct(title);
    } else {
      _selectedSubCat = null;
      _productStream = FireStoreServices.getProduct(widget.title);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final subCats = controller.subCat;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Modern Header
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
                          border: Border.all(color: colorScheme.outlineVariant),
                        ),
                        child: const Icon(LucideIcons.arrowLeft, size: 18),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.title ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Subcategory Filter Chips
            if (subCats.isNotEmpty)
              SizedBox(
                height: 44,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  scrollDirection: Axis.horizontal,
                  itemCount: subCats.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final isAll = index == 0;
                    final label = isAll ? 'All' : '${subCats[index - 1]}';
                    final isSelected =
                        isAll ? _selectedSubCat == null : _selectedSubCat == label;

                    return ChoiceChip(
                      label: Text(label),
                      selected: isSelected,
                      showCheckmark: false,
                      selectedColor: colorScheme.primary,
                      backgroundColor: colorScheme.surfaceContainerLowest,
                      side: BorderSide(
                        color: isSelected
                            ? colorScheme.primary
                            : colorScheme.outlineVariant,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      labelStyle: theme.textTheme.labelLarge?.copyWith(
                        color: isSelected
                            ? Colors.white
                            : colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) {
                        setState(() {
                          _switchCategory(isAll ? widget.title : label);
                        });
                      },
                    );
                  },
                ),
              ),

            const SizedBox(height: 12),

            // Product Grid
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _productStream,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const _CategoryDetailShimmer();
                  }

                  final data = snapshot.data!.docs;
                  if (data.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color:
                                  colorScheme.primary.withValues(alpha: 0.10),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              LucideIcons.packageOpen,
                              size: 32,
                              color: colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'No products found',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Try another subcategory or check back later',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return GridView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      0,
                      AppSpacing.md,
                      AppSpacing.lg,
                    ),
                    itemCount: data.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      mainAxisExtent: 230,
                    ),
                    itemBuilder: (context, index) {
                      final doc = data[index];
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
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryDetailShimmer extends StatelessWidget {
  const _CategoryDetailShimmer();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? const Color(0xFF232834) : const Color(0xFFE5E7EB);
    final highlight =
        isDark ? const Color(0xFF2F3646) : const Color(0xFFF3F4F6);

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      itemCount: 4,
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
    );
  }
}
