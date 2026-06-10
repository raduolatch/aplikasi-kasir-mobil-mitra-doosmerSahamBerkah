import 'package:get/get.dart';
import '../screens/login_screen.dart';
import '../screens/kasir/kasir_screen.dart';
import '../screens/admin/admin_shell.dart';

class AppRoutes {
  static const login = '/login';
  static const kasir = '/kasir';
  static const admin = '/admin';

  static final pages = [
    GetPage(name: login, page: () => const LoginScreen()),
    GetPage(name: kasir, page: () => const KasirScreen()),
    GetPage(name: admin, page: () => const AdminShell()),
  ];
}
