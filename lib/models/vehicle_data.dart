class VehicleType {
  final String id;
  final String ikon;
  final String nama;
  final String contoh;
  final double? hidraulik;
  final double? nonHidraulik;
  final bool bisaHidraulik;
  final bool bisaNon;
  final Map<String, double>? hargaSpecial;
  final String catatan;

  const VehicleType({
    required this.id,
    required this.ikon,
    required this.nama,
    required this.contoh,
    this.hidraulik,
    this.nonHidraulik,
    required this.bisaHidraulik,
    required this.bisaNon,
    this.hargaSpecial,
    this.catatan = '',
  });

  bool get isSpecial => hargaSpecial != null;

  VehicleType copyWith({
    String? id,
    String? ikon,
    String? nama,
    String? contoh,
    double? hidraulik,
    double? nonHidraulik,
    bool? bisaHidraulik,
    bool? bisaNon,
    Map<String, double>? hargaSpecial,
    String? catatan,
  }) {
    return VehicleType(
      id: id ?? this.id,
      ikon: ikon ?? this.ikon,
      nama: nama ?? this.nama,
      contoh: contoh ?? this.contoh,
      hidraulik: hidraulik ?? this.hidraulik,
      nonHidraulik: nonHidraulik ?? this.nonHidraulik,
      bisaHidraulik: bisaHidraulik ?? this.bisaHidraulik,
      bisaNon: bisaNon ?? this.bisaNon,
      hargaSpecial: hargaSpecial ?? this.hargaSpecial,
      catatan: catatan ?? this.catatan,
    );
  }

  factory VehicleType.fromJson(Map<String, dynamic> json) {
    final specialRaw = json['hargaSpecial'];

    Map<String, double>? specialPrices;

    if (specialRaw is Map) {
      specialPrices = specialRaw.map(
        (key, value) => MapEntry(
          key.toString(),
          (value as num).toDouble(),
        ),
      );
    }

    return VehicleType(
      id: json['id']?.toString() ?? '',
      ikon: json['ikon']?.toString() ?? '🚗',
      nama: json['nama']?.toString() ?? '',
      contoh: json['contoh']?.toString() ?? '',
      hidraulik: (json['hidraulik'] as num?)?.toDouble(),
      nonHidraulik: (json['nonHidraulik'] as num?)?.toDouble(),
      bisaHidraulik: json['bisaHidraulik'] as bool? ?? false,
      bisaNon: json['bisaNon'] as bool? ?? false,
      hargaSpecial: specialPrices,
      catatan: json['catatan']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ikon': ikon,
      'nama': nama,
      'contoh': contoh,
      'hidraulik': hidraulik,
      'nonHidraulik': nonHidraulik,
      'bisaHidraulik': bisaHidraulik,
      'bisaNon': bisaNon,
      'hargaSpecial': hargaSpecial,
      'catatan': catatan,
    };
  }
}

