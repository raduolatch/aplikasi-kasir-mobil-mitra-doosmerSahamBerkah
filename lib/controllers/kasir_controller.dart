import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/transaction_controller.dart';
import '../models/transaction_model.dart';
import '../models/vehicle_data.dart';
import '../utils/formatter.dart';

class TambahanItem {
  String nama;
  double harga;

  TambahanItem({
    this.nama = '',
    this.harga = 0,
  });
}

class KasirController extends GetxController {
  static KasirController get to => Get.find<KasirController>();

  final platCtrl = TextEditingController();
  final merkCtrl = TextEditingController();
  final discCtrl = TextEditingController();
  final cashCtrl = TextEditingController();

  final customNamaCtrl = TextEditingController();
  final customHargaCtrl = TextEditingController();

  final selVtype = Rxn<VehicleType>();
  final selWash = RxnString();
  final selExtras = <String>[].obs;
  final selKarpet = RxnString();
  final hiaceType = RxnString();
  final tambahan = <TambahanItem>[].obs;

  final customVehicleName = ''.obs;
  final customVehiclePrice = 0.0.obs;

  final payMode = 'Tunai'.obs;

  bool get isCustomVehicle => selVtype.value?.id == 'custom-manual';

  @override
  void onInit() {
    super.onInit();

    platCtrl.addListener(_refresh);
    merkCtrl.addListener(_refresh);
    discCtrl.addListener(_refresh);
    cashCtrl.addListener(_refresh);
  }

  void _refresh() {
    update();
  }

  double get basePrice {
    final vehicle = selVtype.value;

    if (vehicle == null) return 0;

    if (isCustomVehicle) {
      return customVehiclePrice.value;
    }

    final wash = selWash.value;

    if (wash == null) return 0;

    if (vehicle.isSpecial) {
      final selectedHiaceType = hiaceType.value;

      if (selectedHiaceType == null) return 0;

      return vehicle.hargaSpecial?[selectedHiaceType] ?? 0;
    }

    if (wash == 'hidraulik') {
      return vehicle.hidraulik ?? 0;
    }

    return vehicle.nonHidraulik ?? 0;
  }

  double get karpetPrice {
    if (selKarpet.value == 'kecil') {
      return kKarpetKecil;
    }

    if (selKarpet.value == 'besar') {
      return kKarpetBesar;
    }

    return 0;
  }

  double get extrasPrice {
    return selExtras.fold<double>(0, (sum, id) {
      final extra = kExtras.firstWhereOrNull(
        (item) => item.id == id,
      );

      return sum + (extra?.harga ?? 0);
    });
  }

  double get tambahanPrice {
    return tambahan.fold<double>(
      0,
      (sum, item) => sum + item.harga,
    );
  }

  double get subtotal {
    return basePrice + karpetPrice + extrasPrice + tambahanPrice;
  }

  double get disc {
    return Fmt.parseMoney(discCtrl.text);
  }

  double get total {
    return (subtotal - disc).clamp(0, double.infinity).toDouble();
  }

  double get cashIn {
    return Fmt.parseMoney(cashCtrl.text);
  }

  double get kembalian {
    return cashIn - total;
  }

  String get washLabel {
    final vehicle = selVtype.value;

    if (vehicle == null) return '';

    if (isCustomVehicle) {
      return 'Harga Manual';
    }

    final wash = selWash.value;

    if (wash == null) return '';

    if (vehicle.id == 'hiace') {
      final typeLabel =
          hiaceType.value == 'premium' ? 'Premium' : 'Commuter';

      return 'Body Only ($typeLabel)';
    }

    return wash == 'hidraulik'
        ? 'Hidraulik (Cuci Kolong)'
        : 'Non Hidraulik (Body Only)';
  }

  List<TxItem> get orderItems {
    final vehicle = selVtype.value;

    if (vehicle == null) return [];

    if (!isCustomVehicle && selWash.value == null) {
      return [];
    }

    final items = <TxItem>[
      TxItem(
        ikon: vehicle.ikon,
        nama: isCustomVehicle
            ? '${vehicle.nama} — Harga Manual'
            : '${vehicle.nama} — $washLabel',
        harga: basePrice,
      ),
    ];

    if (selKarpet.value != null) {
      final isKecil = selKarpet.value == 'kecil';

      items.add(
        TxItem(
          ikon: isKecil ? '🔲' : '⬜',
          nama: 'Cuci Karpet ${isKecil ? 'Kecil' : 'Besar'}',
          harga: karpetPrice,
        ),
      );
    }

    for (final id in selExtras) {
      final extra = kExtras.firstWhereOrNull(
        (item) => item.id == id,
      );

      if (extra != null) {
        items.add(
          TxItem(
            ikon: extra.ikon,
            nama: extra.nama,
            harga: extra.harga,
          ),
        );
      }
    }

    for (final item in tambahan) {
      final nama = item.nama.trim();

      if (nama.isNotEmpty || item.harga > 0) {
        items.add(
          TxItem(
            ikon: '➕',
            nama: nama.isEmpty ? 'Biaya Tambahan' : nama,
            harga: item.harga,
          ),
        );
      }
    }

    return items;
  }

  void selectVtype(VehicleType vehicle) {
    customVehicleName.value = '';
    customVehiclePrice.value = 0;

    customNamaCtrl.clear();
    customHargaCtrl.clear();

    selVtype.value = vehicle;
    selWash.value = null;
    hiaceType.value = null;

    if (!vehicle.bisaHidraulik && vehicle.bisaNon) {
      selWash.value = 'non-hidraulik';
    } else if (vehicle.bisaHidraulik && !vehicle.bisaNon) {
      selWash.value = 'hidraulik';
    }

    update();
  }

