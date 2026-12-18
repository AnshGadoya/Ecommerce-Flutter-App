import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emart_app/consts/consts.dart';
import 'package:emart_app/view/home_Screen/cart/component/cart_controller.dart';
import 'package:get/get.dart';

/// Manages saved delivery addresses in `users/<uid>/addresses` and syncs the
/// active selection with Home ("Deliver to") and Checkout (`CartController`).
class AddressController extends GetxController {
  final RxList<QueryDocumentSnapshot<Map<String, dynamic>>> addresses =
      <QueryDocumentSnapshot<Map<String, dynamic>>>[].obs;
  final RxString selectedId = ''.obs;
  final RxBool isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    _listenToAddresses();
  }

  CollectionReference<Map<String, dynamic>>? _addressCollection() {
    final uid = currentUser?.uid;
    if (uid == null || uid.isEmpty) return null;
    return firestore.collection(userController).doc(uid).collection('addresses');
  }

  void _listenToAddresses() {
    final col = _addressCollection();
    if (col == null) return;
    col.orderBy('createdAt', descending: true).snapshots().listen((snapshot) {
      addresses.assignAll(snapshot.docs);
      if (addresses.isEmpty) {
        selectedId.value = '';
        return;
      }
      final stillExists = addresses.any((d) => d.id == selectedId.value);
      if (!stillExists) {
        final defaultDoc = addresses.firstWhereOrNull(
          (d) => (d.data()['isDefault'] ?? false) == true,
        );
        selectAddress(defaultDoc ?? addresses.first);
      }
    });
  }

  QueryDocumentSnapshot<Map<String, dynamic>>? get selectedDoc {
    if (addresses.isEmpty) return null;
    return addresses.firstWhereOrNull((d) => d.id == selectedId.value) ??
        addresses.first;
  }

  String get shortDisplayAddress {
    final doc = selectedDoc;
    if (doc == null) return 'Add delivery address';
    final d = doc.data();
    final label = (d['label'] ?? 'Home').toString();
    final city = (d['city'] ?? '').toString().trim();
    final pin = (d['postalCode'] ?? '').toString().trim();
    if (city.isNotEmpty && pin.isNotEmpty) return '$label · $city, $pin';
    if (city.isNotEmpty) return '$label · $city';
    return '$label · ${d['address'] ?? ''}';
  }

  void selectAddress(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    selectedId.value = doc.id;
    final d = doc.data();
    if (Get.isRegistered<CartController>()) {
      final cart = Get.find<CartController>();
      cart.addressController.text = '${d['address'] ?? ''}';
      cart.cityController.text = '${d['city'] ?? ''}';
      cart.stateController.text = '${d['state'] ?? ''}';
      cart.postelcodeController.text = '${d['postalCode'] ?? ''}';
      cart.phoneController.text = '${d['phone'] ?? ''}';
    }
  }

  Future<bool> saveAddress({
    required String label,
    required String address,
    required String city,
    required String state,
    required String postalCode,
    required String phone,
    String fullName = '',
    String houseNo = '',
    String street = '',
    String landmark = '',
    double? lat,
    double? lng,
    bool isDefault = false,
  }) async {
    final col = _addressCollection();
    if (col == null) return false;
    isSaving(true);
    try {
      final makeDefault = isDefault || addresses.isEmpty;
      if (makeDefault && addresses.isNotEmpty) {
        for (final doc in addresses) {
          if ((doc.data()['isDefault'] ?? false) == true) {
            await doc.reference.update({'isDefault': false});
          }
        }
      }
      final docRef = await col.add({
        'label': label,
        'fullName': fullName.trim(),
        'houseNo': houseNo.trim(),
        'street': street.trim(),
        'landmark': landmark.trim(),
        'address': address.trim(),
        'city': city.trim(),
        'state': state.trim(),
        'postalCode': postalCode.trim(),
        'phone': phone.trim(),
        'lat': lat,
        'lng': lng,
        'isDefault': makeDefault,
        'createdAt': FieldValue.serverTimestamp(),
      });
      selectedId.value = docRef.id;
      return true;
    } finally {
      isSaving(false);
    }
  }

  Future<void> deleteAddress(String docId) async {
    final col = _addressCollection();
    if (col == null) return;
    await col.doc(docId).delete();
  }
}