const List<VehicleType> kVehicleTypes = [
  VehicleType(
    id: 'mobil-kecil-sedang',
    ikon: '🚗',
    nama: 'Mobil Kecil/Sedang',
    contoh: 'Avanza, Xenia, Yaris, Jazz',
    hidraulik: 55000,
    nonHidraulik: 45000,
    bisaHidraulik: true,
    bisaNon: true,
  ),
  VehicleType(
    id: 'mobil-besar',
    ikon: '🚙',
    nama: 'Mobil Besar',
    contoh: 'Fortuner, Land Cruiser, Pajero Reborn',
    hidraulik: 60000,
    nonHidraulik: 50000,
    bisaHidraulik: true,
    bisaNon: true,
  ),
  VehicleType(
    id: 'double-cabin',
    ikon: '🛻',
    nama: 'Double Cabin',
    contoh: 'Triton, Hilux, Ranger, Navara',
    hidraulik: 65000,
    nonHidraulik: 55000,
    bisaHidraulik: true,
    bisaNon: true,
  ),
  VehicleType(
    id: 'hiace',
    ikon: '🚐',
    nama: 'Hiace / Minibus',
    contoh: 'Hiace Premium 60rb, Commuter 55rb',
    bisaHidraulik: false,
    bisaNon: true,
    hargaSpecial: {
      'premium': 60000,
      'commuter': 55000,
    },
    catatan: 'Hanya body, non hidraulik. Pilih tipe saat proses.',
  ),
  VehicleType(
    id: 'offroad',
    ikon: '🏔️',
    nama: 'Mobil Offroad',
    contoh: 'Jeep Wrangler, Land Rover, G-Class',
    hidraulik: 70000,
    bisaHidraulik: true,
    bisaNon: false,
    catatan: 'Wajib hidraulik, tidak bisa hanya body',
  ),
  VehicleType(
    id: 'truk-3suku',
    ikon: '🚛',
    nama: 'Truk 3 Suku',
    contoh: 'Fuso, Towing, Truk besar',
    nonHidraulik: 85000,
    bisaHidraulik: false,
    bisaNon: true,
    catatan: 'Hanya body, tidak bisa hidraulik',
  ),
  VehicleType(
    id: 'motor-kecil',
    ikon: '🏍️',
    nama: 'Motor Kecil',
    contoh: 'Beat, Scoopy, Vario, Mio',
    nonHidraulik: 18000,
    bisaHidraulik: false,
    bisaNon: true,
  ),
  VehicleType(
    id: 'motor-besar',
    ikon: '🏎️',
    nama: 'Motor Besar',
    contoh: 'PCX, ADV, NMAX, CBR, R15',
    nonHidraulik: 20000,
    bisaHidraulik: false,
    bisaNon: true,
  ),
];

class ExtraService {
  final String id;
  final String ikon;
  final String nama;
  final double harga;
  final String desc;

  const ExtraService({
    required this.id,
    required this.ikon,
    required this.nama,
    required this.harga,
    required this.desc,
  });

  ExtraService copyWith({
    String? id,
    String? ikon,
    String? nama,
    double? harga,
    String? desc,
  }) {
    return ExtraService(
      id: id ?? this.id,
      ikon: ikon ?? this.ikon,
      nama: nama ?? this.nama,
      harga: harga ?? this.harga,
      desc: desc ?? this.desc,
    );
  }

  factory ExtraService.fromJson(Map<String, dynamic> json) {
    return ExtraService(
      id: json['id']?.toString() ?? '',
      ikon: json['ikon']?.toString() ?? '➕',
      nama: json['nama']?.toString() ?? '',
      harga: (json['harga'] as num?)?.toDouble() ?? 0,
      desc: json['desc']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ikon': ikon,
      'nama': nama,
      'harga': harga,
      'desc': desc,
    };
  }
}

const List<ExtraService> kExtras = [
  ExtraService(
    id: 'vakum',
    ikon: '🌀',
    nama: 'Vakum Interior',
    harga: 25000,
    desc: 'Bersihkan debu interior',
  ),
  ExtraService(
    id: 'waxing',
    ikon: '✨',
    nama: 'Waxing Body',
    harga: 35000,
    desc: 'Poles bodi biar kinclong',
  ),
  ExtraService(
    id: 'cuci-mesin',
    ikon: '⚙️',
    nama: 'Cuci Mesin',
    harga: 40000,
    desc: 'Bersihkan ruang mesin',
  ),
  ExtraService(
    id: 'semir-ban',
    ikon: '⚫',
    nama: 'Semir Ban',
    harga: 15000,
    desc: 'Semir + poles ban',
  ),
  ExtraService(
    id: 'parfum',
    ikon: '🌸',
    nama: 'Parfum Interior',
    harga: 10000,
    desc: 'Wewangian kabin segar',
  ),
];

const double kKarpetKecil = 45000;
const double kKarpetBesar = 70000;