  bool selectCustomVehicle({
    required String nama,
    required double harga,
  }) {
    final cleanNama = nama.trim();

    if (cleanNama.isEmpty) {
      Get.snackbar(
        'Gagal',
        'Jenis kendaraan custom wajib diisi',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }

    if (harga <= 0) {
      Get.snackbar(
        'Gagal',
        'Harga kendaraan custom harus lebih dari 0',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }

    customVehicleName.value = cleanNama;
    customVehiclePrice.value = harga;

    selVtype.value = VehicleType(
      id: 'custom-manual',
      ikon: '🚘',
      nama: cleanNama,
      contoh: 'Kendaraan custom dari kasir',
      bisaHidraulik: false,
      bisaNon: false,
      catatan: 'Harga ditentukan manual oleh kasir',
    );

    selWash.value = 'custom';
    hiaceType.value = null;

    update();

    return true;
  }

  void setWash(String type) {
    if (isCustomVehicle) return;

    selWash.value = type;
    update();
  }

  void toggleExtra(String id) {
    if (selExtras.contains(id)) {
      selExtras.remove(id);
    } else {
      selExtras.add(id);
    }

    update();
  }

  void toggleKarpet(String type) {
    selKarpet.value = selKarpet.value == type ? null : type;
    update();
  }

  void addTambahan() {
    tambahan.add(TambahanItem());
    update();
  }

  void removeTambahan(int index) {
    if (index < 0 || index >= tambahan.length) return;

    tambahan.removeAt(index);
    update();
  }

  void refreshTambahan() {
    tambahan.refresh();
    update();
  }

  void setPayMode(String mode) {
    payMode.value = mode;

    if (mode != 'Tunai') {
      cashCtrl.clear();
    }

    update();
  }

  Future<TransactionModel?> prosesTx() async {
    final plat = platCtrl.text.trim().toUpperCase();

    if (plat.isEmpty) {
      Get.snackbar(
        'Error',
        'Plat nomor wajib diisi',
        snackPosition: SnackPosition.BOTTOM,
      );
      return null;
    }

    if (selVtype.value == null) {
      Get.snackbar(
        'Error',
        'Pilih jenis kendaraan',
        snackPosition: SnackPosition.BOTTOM,
      );
      return null;
    }

    if (isCustomVehicle && customVehiclePrice.value <= 0) {
      Get.snackbar(
        'Error',
        'Harga kendaraan custom belum valid',
        snackPosition: SnackPosition.BOTTOM,
      );
      return null;
    }

    if (!isCustomVehicle && selWash.value == null) {
      Get.snackbar(
        'Error',
        'Pilih jenis cuci',
        snackPosition: SnackPosition.BOTTOM,
      );
      return null;
    }

    if (selVtype.value?.id == 'hiace' && hiaceType.value == null) {
      Get.snackbar(
        'Error',
        'Pilih tipe Hiace',
        snackPosition: SnackPosition.BOTTOM,
      );
      return null;
    }

    if (total <= 0) {
      Get.snackbar(
        'Error',
        'Total transaksi harus lebih dari 0',
        snackPosition: SnackPosition.BOTTOM,
      );
      return null;
    }

    if (payMode.value == 'Tunai' && cashIn < total) {
      Get.snackbar(
        'Error',
        'Pembayaran kurang',
        snackPosition: SnackPosition.BOTTOM,
      );
      return null;
    }

    final now = DateTime.now();
    final kasir =
        AuthController.to.currentUser.value?.username ?? 'kasir';
    final txCtrl = TransactionController.to;
    final vehicle = selVtype.value!;

    final transaction = TransactionModel(
      id: txCtrl.generateId(),
      tanggal: Fmt.dateLocal(now),
      waktu: Fmt.time(now),
      kasir: kasir,
      plat: plat,
      merk: merkCtrl.text.trim(),
      vtypeId: vehicle.id,
      vtypeNama: vehicle.nama,
      washType: isCustomVehicle
          ? 'custom'
          : (selWash.value ?? ''),
      washLabel: washLabel,
      items: orderItems,
      subtotal: subtotal,
      disc: disc,
      total: total,
      bayar: payMode.value == 'Tunai' ? cashIn : total,
      kembalian:
          payMode.value == 'Tunai' ? kembalian : 0,
      metode: payMode.value,
      ts: now.millisecondsSinceEpoch,
    );

    await txCtrl.addTransaction(transaction);

    return transaction;
  }

  void reset() {
    platCtrl.clear();
    merkCtrl.clear();
    discCtrl.clear();
    cashCtrl.clear();

    customNamaCtrl.clear();
    customHargaCtrl.clear();

    selVtype.value = null;
    selWash.value = null;
    selExtras.clear();
    selKarpet.value = null;
    hiaceType.value = null;
    tambahan.clear();

    customVehicleName.value = '';
    customVehiclePrice.value = 0;

    payMode.value = 'Tunai';

    update();
  }

  @override
  void onClose() {
    platCtrl.removeListener(_refresh);
    merkCtrl.removeListener(_refresh);
    discCtrl.removeListener(_refresh);
    cashCtrl.removeListener(_refresh);

    platCtrl.dispose();
    merkCtrl.dispose();
    discCtrl.dispose();
    cashCtrl.dispose();

    customNamaCtrl.dispose();
    customHargaCtrl.dispose();

    super.onClose();
  }
}