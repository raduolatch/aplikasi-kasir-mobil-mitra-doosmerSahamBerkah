import 'package:get/get.dart';

import '../models/transaction_model.dart';
import '../services/storage_service.dart';
import '../utils/formatter.dart';

class TransactionController extends GetxController {
  static TransactionController get to => Get.find();

  final transactions = <TransactionModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    final raw = await StorageService.loadTransactions();

    transactions.assignAll(
      raw.map(
        (e) => TransactionModel.fromJson(
          Map<String, dynamic>.from(e),
        ),
      ),
    );
  }

  Future<void> addTransaction(TransactionModel tx) async {
    transactions.insert(0, tx);
    await _save();
  }

  Future<void> updateStatus(String id, String status) async {
    final index = transactions.indexWhere((tx) => tx.id == id);

    if (index == -1) return;

    transactions[index] = transactions[index].copyWith(
      status: status,
    );

    transactions.refresh();
    await _save();
  }

  Future<void> _save() async {
    await StorageService.saveTransactions(
      transactions.map((t) => t.toJson()).toList(),
    );
  }

  String generateId() {
    return Fmt.invoiceId(transactions.length + 1);
  }

  // ── Monitoring helpers ───────────────────────────────────────
  List<TransactionModel> byStatus(String status) {
    return transactions.where((tx) => tx.status == status).toList();
  }

  int countByStatus(String status) {
    return transactions.where((tx) => tx.status == status).length;
  }

  // ── Stats helpers ─────────────────────────────────────────────
  List<TransactionModel> get todayTx {
    final today = Fmt.dateLocal(DateTime.now());
    return transactions.where((t) => t.tanggal == today).toList();
  }

  double get todayRevenue {
    return todayTx.fold(0, (s, t) => s + t.total);
  }

  double get allTimeRevenue {
    return transactions.fold(0, (s, t) => s + t.total);
  }

  double get avgPerTx {
    return transactions.isEmpty ? 0 : allTimeRevenue / transactions.length;
  }

  // ── Weekly chart data (last 7 days) ──────────────────────────
  List<Map<String, dynamic>> get weeklyData {
    final now = DateTime.now();

    return List.generate(7, (i) {
      final d = now.subtract(Duration(days: 6 - i));
      final ds = Fmt.dateLocal(d);

      final rev = transactions
          .where((t) => t.tanggal == ds)
          .fold<double>(0, (s, t) => s + t.total);

      final label = _shortDay(d.weekday);

      return {
        'label': label,
        'rev': rev,
        'date': ds,
      };
    });
  }

  // ── Top vehicle types ─────────────────────────────────────────
  List<Map<String, dynamic>> get topVtypes {
    final Map<String, int> s = {};

    for (final t in transactions) {
      s[t.vtypeNama] = (s[t.vtypeNama] ?? 0) + 1;
    }

    final list = s.entries
        .map(
          (e) => {
            'nama': e.key,
            'count': e.value,
          },
        )
        .toList()
      ..sort(
        (a, b) => (b['count'] as int).compareTo(a['count'] as int),
      );

    return list.take(5).toList();
  }

  // ── Filter for histori ────────────────────────────────────────
  List<TransactionModel> filter({
    String? kasir,
    String? metode,
    DateTime? date,
  }) {
    return transactions.where((t) {
      if (kasir != null && kasir.isNotEmpty && t.kasir != kasir) {
        return false;
      }

      if (metode != null && metode.isNotEmpty && t.metode != metode) {
        return false;
      }

      if (date != null && t.tanggal != Fmt.dateLocal(date)) {
        return false;
      }

      return true;
    }).toList();
  }

  // ── Rekap grouped ────────────────────────────────────────────
  Map<String, Map<String, dynamic>> rekapGrouped(String period) {
    final Map<String, Map<String, dynamic>> g = {};

    for (final t in transactions) {
      String key;

      if (period == 'harian') {
        key = t.tanggal;
      } else {
        final ts = DateTime.fromMillisecondsSinceEpoch(t.ts);
        key = '${ts.month.toString().padLeft(2, '0')}/${ts.year}';
      }

      g.putIfAbsent(
        key,
        () => {
          'tx': 0,
          'total': 0.0,
        },
      );

      g[key]!['tx'] = (g[key]!['tx'] as int) + 1;
      g[key]!['total'] = (g[key]!['total'] as double) + t.total;
    }

    return g;
  }

  String _shortDay(int weekday) {
    const days = [
      'Sen',
      'Sel',
      'Rab',
      'Kam',
      'Jum',
      'Sab',
      'Min',
    ];

    return days[weekday - 1];
  }
}