import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/transaction_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../models/transaction_model.dart';
import '../../services/export_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatter.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/invoice_widget.dart';
import '../../controllers/settings_controller.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _filterKasir  = '';
  String _filterMetode = '';
  DateTime? _filterDate;

  List<TransactionModel> get _filtered =>
      TransactionController.to.filter(
        kasir:  _filterKasir.isEmpty  ? null : _filterKasir,
        metode: _filterMetode.isEmpty ? null : _filterMetode,
        date:   _filterDate,
      );

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final filtered = _filtered;
      final users    = AuthController.to.users;

      return SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Filter bar ─────────────────────────────────
            Wrap(
              spacing: 8, runSpacing: 8,
              children: [
                SizedBox(
                  width: 150,
                  child: _DropdownFilter(
                    hint: 'Semua kasir',
                    value: _filterKasir.isEmpty ? null : _filterKasir,
                    items: users.map((u) => u.username).toList(),
                    onChanged: (v) => setState(() => _filterKasir = v ?? ''),
                  ),
                ),
                SizedBox(
                  width: 150,
                  child: _DropdownFilter(
                    hint: 'Semua metode',
                    value: _filterMetode.isEmpty ? null : _filterMetode,
                    items: const ['Tunai', 'QRIS', 'Transfer'],
                    onChanged: (v) => setState(() => _filterMetode = v ?? ''),
                  ),
                ),
                SizedBox(
                  width: 160,
                  child: InkWell(
                    onTap: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: _filterDate ?? DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                        builder: (ctx, child) => Theme(
                          data: Theme.of(ctx).copyWith(
                            colorScheme: const ColorScheme.dark(primary: AppColors.accent, surface: AppColors.surface),
                          ),
                          child: child!,
                        ),
                      );
                      setState(() => _filterDate = d);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
                      decoration: BoxDecoration(
                        color: AppColors.surface2,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: _filterDate != null ? AppColors.accent : AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 13, color: AppColors.text3),
                          const SizedBox(width: 6),
                          Text(
                            _filterDate != null ? Fmt.dateLocal(_filterDate!) : 'Pilih tanggal',
                            style: GoogleFonts.dmSans(fontSize: 12, color: _filterDate != null ? AppColors.text : AppColors.text3),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                AppButton('Reset', onTap: () => setState(() {
                  _filterKasir = ''; _filterMetode = ''; _filterDate = null;
                })),
                const Spacer(),
                Text('${filtered.length} transaksi',
                  style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.text3)),
              ],
            ),
            const SizedBox(height: 16),

            // ── Table block ────────────────────────────────
            BlockCard(
              header: Row(
                children: [
                  Expanded(child: Text('Histori Pembayaran',
                    style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.text))),
                  AppButton('Export CSV', onTap: () => _exportCsv(context)),
                  const SizedBox(width: 6),
                  AppButton('📊 Excel', onTap: () => _exportExcel(context), variant: BtnVariant.green),
                ],
              ),
              child: filtered.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(32),
                      child: Center(child: Text('Tidak ada data',
                        style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.text3))),
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(AppColors.bg2),
                        dataRowColor: WidgetStateProperty.resolveWith((s) =>
                            s.contains(WidgetState.hovered) ? AppColors.surface2 : Colors.transparent),
                        columnSpacing: 16,
                        headingTextStyle: GoogleFonts.dmSans(
                            fontSize: 10, fontWeight: FontWeight.w700,
                            color: AppColors.text3, letterSpacing: 0.5),
                        columns: const [
                          DataColumn(label: Text('INVOICE')),
                          DataColumn(label: Text('PLAT')),
                          DataColumn(label: Text('TANGGAL')),
                          DataColumn(label: Text('KASIR')),
                          DataColumn(label: Text('KENDARAAN')),
                          DataColumn(label: Text('TOTAL')),
                          DataColumn(label: Text('METODE')),
                          DataColumn(label: Text('')),
                        ],
                        rows: filtered.map((t) => DataRow(cells: [
                          DataCell(Text(t.id, style: GoogleFonts.spaceMono(fontSize: 11, color: AppColors.text3))),
                          DataCell(Text(t.plat, style: GoogleFonts.spaceMono(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.text))),
                          DataCell(Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(t.tanggal, style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.text)),
                              Text(t.waktu,   style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.text3)),
                            ],
                          )),
                          DataCell(Text(t.kasir, style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.text))),
                          DataCell(Text(t.vtypeNama, style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.text))),
                          DataCell(Text(Fmt.rupiah(t.total), style: GoogleFonts.spaceMono(fontSize: 12, color: AppColors.text))),
                          DataCell(_metodeTag(t.metode)),
                          DataCell(AppButton('Lihat', onTap: () => _showDetail(context, t))),
                        ])).toList(),
                      ),
                    ),
            ),
          ],
        ),
      );
    });
  }

  Widget _metodeTag(String m) {
    final v = m == 'Tunai' ? TagVariant.green : m == 'QRIS' ? TagVariant.blue : TagVariant.amber;
    return AppTag(m, variant: v);
  }

  void _showDetail(BuildContext context, TransactionModel t) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AppColors.border)),
        child: Container(
          width: 560,
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Detail Transaksi', style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.text)),
              Text('${t.id} — ${t.plat} | ${t.tanggal} ${t.waktu}',
                style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.text3)),
              const SizedBox(height: 20),

              // Meta grid
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 10, mainAxisSpacing: 10,
                childAspectRatio: 3.5,
                children: [
                  _metaCell('Plat Nomor', t.plat, mono: true),
                  _metaCell('Kendaraan', t.vtypeNama),
                  _metaCell('Kasir', t.kasir),
                  _metaCell('Metode', t.metode),
                ],
              ),
              const SizedBox(height: 16),

              // Items table
              BlockCard(
                child: Column(
                  children: t.items.map((item) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
                    child: Row(
                      children: [
                        Text(item.ikon, style: const TextStyle(fontSize: 16)),
                        const SizedBox(width: 8),
                        Expanded(child: Text(item.nama, style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.text))),
                        Text(Fmt.rupiah(item.harga), style: GoogleFonts.spaceMono(fontSize: 12, color: AppColors.text)),
                      ],
                    ),
                  )).toList(),
                ),
              ),
              const SizedBox(height: 12),

              // Totals
              Align(
                alignment: Alignment.centerRight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Subtotal: ${Fmt.rupiah(t.subtotal)}', style: GoogleFonts.spaceMono(fontSize: 12, color: AppColors.text2)),
                    if (t.disc > 0) Text('Diskon: -${Fmt.rupiah(t.disc)}', style: GoogleFonts.spaceMono(fontSize: 12, color: AppColors.red)),
                    const SizedBox(height: 4),
                    Text('TOTAL: ${Fmt.rupiah(t.total)}', style: GoogleFonts.spaceMono(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.text)),
                    Text('Bayar: ${Fmt.rupiah(t.bayar)}', style: GoogleFonts.spaceMono(fontSize: 12, color: AppColors.text2)),
                    if (t.kembalian > 0) Text('Kembalian: ${Fmt.rupiah(t.kembalian)}', style: GoogleFonts.spaceMono(fontSize: 12, color: AppColors.green)),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AppButton('Tutup', onTap: () => Navigator.pop(context)),
                  const SizedBox(width: 8),
                  AppButton('Cetak Ulang', variant: BtnVariant.blue, onTap: () {
                    Navigator.pop(context);
                    final cfg = SettingsController.to.settings.value;
                    showDialog(
                      context: context,
                      builder: (_) => InvoiceSheet(
                        tx: t, cfg: cfg,
                        onClose: () => Navigator.pop(context),
                        onNewTx:  () => Navigator.pop(context),
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metaCell(String label, String val, {bool mono = false}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label.toUpperCase(), style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.text3, letterSpacing: 0.5)),
      const SizedBox(height: 2),
      Text(val, style: mono
          ? GoogleFonts.spaceMono(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.text)
          : GoogleFonts.dmSans(fontSize: 12, color: AppColors.text)),
    ],
  );

  Future<void> _exportExcel(BuildContext context) async {
    try {
      Get.snackbar('Export', 'Sedang membuat file Excel...', snackPosition: SnackPosition.BOTTOM);
      final path = await ExportService.exportExcel(TransactionController.to.transactions);
      Get.snackbar('Berhasil', 'File disimpan: $path', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> _exportCsv(BuildContext context) async {
    try {
      final path = await ExportService.exportCsv(TransactionController.to.transactions);
      Get.snackbar('Berhasil', 'CSV disimpan: $path', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }
}

class _DropdownFilter extends StatelessWidget {
  final String hint;
  final String? value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const _DropdownFilter({required this.hint, this.value, required this.items, required this.onChanged});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11),
    decoration: BoxDecoration(
      color: AppColors.surface2,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: value != null ? AppColors.accent : AppColors.border),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: value,
        hint: Text(hint, style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.text3)),
        style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.text),
        dropdownColor: AppColors.surface2,
        isDense: true,
        isExpanded: true,
        items: [
          DropdownMenuItem(value: '', child: Text(hint, style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.text3))),
          ...items.map((i) => DropdownMenuItem(value: i, child: Text(i))),
        ],
        onChanged: onChanged,
      ),
    ),
  );
}
