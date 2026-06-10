import 'dart:io';

import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';

import '../models/transaction_model.dart';

class ExportService {
  static Future<String> exportExcel(List<TransactionModel> transactions) async {
    final excel = Excel.createExcel();

    final sheet1 = excel['Transaksi'];
    excel.setDefaultSheet('Transaksi');

    final headers1 = [
      'No Invoice',
      'Plat Nomor',
      'Merek/Warna',
      'Tanggal',
      'Waktu',
      'Kasir',
      'Jenis Kendaraan',
      'Jenis Cuci',
      'Layanan Utama',
      'Layanan Tambahan',
      'Subtotal',
      'Diskon',
      'Total',
      'Metode Bayar',
      'Dibayar',
      'Kembalian',
    ];
    sheet1.appendRow(headers1.map((h) => TextCellValue(h)).toList());

    final sorted = List<TransactionModel>.from(transactions)
      ..sort((a, b) => b.ts.compareTo(a.ts));

    for (final t in sorted) {
      final extras = t.items.length > 1
          ? t.items.skip(1).map((i) => i.nama).join(', ')
          : '';

      sheet1.appendRow([
        TextCellValue(t.id),
        TextCellValue(t.plat),
        TextCellValue(t.merk),
        TextCellValue(t.tanggal),
        TextCellValue(t.waktu),
        TextCellValue(t.kasir),
        TextCellValue(t.vtypeNama),
        TextCellValue(t.washLabel),
        TextCellValue(t.items.isNotEmpty ? t.items[0].nama : ''),
        TextCellValue(extras),
        DoubleCellValue(t.subtotal),
        DoubleCellValue(t.disc),
        DoubleCellValue(t.total),
        TextCellValue(t.metode),
        DoubleCellValue(t.bayar),
        DoubleCellValue(t.kembalian),
      ]);
    }

    final sheet2 = excel['Rekap Harian'];
    sheet2.appendRow([
      TextCellValue('Tanggal'),
      TextCellValue('Jumlah Transaksi'),
      TextCellValue('Total Pendapatan'),
      TextCellValue('Tunai'),
      TextCellValue('QRIS'),
      TextCellValue('Transfer'),
    ]);

    final Map<String, Map<String, dynamic>> daily = {};
    for (final t in transactions) {
      daily.putIfAbsent(
        t.tanggal,
        () => {
          'tanggal': t.tanggal,
          'count': 0,
          'total': 0.0,
          'tunai': 0.0,
          'qris': 0.0,
          'transfer': 0.0,
        },
      );
      daily[t.tanggal]!['count'] = (daily[t.tanggal]!['count'] as int) + 1;
      daily[t.tanggal]!['total'] =
          (daily[t.tanggal]!['total'] as double) + t.total;
      if (t.metode == 'Tunai') {
        daily[t.tanggal]!['tunai'] =
            (daily[t.tanggal]!['tunai'] as double) + t.total;
      }
      if (t.metode == 'QRIS') {
        daily[t.tanggal]!['qris'] =
            (daily[t.tanggal]!['qris'] as double) + t.total;
      }
      if (t.metode == 'Transfer') {
        daily[t.tanggal]!['transfer'] =
            (daily[t.tanggal]!['transfer'] as double) + t.total;
      }
    }

    final dailySorted = daily.values.toList()
      ..sort(
        (a, b) => (b['tanggal'] as String).compareTo(a['tanggal'] as String),
      );

    for (final r in dailySorted) {
      sheet2.appendRow([
        TextCellValue(r['tanggal'] as String),
        IntCellValue(r['count'] as int),
        DoubleCellValue(r['total'] as double),
        DoubleCellValue(r['tunai'] as double),
        DoubleCellValue(r['qris'] as double),
        DoubleCellValue(r['transfer'] as double),
      ]);
    }

    final sheet3 = excel['Per Kendaraan'];
    sheet3.appendRow([
      TextCellValue('Jenis Kendaraan'),
      TextCellValue('Jumlah Transaksi'),
      TextCellValue('Total Pendapatan'),
      TextCellValue('Rata-rata per Transaksi'),
    ]);

    final Map<String, Map<String, dynamic>> perVtype = {};
    for (final t in transactions) {
      final k = t.vtypeNama.isNotEmpty ? t.vtypeNama : 'Lainnya';
      perVtype.putIfAbsent(k, () => {'nama': k, 'count': 0, 'total': 0.0});
      perVtype[k]!['count'] = (perVtype[k]!['count'] as int) + 1;
      perVtype[k]!['total'] = (perVtype[k]!['total'] as double) + t.total;
    }

    final vtypeSorted = perVtype.values.toList()
      ..sort((a, b) => (b['count'] as int).compareTo(a['count'] as int));

    for (final r in vtypeSorted) {
      final count = r['count'] as int;
      final total = r['total'] as double;
      sheet3.appendRow([
        TextCellValue(r['nama'] as String),
        IntCellValue(count),
        DoubleCellValue(total),
        DoubleCellValue(count > 0 ? total / count : 0),
      ]);
    }

    final dir = await _exportDirectory();
    final now = DateTime.now();
    final fname = 'Doorsmeer_${_stamp(now)}.xlsx';
    final file = File('${dir.path}${Platform.pathSeparator}$fname');
    await file.writeAsBytes(excel.encode()!, flush: true);
    await _showFile(file.path);
    return file.path;
  }

  static Future<String> exportCsv(List<TransactionModel> transactions) async {
    final rows = <String>[];
    rows.add(
      '"Invoice","Plat","Tanggal","Waktu","Kasir","Kendaraan","Layanan","Subtotal","Diskon","Total","Metode"',
    );

    for (final t in transactions) {
      rows.add([
        t.id,
        t.plat,
        t.tanggal,
        t.waktu,
        t.kasir,
        t.vtypeNama,
        t.items.map((i) => i.nama).join('; '),
        t.subtotal,
        t.disc,
        t.total,
        t.metode,
      ].map((c) => '"${_escapeCsv(c.toString())}"').join(','));
    }

    final dir = await _exportDirectory();
    final now = DateTime.now();
    final file = File(
      '${dir.path}${Platform.pathSeparator}Doorsmeer_${_stamp(now)}.csv',
    );
    await file.writeAsString('\uFEFF${rows.join('\n')}', flush: true);
    await _showFile(file.path);
    return file.path;
  }

  static Future<Directory> _exportDirectory() async {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      final downloads = await getDownloadsDirectory();
      if (downloads != null) return downloads;
    }

    final docs = await getApplicationDocumentsDirectory();
    return docs;
  }

  static Future<void> _showFile(String path) async {
    try {
      if (Platform.isWindows) {
        await Process.start('explorer.exe', ['/select,', path]);
      } else if (Platform.isMacOS) {
        await Process.start('open', ['-R', path]);
      } else if (Platform.isLinux) {
        await Process.start('xdg-open', [File(path).parent.path]);
      }
    } catch (_) {
      // Abaikan kalau OS tidak mengizinkan membuka file manager.
    }
  }

  static String _stamp(DateTime d) {
    return '${d.year}${_p(d.month)}${_p(d.day)}_${_p(d.hour)}${_p(d.minute)}${_p(d.second)}';
  }

  static String _p(int n) => n.toString().padLeft(2, '0');

  static String _escapeCsv(String value) {
    return value.replaceAll('"', '""');
  }
}
