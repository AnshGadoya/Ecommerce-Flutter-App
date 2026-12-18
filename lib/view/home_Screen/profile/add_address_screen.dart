import 'package:emart_app/consts/consts.dart';
import 'package:emart_app/controller/address_controller.dart';
import 'package:emart_app/controller/home_controlller.dart';
import 'package:emart_app/view/auth_screen/auth_widgets.dart';
import 'package:emart_app/view/home_Screen/profile/location_picker_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AddAddressScreen extends StatefulWidget {
  const AddAddressScreen({super.key, this.initialLocation});

  final PickedLocationResult? initialLocation;

  @override
  State<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  final AddressController addressController = Get.put(AddressController());
  final MapController _previewMapController = MapController();

  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _houseCtrl = TextEditingController();
  final TextEditingController _streetCtrl = TextEditingController();
  final TextEditingController _landmarkCtrl = TextEditingController();
  final TextEditingController _cityCtrl = TextEditingController();
  final TextEditingController _stateCtrl = TextEditingController();
  final TextEditingController _pinCtrl = TextEditingController();

  LatLng _pinnedLatLng = const LatLng(19.0760, 72.8777);
  String _summaryText = 'Tap "Change on map" to pick your location';
  String _label = 'Home';
  bool _isDefault = true;

  @override
  void initState() {
    super.initState();
    _prefillUserName();
    if (widget.initialLocation != null) {
      _applyLocation(widget.initialLocation!);
    }
  }

  Future<void> _prefillUserName() async {
    String name = '';
    if (Get.isRegistered<HomeController>()) {
      name = Get.find<HomeController>().userName.trim();
    }
    if (name.isEmpty) {
      name = auth.currentUser?.displayName?.trim() ?? '';
    }
    if (name.isEmpty && currentUser != null) {
      try {
        final doc = await firestore
            .collection(userController)
            .doc(currentUser!.uid)
            .get();
        if (doc.exists) {
          name = '${doc.data()?['name'] ?? ''}'.trim();
        }
      } catch (_) {}
    }
    if (mounted && name.isNotEmpty && _nameCtrl.text.isEmpty) {
      _nameCtrl.text = name;
    }
  }

  void _applyLocation(PickedLocationResult loc) {
    setState(() {
      _pinnedLatLng = loc.latLng;
      _summaryText = loc.formattedAddress;
      if (loc.street.isNotEmpty) _streetCtrl.text = loc.street;
      if (loc.city.isNotEmpty) _cityCtrl.text = loc.city;
      if (loc.state.isNotEmpty) _stateCtrl.text = loc.state;
      if (loc.postalCode.isNotEmpty) _pinCtrl.text = loc.postalCode;
    });
    try {
      _previewMapController.move(loc.latLng, 15.5);
    } catch (_) {}
  }

  Future<void> _changeOnMap() async {
    final result = await Get.to<PickedLocationResult>(
      () => LocationPickerScreen(initialLatLng: _pinnedLatLng),
    );
    if (result != null) {
      _applyLocation(result);
    }
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final fullName = _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final house = _houseCtrl.text.trim();
    final street = _streetCtrl.text.trim();
    final landmark = _landmarkCtrl.text.trim();
    final city = _cityCtrl.text.trim();
    final state = _stateCtrl.text.trim();
    final pin = _pinCtrl.text.trim();

    if (fullName.isEmpty) {
      VxToast.show(context, msg: 'Please enter receiver name');
      return;
    }
    if (phone.length != 10) {
      VxToast.show(context, msg: 'Mobile No must be 10 digits');
      return;
    }
    if (house.isEmpty && street.isEmpty) {
      VxToast.show(context, msg: 'Please enter house/flat or street');
      return;
    }
    if (city.isEmpty) {
      VxToast.show(context, msg: 'Please enter city');
      return;
    }
    if (pin.length != 6) {
      VxToast.show(context, msg: 'Pin code must be 6 digits');
      return;
    }

    final combinedAddress = [
      house,
      street,
      if (landmark.isNotEmpty) landmark,
    ].where((e) => e.isNotEmpty).join(', ');

    final ok = await addressController.saveAddress(
      label: _label,
      fullName: fullName,
      houseNo: house,
      street: street,
      landmark: landmark,
      address: combinedAddress,
      city: city,
      state: state,
      postalCode: pin,
      phone: phone,
      lat: _pinnedLatLng.latitude,
      lng: _pinnedLatLng.longitude,
      isDefault: _isDefault,
    );

    if (ok && mounted) {
      VxToast.show(context, msg: 'Address saved');
      Get.back(result: true);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _houseCtrl.dispose();
    _streetCtrl.dispose();
    _landmarkCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _pinCtrl.dispose();
    _previewMapController.dispose();
    super.dispose();
  }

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
                  Text(
                    'Add address',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),

            // Body
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  4,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Mini Map Preview + "Change on map" pill
                    Container(
                      height: 140,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                        border: Border.all(color: colorScheme.outlineVariant),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        children: [
                          IgnorePointer(
                            child: FlutterMap(
                              mapController: _previewMapController,
                              options: MapOptions(
                                initialCenter: _pinnedLatLng,
                                initialZoom: 15.5,
                              ),
                              children: [
                                TileLayer(
                                  urlTemplate:
                                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                  userAgentPackageName:
                                      'com.example.e_commerce',
                                ),
                                MarkerLayer(
                                  markers: [
                                    Marker(
                                      point: _pinnedLatLng,
                                      width: 40,
                                      height: 40,
                                      child: const Icon(
                                        Icons.location_pin,
                                        size: 38,
                                        color: AppTheme.brandPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            top: 10,
                            right: 10,
                            child: Material(
                              color: colorScheme.surfaceContainerLowest,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                              elevation: 2,
                              child: InkWell(
                                onTap: _changeOnMap,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.pill),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        LucideIcons.locateFixed,
                                        size: 15,
                                        color: colorScheme.primary,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Change on map',
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                          color: colorScheme.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          LucideIcons.mapPin,
                          size: 16,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _summaryText,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Form Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                        border: Border.all(color: colorScheme.outlineVariant),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Label('Full name'),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _nameCtrl,
                            textInputAction: TextInputAction.next,
                            decoration: authInputDecoration(
                              context,
                              hintText: "Receiver's name",
                              prefixIcon: LucideIcons.user,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _Label('Phone'),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _phoneCtrl,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            decoration: authInputDecoration(
                              context,
                              hintText: '10-digit mobile number',
                              prefixIcon: LucideIcons.smartphone,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _Label('House / flat no.'),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _houseCtrl,
                            textInputAction: TextInputAction.next,
                            decoration: authInputDecoration(
                              context,
                              hintText: 'Flat, floor, building',
                              prefixIcon: LucideIcons.house,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _Label('Street / area'),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _streetCtrl,
                            textInputAction: TextInputAction.next,
                            decoration: authInputDecoration(
                              context,
                              hintText: 'Street, locality',
                              prefixIcon: LucideIcons.route,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _Label('Landmark (optional)'),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _landmarkCtrl,
                            textInputAction: TextInputAction.next,
                            decoration: authInputDecoration(
                              context,
                              hintText: 'Near temple, mall, school',
                              prefixIcon: LucideIcons.flag,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _Label('City'),
                                    const SizedBox(height: 6),
                                    TextField(
                                      controller: _cityCtrl,
                                      textInputAction: TextInputAction.next,
                                      decoration: authInputDecoration(
                                        context,
                                        hintText: 'City',
                                        prefixIcon: LucideIcons.building2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _Label('State'),
                                    const SizedBox(height: 6),
                                    TextField(
                                      controller: _stateCtrl,
                                      textInputAction: TextInputAction.next,
                                      decoration: authInputDecoration(
                                        context,
                                        hintText: 'State',
                                        prefixIcon: LucideIcons.mapPin,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _Label('Postal code'),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _pinCtrl,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(6),
                            ],
                            decoration: authInputDecoration(
                              context,
                              hintText: '6-digit PIN code',
                              prefixIcon: LucideIcons.hash,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Save as chips
                    _Label('Save as'),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _SaveAsChip(
                          label: 'Home',
                          icon: LucideIcons.house,
                          selected: _label == 'Home',
                          onTap: () => setState(() => _label = 'Home'),
                        ),
                        const SizedBox(width: 10),
                        _SaveAsChip(
                          label: 'Work',
                          icon: LucideIcons.briefcase,
                          selected: _label == 'Work',
                          onTap: () => setState(() => _label = 'Work'),
                        ),
                        const SizedBox(width: 10),
                        _SaveAsChip(
                          label: 'Other',
                          icon: LucideIcons.tag,
                          selected: _label == 'Other',
                          onTap: () => setState(() => _label = 'Other'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Default Address Toggle
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: colorScheme.outlineVariant),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Make this my default address',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Used first at checkout',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _isDefault,
                            activeThumbColor: colorScheme.primary,
                            onChanged: (v) => setState(() => _isDefault = v),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Save Button
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Obx(
                () => ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: const StadiumBorder(),
                  ),
                  onPressed:
                      addressController.isSaving.value ? null : _save,
                  child: addressController.isSaving.value
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Save address'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
    );
  }
}

class _SaveAsChip extends StatelessWidget {
  const _SaveAsChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? colorScheme.primary
              : colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: selected ? colorScheme.primary : colorScheme.outlineVariant,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? Colors.white : colorScheme.onSurface,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: selected ? Colors.white : colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
