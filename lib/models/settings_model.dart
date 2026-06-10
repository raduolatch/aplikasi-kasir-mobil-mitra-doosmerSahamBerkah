class SettingsModel {
  String namaToko;
  String alamat;
  String telp;
  String note;
  String footer;
  String gsUrl;
  String sheetName;
  bool autoSync;
  bool autoPrint;

  SettingsModel({
    this.namaToko  = 'Doorsmeer Berkah',
    this.alamat    = 'Jl. Merdeka No. 1, Medan',
    this.telp      = '0812-3456-7890',
    this.note      = 'Terima kasih, kendaraan Anda sudah bersih!',
    this.footer    = 'Garansi bersih, jika kurang puas kami cuci ulang',
    this.gsUrl     = '',
    this.sheetName = 'Transaksi',
    this.autoSync  = true,
    this.autoPrint = true,
  });

  factory SettingsModel.fromJson(Map<String, dynamic> j) => SettingsModel(
    namaToko:  j['namaToko']  as String? ?? 'Doorsmeer Berkah',
    alamat:    j['alamat']    as String? ?? '',
    telp:      j['telp']      as String? ?? '',
    note:      j['note']      as String? ?? '',
    footer:    j['footer']    as String? ?? '',
    gsUrl:     j['gsUrl']     as String? ?? '',
    sheetName: j['sheetName'] as String? ?? 'Transaksi',
    autoSync:  j['autoSync']  as bool?   ?? true,
    autoPrint: j['autoPrint'] as bool?   ?? true,
  );

  Map<String, dynamic> toJson() => {
    'namaToko': namaToko, 'alamat': alamat, 'telp': telp,
    'note': note, 'footer': footer, 'gsUrl': gsUrl,
    'sheetName': sheetName, 'autoSync': autoSync, 'autoPrint': autoPrint,
  };
}
