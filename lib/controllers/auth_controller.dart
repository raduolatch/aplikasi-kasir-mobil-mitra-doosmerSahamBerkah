import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';
import '../utils/app_routes.dart';

class AuthController extends GetxController {
  static AuthController get to => Get.find();

  final currentUser = Rxn<UserModel>();
  final users       = <UserModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    final raw = await StorageService.loadUsers();
    users.assignAll(raw.map(UserModel.fromJson));
  }

  Future<bool> login(String username, String password) async {
    final found = users.firstWhereOrNull(
      (u) => u.username == username && u.password == password,
    );
    if (found == null) return false;

    found.lastLogin = DateFormat('d/M/yyyy HH:mm').format(DateTime.now());
    currentUser.value = found;

    // Persist updated last login
    await StorageService.saveUsers(users.map((u) => u.toJson()).toList());

    if (found.isAdmin) {
      Get.offAllNamed(AppRoutes.admin);
    } else {
      Get.offAllNamed(AppRoutes.kasir);
    }
    return true;
  }

  void logout() {
    currentUser.value = null;
    Get.offAllNamed(AppRoutes.login);
  }

  // ── User management (admin) ──────────────────────────────────
  Future<String?> addUser({
    required String username,
    required String nama,
    required String password,
    required String role,
  }) async {
    if (username.isEmpty || nama.isEmpty || password.isEmpty) {
      return 'Semua field wajib diisi';
    }
    if (users.any((u) => u.username == username)) {
      return 'Username sudah ada';
    }
    final newUser = UserModel(
      id:       DateTime.now().millisecondsSinceEpoch,
      username: username,
      password: password,
      nama:     nama,
      role:     role,
    );
    users.add(newUser);
    await StorageService.saveUsers(users.map((u) => u.toJson()).toList());
    return null; // null = success
  }

  Future<void> deleteUser(int id) async {
    users.removeWhere((u) => u.id == id);
    await StorageService.saveUsers(users.map((u) => u.toJson()).toList());
  }
}
