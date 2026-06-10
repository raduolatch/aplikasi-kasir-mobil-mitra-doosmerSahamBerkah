import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/transaction_controller.dart';
import '../../services/export_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatter.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/bar_chart_widget.dart';

class RekapScreen extends StatefulWidget {
  const RekapScreen({super.key});

  @override
  State<RekapScreen> createState() => _RekapScreenState();
}

class _RekapScreenState extends State<RekapScreen> {
  String _period = 'harian';

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final ctrl    = TransactionController.to;
      final grouped = ctrl.rekapGrouped(_period);
      final entries = grouped.entries.toList()
        ..sort((a, b) => a.key.compareTo(b.key));

      final totalRev = grouped.values.fold<double>(0, (s, v) => s + (v['total'] as double));
      final totalTx  = grouped.values.fold<int>(0,    (s, v) => s + (v['tx'] as int));
      final avgRev   = totalTx > 0 ? totalRev / totalTx : 0.0;

      final chartData = entries.map((e) => {
        'label': e.key.length > 5 ? e.key.substring(0, 5) : e.key,
        'rev':   e.value['total'] as double,
      }).toList();

      return SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Header controls ────────────────────────────
            Wrap(
              spacing: 8, runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                // Period switch
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: ['harian', 'bulanan'].map((p) => GestureDetector(
                      onTap: () => setState(() => _period = p),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: _period == p ? AppColors.accent : Colors.transparent,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(
                          p == 'harian' ? 'Harian' : 'Bulanan',
                          style: GoogleFonts.dmSans(
                            fontSize: 12, fontWeight: FontWeight.w600,
                            color: _period == p ? Colors.white : AppColors.text2,
                          ),
                        ),
                      ),
                    )).toList(),
                  ),
                ),
                AppButton('Export CSV',   onTap: () => _exportCsv()),
                AppButton('📊 Excel',     onTap: () => _exportExcel(), variant: BtnVariant.green),
              ],
            ),
            const SizedBox(height: 20),

            // ── Stats ──────────────────────────────────────
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: MediaQuery.of(context).size.width >= 900 ? 4 : 2,
              crossAxisSpacing: 12, mainAxisSpacing: 12,
              childAspectRatio: 1.7,
              children: [
                StatCard(label: 'Total Pendapatan', value: Fmt.rupiah(totalRev)),
                StatCard(label: 'Transaksi',        value: '$totalTx'),
                StatCard(label: 'Rata-rata',        value: Fmt.rupiah(avgRev)),
                StatCard(label: 'Kendaraan',        value: '$totalTx'),
              ],
            ),
            const SizedBox(height: 20),

            // ── Bar chart ──────────────────────────────────
            BlockCard(
              header: Text('Grafik Pendapatan',
                style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.text)),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: chartData.isEmpty
                    ? Center(child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text('Belum ada data', style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.text3)),
                      ))
                    : BarChartWidget(data: chartData),
              ),
            ),
            const SizedBox(height: 16),

            // ── Table ──────────────────────────────────────
            BlockCard(
              header: Text(_period == 'harian' ? 'Rekap Harian' : 'Rekap Bulanan',
                style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.text)),
              child: entries.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(32),
                      child: Center(child: Text('Belum ada transaksi',
                        style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.text3))),
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(AppColors.bg2),
                        columnSpacing: 32,
                        headingTextStyle: GoogleFonts.dmSans(
                            fontSize: 10, fontWeight: FontWeight.w700,
                            color: AppColors.text3, letterSpacing: 0.5),
                        columns: [
                          DataColumn(label: Text(_period == 'harian' ? 'TANGGAL' : 'BULAN')),
                          const DataColumn(label: Text('TRANSAKSI')),
                          const DataColumn(label: Text('TOTAL')),
                        ],
                        rows: entries.reversed.map((e) => DataRow(cells: [
                          DataCell(Text(e.key,
                            style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.text))),
                          DataCell(Text('${e.value['tx']}',
                            style: GoogleFonts.spaceMono(fontSize: 12, color: AppColors.text))),
                          DataCell(Text(Fmt.rupiah(e.value['total'] as double),
                            style: GoogleFonts.spaceMono(fontSize: 12, color: AppColors.accent))),
                        ])).toList(),
                      ),
                    ),
            ),
          ],
        ),
      );
    });
  }

  Future<void> _exportExcel() async {
    try {
      Get.snackbar('Export', 'Membuat file...', snackPosition: SnackPosition.BOTTOM);
      final path = await ExportService.exportExcel(TransactionController.to.transactions);
      Get.snackbar('Berhasil', path, snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> _exportCsv() async {
    try {
      final path = await ExportService.exportCsv(TransactionController.to.transactions);
      Get.snackbar('Berhasil', path, snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }
}
