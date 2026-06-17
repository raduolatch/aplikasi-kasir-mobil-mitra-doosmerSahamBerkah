class TxItem {
  final String ikon;
  final String nama;
  final double harga;

  const TxItem({
    required this.ikon,
    required this.nama,
    required this.harga,
  });

  factory TxItem.fromJson(Map<String, dynamic> j) {
    return TxItem(
      ikon: j['ikon'] as String? ?? '',
      nama: j['nama'] as String? ?? '',
      harga: (j['harga'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ikon': ikon,
      'nama': nama,
      'harga': harga,
    };
  }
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

  // Status monitoring:
  // antri, diproses, selesai, dibayar, keluar
  final String status;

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
    this.status = 'antri',
  });

  factory TransactionModel.fromJson(Map<String, dynamic> j) {
    return TransactionModel(
      id: j['id'] as String? ?? '',
      tanggal: j['tanggal'] as String? ?? '',
      waktu: j['waktu'] as String? ?? '',
      kasir: j['kasir'] as String? ?? '',
      plat: j['plat'] as String? ?? '',
      merk: j['merk'] as String? ?? '',
      vtypeId: j['vtypeId'] as String? ?? '',
      vtypeNama: j['vtypeNama'] as String? ?? '',
      washType: j['washType'] as String? ?? '',
      washLabel: j['washLabel'] as String? ?? '',
      items: ((j['items'] as List?) ?? [])
          .map(
            (e) => TxItem.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
      subtotal: (j['subtotal'] as num?)?.toDouble() ?? 0,
      disc: (j['disc'] as num?)?.toDouble() ?? 0,
      total: (j['total'] as num?)?.toDouble() ?? 0,
      bayar: (j['bayar'] as num?)?.toDouble() ?? 0,
      kembalian: (j['kembalian'] as num?)?.toDouble() ?? 0,
      metode: j['metode'] as String? ?? '',
      ts: j['ts'] as int? ?? 0,

      // Data lama yang belum punya status dianggap sudah dibayar.
      status: j['status'] as String? ?? 'dibayar',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tanggal': tanggal,
      'waktu': waktu,
      'kasir': kasir,
      'plat': plat,
      'merk': merk,
      'vtypeId': vtypeId,
      'vtypeNama': vtypeNama,
      'washType': washType,
      'washLabel': washLabel,
      'items': items.map((e) => e.toJson()).toList(),
      'subtotal': subtotal,
      'disc': disc,
      'total': total,
      'bayar': bayar,
      'kembalian': kembalian,
      'metode': metode,
      'ts': ts,
      'status': status,
    };
  }

  TransactionModel copyWith({
    String? id,
    String? tanggal,
    String? waktu,
    String? kasir,
    String? plat,
    String? merk,
    String? vtypeId,
    String? vtypeNama,
    String? washType,
    String? washLabel,
    List<TxItem>? items,
    double? subtotal,
    double? disc,
    double? total,
    double? bayar,
    double? kembalian,
    String? metode,
    int? ts,
    String? status,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      tanggal: tanggal ?? this.tanggal,
      waktu: waktu ?? this.waktu,
      kasir: kasir ?? this.kasir,
      plat: plat ?? this.plat,
      merk: merk ?? this.merk,
      vtypeId: vtypeId ?? this.vtypeId,
      vtypeNama: vtypeNama ?? this.vtypeNama,
      washType: washType ?? this.washType,
      washLabel: washLabel ?? this.washLabel,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      disc: disc ?? this.disc,
      total: total ?? this.total,
      bayar: bayar ?? this.bayar,
      kembalian: kembalian ?? this.kembalian,
      metode: metode ?? this.metode,
      ts: ts ?? this.ts,
      status: status ?? this.status,
    );
  }
}