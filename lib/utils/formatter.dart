import 'package:intl/intl.dart';

class Fmt {
  static final _num = NumberFormat.decimalPattern('id_ID');

  static String rupiah(num? n) => 'Rp ${_num.format(n ?? 0)}';

  static String dateLocal(DateTime dt) =>
      DateFormat('d/M/yyyy', 'id_ID').format(dt);

  static String time(DateTime dt) =>
      DateFormat('HH:mm', 'id_ID').format(dt);

  static String invoiceId(int count) =>
      'DS-${count.toString().padLeft(4, '0')}';

  static double parseMoney(String value) {
    final cleaned = value
        .replaceAll('Rp', '')
        .replaceAll('rp', '')
        .replaceAll(' ', '')
        .replaceAll('.', '')
        .replaceAll(',', '');
    return double.tryParse(cleaned) ?? 0;
  }
}
