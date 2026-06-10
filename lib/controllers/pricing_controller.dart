import 'package:get/get.dart';

import '../models/vehicle_data.dart';
import '../services/storage_service.dart';

class PricingController extends GetxController {
  static PricingController get to => Get.find<PricingController>();

  final vehicleTypes = <VehicleType>[...kVehicleTypes].obs;
  final extras = <ExtraService>[...kExtras].obs;

  final karpetKecil = kKarpetKecil.obs;
  final karpetBesar = kKarpetBesar.obs;

  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadPrices();
  }

  Future<void> loadPrices() async {
    if (isLoading.value) {
      return;
    }

    isLoading.value = true;

    try {
      final raw = await StorageService.loadPrices();

      if (raw.isEmpty) {
        return;
      }

      final vehiclesRaw = raw['vehicles'];
      final extrasRaw = raw['extras'];

      if (vehiclesRaw is List) {
        final loadedVehicles = vehiclesRaw
            .whereType<Map>()
            .map(
              (item) => VehicleType.fromJson(
                Map<String, dynamic>.from(item),
              ),
            )
            .where((item) => item.id.isNotEmpty)
            .toList();

        if (loadedVehicles.isNotEmpty) {
          vehicleTypes.assignAll(loadedVehicles);
        }
      }

      if (extrasRaw is List) {
        final loadedExtras = extrasRaw
            .whereType<Map>()
            .map(
              (item) => ExtraService.fromJson(
                Map<String, dynamic>.from(item),
              ),
            )
            .where((item) => item.id.isNotEmpty)
            .toList();

        if (loadedExtras.isNotEmpty) {
          extras.assignAll(loadedExtras);
        }
      }

      final savedKarpetKecil = raw['karpetKecil'];
      final savedKarpetBesar = raw['karpetBesar'];

      if (savedKarpetKecil is num) {
        karpetKecil.value = savedKarpetKecil.toDouble();
      }

      if (savedKarpetBesar is num) {
        karpetBesar.value = savedKarpetBesar.toDouble();
      }
    } catch (error) {
      Get.snackbar(
        'Error',
        'Gagal memuat daftar harga: $error',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> save() async {
    await StorageService.savePrices({
      'vehicles': vehicleTypes
          .where((item) => item.id != 'custom-manual')
          .map((item) => item.toJson())
          .toList(),
      'extras': extras
          .map((item) => item.toJson())
          .toList(),
      'karpetKecil': karpetKecil.value,
      'karpetBesar': karpetBesar.value,
    });
  }

  VehicleType? vehicleById(String id) {
    return vehicleTypes.firstWhereOrNull(
      (vehicle) => vehicle.id == id,
    );
  }

  ExtraService? extraById(String id) {
    return extras.firstWhereOrNull(
      (extra) => extra.id == id,
    );
  }

  Future<void> updateVehicle(
    String id, {
    double? hidraulik,
    double? nonHidraulik,
    Map<String, double>? hargaSpecial,
  }) async {
    final index = vehicleTypes.indexWhere(
      (vehicle) => vehicle.id == id,
    );

    if (index == -1) {
      return;
    }

    final oldVehicle = vehicleTypes[index];

    vehicleTypes[index] = oldVehicle.copyWith(
      hidraulik: hidraulik ?? oldVehicle.hidraulik,
      nonHidraulik:
          nonHidraulik ?? oldVehicle.nonHidraulik,
      hargaSpecial:
          hargaSpecial ?? oldVehicle.hargaSpecial,
    );

    vehicleTypes.refresh();
    await save();
  }

  Future<void> updateExtra(
    String id,
    double harga,
  ) async {
    if (harga < 0) {
      return;
    }

    final index = extras.indexWhere(
      (extra) => extra.id == id,
    );

    if (index == -1) {
      return;
    }

    extras[index] = extras[index].copyWith(
      harga: harga,
    );

    extras.refresh();
    await save();
  }

  Future<void> updateKarpet({
    double? kecil,
    double? besar,
  }) async {
    if (kecil != null && kecil >= 0) {
      karpetKecil.value = kecil;
    }

    if (besar != null && besar >= 0) {
      karpetBesar.value = besar;
    }

    await save();
  }

  Future<void> resetDefault() async {
    vehicleTypes.assignAll(kVehicleTypes);
    extras.assignAll(kExtras);

    karpetKecil.value = kKarpetKecil;
    karpetBesar.value = kKarpetBesar;

    await save();

    Get.snackbar(
      'Berhasil',
      'Daftar harga dikembalikan ke nilai awal',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}