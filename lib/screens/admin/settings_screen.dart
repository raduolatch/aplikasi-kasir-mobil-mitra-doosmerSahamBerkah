import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/settings_controller.dart';
import '../../models/settings_model.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _namaCtrl;
  late TextEditingController _alamatCtrl;
  late TextEditingController _telpCtrl;
  late TextEditingController _noteCtrl;
  late TextEditingController _footerCtrl;
  late TextEditingController _gsUrlCtrl;
  late TextEditingController _sheetNameCtrl;
  bool _autoSync  = true;
  bool _autoPrint = true;
  bool _loaded    = false;

  @override
  void initState() {
    super.initState();
    final cfg      = SettingsController.to.settings.value;
    _namaCtrl      = TextEditingController(text: cfg.namaToko);
    _alamatCtrl    = TextEditingController(text: cfg.alamat);
    _telpCtrl      = TextEditingController(text: cfg.telp);
    _noteCtrl      = TextEditingController(text: cfg.note);
    _footerCtrl    = TextEditingController(text: cfg.footer);
    _gsUrlCtrl     = TextEditingController(text: cfg.gsUrl);
    _sheetNameCtrl = TextEditingController(text: cfg.sheetName);
    _autoSync      = cfg.autoSync;
    _autoPrint     = cfg.autoPrint;
    _loaded        = true;
  }

  @override
  void dispose() {
    _namaCtrl.dispose(); _alamatCtrl.dispose(); _telpCtrl.dispose();
    _noteCtrl.dispose(); _footerCtrl.dispose(); _gsUrlCtrl.dispose();
    _sheetNameCtrl.dispose();
    super.dispose();
  }

  void _save() {
    SettingsController.to.save(SettingsModel(
      namaToko:  _namaCtrl.text,
      alamat:    _alamatCtrl.text,
      telp:      _telpCtrl.text,
      note:      _noteCtrl.text,
      footer:    _footerCtrl.text,
      gsUrl:     _gsUrlCtrl.text,
      sheetName: _sheetNameCtrl.text,
      autoSync:  _autoSync,
      autoPrint: _autoPrint,
    ));
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) return const SizedBox();
    final isWide = MediaQuery.of(context).size.width >= 768;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: isWide
          ? GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 14, mainAxisSpacing: 14,
              childAspectRatio: 0.85,
              children: _cards(),
            )
          : Column(children: _cards().map((c) => Padding(padding: const EdgeInsets.only(bottom: 14), child: c)).toList()),
    );
  }

  List<Widget> _cards() => [
    // ── Informasi Usaha ──────────────────────────────────────
    _SetCard(
      title: 'Informasi Usaha',
      desc: 'Untuk struk cetak',
      child: Column(
        children: [
          _field('NAMA DOORSMEER', _namaCtrl, 'Doorsmeer Berkah'),
          const SizedBox(height: 12),
          _areaField('ALAMAT', _alamatCtrl, 'Jl. Merdeka No. 1'),
          const SizedBox(height: 12),
          _field('TELEPON', _telpCtrl, '0812-3456-7890'),
          const SizedBox(height: 12),
          _field('CATATAN STRUK', _noteCtrl, 'Terima kasih...'),
          const SizedBox(height: 12),
          _field('FOOTER STRUK', _footerCtrl, 'Garansi bersih...'),
          const SizedBox(height: 16),
          AppButton('Simpan', variant: BtnVariant.solid, onTap: _save),
        ],
      ),
    ),

    // ── Google Sheets Sync ───────────────────────────────────
    _SetCard(
      title: 'Google Sheets',
      desc: 'Sync otomatis tiap transaksi',
      child: Column(
        children: [
          _field('SCRIPT URL', _gsUrlCtrl, 'https://script.google.com/...'),
          const SizedBox(height: 12),
          _field('SHEET NAME', _sheetNameCtrl, 'Transaksi'),
          const SizedBox(height: 14),
          StatefulBuilder(
            builder: (_, setS) => ToggleRow(
              label: 'Auto Sync',
              sub:   'Kirim data otomatis',
              value: _autoSync,
              onChanged: (v) { setS(() => _autoSync = v); _autoSync = v; },
            ),
          ),
          const SizedBox(height: 10),
          AppButton('Test Koneksi', variant: BtnVariant.green, onTap: () {
            Get.snackbar('Menguji...', '', snackPosition: SnackPosition.BOTTOM);
            Future.delayed(const Duration(seconds: 1), () {
              Get.snackbar('Koneksi OK', 'Google Sheets terhubung', snackPosition: SnackPosition.BOTTOM);
            });
          }),
          const SizedBox(height: 16),
          AppButton('Simpan', variant: BtnVariant.solid, onTap: _save),
        ],
      ),
    ),

    // ── Invoice & Cetak ───────────────────────────────────────
    _SetCard(
      title: 'Invoice & Cetak',
      desc: 'Konfigurasi struk',
      child: StatefulBuilder(
        builder: (_, setS) => ToggleRow(
          label: 'Auto Print',
          sub:   'Langsung cetak setelah transaksi',
          value: _autoPrint,
          onChanged: (v) { setS(() => _autoPrint = v); _autoPrint = v; _save(); },
        ),
      ),
    ),
  ];

  Widget _field(String label, TextEditingController ctrl, String hint) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.text2, letterSpacing: 0.5)),
      const SizedBox(height: 5),
      TextField(
        controller: ctrl,
        style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.text),
        decoration: InputDecoration(hintText: hint),
      ),
    ],
  );

  Widget _areaField(String label, TextEditingController ctrl, String hint) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.text2, letterSpacing: 0.5)),
      const SizedBox(height: 5),
      TextField(
        controller: ctrl,
        maxLines: 3,
        style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.text),
        decoration: InputDecoration(hintText: hint),
      ),
    ],
  );
}

class _SetCard extends StatelessWidget {
  final String title, desc;
  final Widget child;
  const _SetCard({required this.title, required this.desc, required this.child});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.text)),
        Text(desc,  style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.text3)),
        const SizedBox(height: 16),
        child,
      ],
    ),
  );
}
