import 'package:emart_app/consts/consts.dart';
import 'package:emart_app/controller/address_controller.dart';
import 'package:emart_app/view/home_Screen/profile/add_address_screen.dart';
import 'package:emart_app/view/home_Screen/profile/location_picker_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Opens the OpenStreetMap picker and then the full AddAddressScreen.
Future<void> openAddAddressFlow() async {
  final picked = await Get.to<PickedLocationResult>(
    () => const LocationPickerScreen(),
  );
  if (picked != null) {
    await Get.to(() => AddAddressScreen(initialLocation: picked));
  }
}
Future<void> showAddAddressSheet(
  BuildContext context,
  AddressController controller,
) {
  final addressCtrl = TextEditingController();
  final cityCtrl = TextEditingController();
  final stateCtrl = TextEditingController();
  final pinCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  String selectedLabel = 'Home';
  const labels = ['Home', 'Work', 'Other'];

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) {
      final theme = Theme.of(sheetCtx);
      final colorScheme = theme.colorScheme;
      final bottomInset = MediaQuery.of(sheetCtx).viewInsets.bottom;

      return StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Container(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              14,
              AppSpacing.md,
              bottomInset + AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLowest,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Add New Address',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: labels.map((label) {
                      final active = selectedLabel == label;
                      return ChoiceChip(
                        label: Text(label),
                        selected: active,
                        showCheckmark: false,
                        selectedColor: colorScheme.primary,
                        backgroundColor: colorScheme.surface,
                        side: BorderSide(
                          color: active
                              ? colorScheme.primary
                              : colorScheme.outlineVariant,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        labelStyle: theme.textTheme.labelMedium?.copyWith(
                          color: active ? Colors.white : colorScheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                        onSelected: (_) {
                          setSheetState(() => selectedLabel = label);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: addressCtrl,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'House no, street, area',
                      prefixIcon: Icon(LucideIcons.mapPin, size: 19),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: cityCtrl,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            hintText: 'City',
                            prefixIcon: Icon(LucideIcons.building2, size: 19),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: stateCtrl,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            hintText: 'State',
                            prefixIcon: Icon(LucideIcons.map, size: 19),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: pinCtrl,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6),
                          ],
                          decoration: const InputDecoration(
                            hintText: 'PIN (6 digits)',
                            prefixIcon: Icon(LucideIcons.hash, size: 19),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: phoneCtrl,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.done,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(10),
                          ],
                          decoration: const InputDecoration(
                            hintText: 'Phone (10 digits)',
                            prefixIcon: Icon(LucideIcons.phone, size: 19),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Obx(
                    () => ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        shape: const StadiumBorder(),
                      ),
                      onPressed: controller.isSaving.value
                          ? null
                          : () async {
                              if (addressCtrl.text.trim().isEmpty ||
                                  cityCtrl.text.trim().isEmpty) {
                                VxToast.show(
                                  sheetCtx,
                                  msg: 'Please enter address and city',
                                );
                                return;
                              }
                              if (pinCtrl.text.trim().length != 6) {
                                VxToast.show(
                                  sheetCtx,
                                  msg: 'Pin code must be 6 digits',
                                );
                                return;
                              }
                              if (phoneCtrl.text.trim().length != 10) {
                                VxToast.show(
                                  sheetCtx,
                                  msg: 'Mobile No must be 10 digits',
                                );
                                return;
                              }
                              final ok = await controller.saveAddress(
                                label: selectedLabel,
                                address: addressCtrl.text,
                                city: cityCtrl.text,
                                state: stateCtrl.text,
                                postalCode: pinCtrl.text,
                                phone: phoneCtrl.text,
                              );
                              if (ok && sheetCtx.mounted) {
                                Navigator.pop(sheetCtx);
                                VxToast.show(context, msg: 'Address saved');
                              }
                            },
                      child: controller.isSaving.value
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Save Address'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

class SavedAddressesScreen extends StatelessWidget {
  SavedAddressesScreen({super.key, this.popOnSelect = true});

  final bool popOnSelect;
  final AddressController controller = Get.put(AddressController());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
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
                          border: Border.all(color: colorScheme.outlineVariant),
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
                          'Delivery',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          'Saved Addresses',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Saved Addresses List
            Expanded(
              child: Obx(() {
                final items = controller.addresses;
                if (items.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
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
                              LucideIcons.mapPin,
                              size: 32,
                              color: colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'No saved addresses yet',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Add your home or work address for faster checkout',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final doc = items[index];
                    final data = doc.data();
                    final isSelected = controller.selectedId.value == doc.id;
                    final label = '${data['label'] ?? 'Home'}';
                    final addr = '${data['address'] ?? ''}';
                    final city = '${data['city'] ?? ''}';
                    final state = '${data['state'] ?? ''}';
                    final pin = '${data['postalCode'] ?? ''}';
                    final phone = '${data['phone'] ?? ''}';

                    return Material(
                      color: colorScheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(AppRadius.xl),
                      child: InkWell(
                        onTap: () {
                          controller.selectAddress(doc);
                          if (popOnSelect) Get.back();
                        },
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppRadius.xl),
                            border: Border.all(
                              color: isSelected
                                  ? colorScheme.primary
                                  : colorScheme.outlineVariant,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: colorScheme.primary
                                      .withValues(alpha: 0.10),
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.md),
                                ),
                                child: Icon(
                                  label == 'Work'
                                      ? LucideIcons.briefcase
                                      : LucideIcons.mapPin,
                                  size: 19,
                                  color: colorScheme.primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: colorScheme.primary
                                                .withValues(alpha: 0.10),
                                            borderRadius: BorderRadius.circular(
                                              AppRadius.pill,
                                            ),
                                          ),
                                          child: Text(
                                            label,
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color: colorScheme.primary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        if (isSelected) ...[
                                          const SizedBox(width: 8),
                                          Text(
                                            'Selected',
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color: colorScheme.primary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      addr,
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '$city${state.isNotEmpty ? ', $state' : ''} - $pin',
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Phone: $phone',
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () =>
                                    controller.deleteAddress(doc.id),
                                icon: Icon(
                                  LucideIcons.trash2,
                                  size: 18,
                                  color: colorScheme.error,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                        .animate(
                          delay: Duration(milliseconds: (index % 6) * 40),
                        )
                        .fadeIn(duration: 220.ms);
                  },
                );
              }),
            ),

            // Add New Address Button
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  shape: const StadiumBorder(),
                ),
                onPressed: openAddAddressFlow,
                icon: const Icon(LucideIcons.plus, size: 18),
                label: const Text('Add New Address'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
