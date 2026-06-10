class TxItem {
  final String ikon;
  final String nama;
  final double harga;

  const TxItem({required this.ikon, required this.nama, required this.harga});

  factory TxItem.fromJson(Map<String, dynamic> j) => TxItem(
    ikon:  j['ikon'] as String? ?? '',
    nama:  j['nama'] as String,
    harga: (j['harga'] as num).toDouble(),
  );

  Map<String, dynamic> toJson() => {'ikon': ikon, 'nama': nama, 'harga': harga};
}

class TransactionModel {
  final String id;
  final String tanggal;
  final String waktu;
  final String kasir;
  final String plat;
  final String merk;
  final String vtypeId;
  final String vtypeNama;
  final String washType;
  final String washLabel;
  final List<TxItem> items;
  final double subtotal;
  final double disc;
  final double total;
  final double bayar;
  final double kembalian;
  final String metode;
  final int ts;

  TransactionModel({
    required this.id,
    required this.tanggal,
    required this.waktu,
    required this.kasir,
    required this.plat,
    this.merk = '',
    required this.vtypeId,
    required this.vtypeNama,
    required this.washType,
    required this.washLabel,
    required this.items,
    required this.subtotal,
    this.disc = 0,
    required this.total,
    required this.bayar,
    this.kembalian = 0,
    required this.metode,
    required this.ts,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> j) => TransactionModel(
    id:        j['id'] as String,
    tanggal:   j['tanggal'] as String,
    waktu:     j['waktu'] as String,
    kasir:     j['kasir'] as String,
    plat:      j['plat'] as String? ?? '',
    merk:      j['merk'] as String? ?? '',
    vtypeId:   j['vtypeId'] as String? ?? '',
    vtypeNama: j['vtypeNama'] as String? ?? '',
    washType:  j['washType'] as String? ?? '',
    washLabel: j['washLabel'] as String? ?? '',
    items:     (j['items'] as List).map((e) => TxItem.fromJson(e as Map<String, dynamic>)).toList(),
    subtotal:  (j['subtotal'] as num).toDouble(),
    disc:      (j['disc'] as num?)?.toDouble() ?? 0,
    total:     (j['total'] as num).toDouble(),
    bayar:     (j['bayar'] as num).toDouble(),
    kembalian: (j['kembalian'] as num?)?.toDouble() ?? 0,
    metode:    j['metode'] as String,
    ts:        j['ts'] as int,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'tanggal': tanggal, 'waktu': waktu, 'kasir': kasir,
    'plat': plat, 'merk': merk, 'vtypeId': vtypeId, 'vtypeNama': vtypeNama,
    'washType': washType, 'washLabel': washLabel,
    'items': items.map((e) => e.toJson()).toList(),
    'subtotal': subtotal, 'disc': disc, 'total': total,
    'bayar': bayar, 'kembalian': kembalian, 'metode': metode, 'ts': ts,
  };
}
