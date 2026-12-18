import 'dart:async';
import 'dart:convert';

import 'package:emart_app/consts/consts.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Structured result returned by [LocationPickerScreen].
class PickedLocationResult {
  const PickedLocationResult({
    required this.latLng,
    required this.title,
    required this.street,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.formattedAddress,
  });

  final LatLng latLng;
  final String title;
  final String street;
  final String city;
  final String state;
  final String postalCode;
  final String formattedAddress;
}

class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key, this.initialLatLng});

  final LatLng? initialLatLng;

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  LatLng _center = const LatLng(19.0760, 72.8777); // Default fallback (Mumbai)
  LatLng? _currentGps;
  Timer? _debounce;
  Timer? _searchDebounce;

  bool _isResolvingAddress = false;
  bool _isLocating = false;
  bool _isSearching = false;
  List<Map<String, dynamic>> _searchResults = [];

  String _title = 'Locating...';
  String _street = '';
  String _city = '';
  String _state = '';
  String _postalCode = '';
  String _formattedAddress = 'Move the map or tap Use current location';

  static const _headers = {
    'User-Agent': 'UrbanCartFlutterApp/1.0 (com.example.e_commerce)',
  };

  @override
  void initState() {
    super.initState();
    if (widget.initialLatLng != null) {
      _center = widget.initialLatLng!;
      _reverseGeocode(_center);
    } else {
      _goToCurrentLocation();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchDebounce?.cancel();
    _searchController.dispose();
    _searchFocus.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _goToCurrentLocation() async {
    setState(() => _isLocating = true);
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          VxToast.show(context, msg: 'Please enable GPS location services');
        }
        _reverseGeocode(_center);
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted) {
          VxToast.show(context, msg: 'Location permission denied');
        }
        _reverseGeocode(_center);
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      final target = LatLng(pos.latitude, pos.longitude);
      if (!mounted) return;
      setState(() {
        _currentGps = target;
        _center = target;
      });
      _mapController.move(target, 16.5);
      await _reverseGeocode(target);
    } catch (_) {
      if (mounted) {
        _reverseGeocode(_center);
      }
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  Future<void> _reverseGeocode(LatLng point) async {
    setState(() => _isResolvingAddress = true);
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse'
        '?lat=${point.latitude}&lon=${point.longitude}'
        '&format=json&addressdetails=1',
      );
      final res = await http
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final addr = (data['address'] as Map<String, dynamic>?) ?? {};
        _applyNominatimAddress(
          addr: addr,
          displayName: (data['display_name'] ?? '').toString(),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _title = 'Selected Pin';
          _formattedAddress =
              '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}';
        });
      }
    } finally {
      if (mounted) setState(() => _isResolvingAddress = false);
    }
  }

  void _applyNominatimAddress({
    required Map<String, dynamic> addr,
    required String displayName,
  }) {
    final road = (addr['road'] ??
            addr['pedestrian'] ??
            addr['suburb'] ??
            addr['neighbourhood'] ??
            '')
        .toString();
    final area = (addr['suburb'] ??
            addr['neighbourhood'] ??
            addr['village'] ??
            addr['town'] ??
            '')
        .toString();
    final city = (addr['city'] ??
            addr['town'] ??
            addr['village'] ??
            addr['state_district'] ??
            addr['county'] ??
            '')
        .toString();
    final state = (addr['state'] ?? '').toString();
    final postcode = (addr['postcode'] ?? '').toString().replaceAll(' ', '');

    final titleText = area.isNotEmpty
        ? area
        : (city.isNotEmpty ? city : 'Selected Location');
    final streetText = [road, if (area.isNotEmpty && area != road) area]
        .where((e) => e.isNotEmpty)
        .join(', ');

    final parts = [
      if (streetText.isNotEmpty) streetText,
      if (city.isNotEmpty) city,
      if (state.isNotEmpty) state,
      if (postcode.isNotEmpty) postcode,
    ];

    if (!mounted) return;
    setState(() {
      _title = titleText;
      _street = streetText;
      _city = city;
      _state = state;
      _postalCode = postcode;
      _formattedAddress =
          parts.isNotEmpty ? parts.join(', ') : displayName;
    });
  }

  void _onSearchChanged(String query) {
    _searchDebounce?.cancel();
    if (query.trim().length < 3) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 450), () async {
      setState(() => _isSearching = true);
      try {
        final uri = Uri.parse(
          'https://nominatim.openstreetmap.org/search'
          '?q=${Uri.encodeQueryComponent(query.trim())}'
          '&format=json&addressdetails=1&limit=5',
        );
        final res = await http
            .get(uri, headers: _headers)
            .timeout(const Duration(seconds: 8));
        if (res.statusCode == 200 && mounted) {
          final list = jsonDecode(res.body) as List<dynamic>;
          setState(() {
            _searchResults = list.cast<Map<String, dynamic>>();
          });
        }
      } catch (_) {
        // Ignore transient network errors while typing.
      } finally {
        if (mounted) setState(() => _isSearching = false);
      }
    });
  }

  void _selectSearchResult(Map<String, dynamic> item) {
    final lat = double.tryParse('${item['lat']}');
    final lon = double.tryParse('${item['lon']}');
    if (lat == null || lon == null) return;
    final target = LatLng(lat, lon);
    FocusScope.of(context).unfocus();
    setState(() {
      _searchResults = [];
      _center = target;
    });
    _mapController.move(target, 16.5);
    final addr = (item['address'] as Map<String, dynamic>?) ?? {};
    _applyNominatimAddress(
      addr: addr,
      displayName: (item['display_name'] ?? '').toString(),
    );
  }

  void _confirmLocation() {
    Get.back(
      result: PickedLocationResult(
        latLng: _center,
        title: _title,
        street: _street,
        city: _city,
        state: _state,
        postalCode: _postalCode,
        formattedAddress: _formattedAddress,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          // OpenStreetMap
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _center,
              initialZoom: 16.0,
              onPositionChanged: (camera, hasGesture) {
                _center = camera.center;
                if (hasGesture) {
                  _debounce?.cancel();
                  _debounce = Timer(const Duration(milliseconds: 550), () {
                    _reverseGeocode(_center);
                  });
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.e_commerce',
              ),
              if (_currentGps != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _currentGps!,
                      width: 24,
                      height: 24,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.blue.withValues(alpha: 0.25),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),

          // Center Pin + "Move the map to adjust pin" tooltip
          IgnorePointer(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C1C1E),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: const Text(
                      'Move the map to adjust pin',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Icon(
                    Icons.location_pin,
                    size: 46,
                    color: AppTheme.brandPrimary,
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),

          // Top Back + Search Bar + Results Dropdown
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Material(
                        color: colorScheme.surfaceContainerLowest,
                        shape: const CircleBorder(),
                        elevation: 2,
                        child: InkWell(
                          onTap: () => Get.back(),
                          customBorder: const CircleBorder(),
                          child: const SizedBox(
                            width: 44,
                            height: 44,
                            child: Icon(LucideIcons.arrowLeft, size: 20),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Material(
                          color: colorScheme.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          elevation: 2,
                          child: TextField(
                            controller: _searchController,
                            focusNode: _searchFocus,
                            onChanged: _onSearchChanged,
                            decoration: InputDecoration(
                              hintText: 'Search area, street or landmark',
                              prefixIcon: const Icon(
                                LucideIcons.search,
                                size: 19,
                              ),
                              suffixIcon: _isSearching
                                  ? const Padding(
                                      padding: EdgeInsets.all(12),
                                      child: SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      ),
                                    )
                                  : (_searchController.text.isNotEmpty
                                      ? IconButton(
                                          onPressed: () {
                                            _searchController.clear();
                                            setState(() => _searchResults = []);
                                          },
                                          icon: const Icon(
                                            LucideIcons.x,
                                            size: 18,
                                          ),
                                        )
                                      : null),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              filled: false,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_searchResults.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 8, left: 54),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        itemCount: _searchResults.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final item = _searchResults[index];
                          return ListTile(
                            dense: true,
                            leading: Icon(
                              LucideIcons.mapPin,
                              size: 18,
                              color: colorScheme.primary,
                            ),
                            title: Text(
                              '${item['display_name'] ?? ''}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onTap: () => _selectSearchResult(item),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Bottom Delivery Location Card + "Use current location" button
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 16, bottom: 12),
                  child: Material(
                    color: colorScheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    elevation: 3,
                    child: InkWell(
                      onTap: _isLocating ? null : _goToCurrentLocation,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_isLocating)
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: colorScheme.primary,
                                ),
                              )
                            else
                              Icon(
                                LucideIcons.locateFixed,
                                size: 17,
                                color: colorScheme.primary,
                              ),
                            const SizedBox(width: 8),
                            Text(
                              'Use current location',
                              style: theme.textTheme.labelLarge?.copyWith(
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
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(
                    20,
                    12,
                    20,
                    MediaQuery.of(context).padding.bottom + 16,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerLowest,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.10),
                        blurRadius: 20,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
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
                      const SizedBox(height: 14),
                      Text(
                        'Delivery location',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color:
                                  colorScheme.primary.withValues(alpha: 0.12),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.md),
                            ),
                            child: Icon(
                              LucideIcons.mapPin,
                              size: 20,
                              color: colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _isResolvingAddress
                                      ? 'Fetching address...'
                                      : _title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _formattedAddress,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () => _searchFocus.requestFocus(),
                            child: Text(
                              'Change',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          shape: const StadiumBorder(),
                        ),
                        onPressed:
                            _isResolvingAddress ? null : _confirmLocation,
                        child: const Text('Confirm location'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
