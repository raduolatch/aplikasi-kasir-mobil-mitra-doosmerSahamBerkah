import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'controllers/auth_controller.dart';
import 'controllers/kasir_controller.dart';
import 'controllers/settings_controller.dart';
import 'controllers/transaction_controller.dart';
import 'utils/app_routes.dart';
import 'utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  await initializeDateFormatting('id_ID');

  runApp(const DoorsmeerApp());
}

class DoorsmeerApp extends StatelessWidget {
  const DoorsmeerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Doorsmeer POS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      initialBinding: AppBindings(),
      initialRoute: AppRoutes.login,
      getPages: AppRoutes.pages,
    );
  }
}

class AppBindings extends Bindings {
  @override
  void dependencies() {
    Get.put(AuthController(), permanent: true);
    Get.put(TransactionController(), permanent: true);
    Get.put(SettingsController(), permanent: true);
    Get.put(KasirController(), permanent: true);
  }
}
