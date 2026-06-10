import 'package:get/get.dart';
import '../models/settings_model.dart';
import '../services/storage_service.dart';

class SettingsController extends GetxController {
  static SettingsController get to => Get.find();

  final settings = SettingsModel().obs;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    final raw = await StorageService.loadSettings();
    if (raw.isNotEmpty) {
      settings.value = SettingsModel.fromJson(raw);
    }
  }

  Future<void> save(SettingsModel updated) async {
    settings.value = updated;
    await StorageService.saveSettings(updated.toJson());
    Get.snackbar('Tersimpan', 'Pengaturan berhasil disimpan',
        snackPosition: SnackPosition.BOTTOM);
  }
}
