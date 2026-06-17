import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../controllers/transaction_controller.dart';
import '../../services/export_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatter.dart';
import '../../widgets/bar_chart_widget.dart';
import '../../widgets/common_widgets.dart';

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
      final ctrl = TransactionController.to;
      final grouped = ctrl.rekapGrouped(_period);
      final entries = grouped.entries.toList()
        ..sort((a, b) => a.key.compareTo(b.key));

      final totalRev = grouped.values.fold<double>(
        0,
        (s, v) => s + (v['total'] as double),
      );

      final totalTx = grouped.values.fold<int>(
        0,
        (s, v) => s + (v['tx'] as int),
      );

      final avgRev = totalTx > 0 ? totalRev / totalTx : 0.0;
      final width = MediaQuery.of(context).size.width;
      final isSmall = width < 430;

      final chartData = entries
          .map(
            (e) => {
              'label': e.key.length > 5 ? e.key.substring(0, 5) : e.key,
              'rev': e.value['total'] as double,
            },
          )
          .toList();

      return SingleChildScrollView(
        padding: EdgeInsets.all(width < 600 ? 14 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: ['harian', 'bulanan'].map((p) {
                      return GestureDetector(
                        onTap: () {
                          setState(() => _period = p);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: _period == p
                                ? AppColors.accent
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Text(
                            p == 'harian' ? 'Harian' : 'Bulanan',
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _period == p
                                  ? Colors.white
                                  : AppColors.text2,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                AppButton(
                  'Export CSV',
                  onTap: () => _exportCsv(),
                ),
                AppButton(
                  '📊 Excel',
                  onTap: () => _exportExcel(),
                  variant: BtnVariant.green,
                ),
              ],
            ),
            const SizedBox(height: 20),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: width >= 900 ? 4 : 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,

              // Dibuat lebih tinggi di layar kecil agar angka besar aman.
              childAspectRatio: isSmall ? 1.18 : 1.55,

              children: [
                _SafeStatCard(
                  label: 'Total Pendapatan',
                  value: Fmt.rupiah(totalRev),
                ),
                _SafeStatCard(
                  label: 'Transaksi',
                  value: '$totalTx',
                ),
                _SafeStatCard(
                  label: 'Rata-rata',
                  value: Fmt.rupiah(avgRev),
                ),
                _SafeStatCard(
                  label: 'Kendaraan',
                  value: '$totalTx',
                ),
              ],
            ),
            const SizedBox(height: 20),

            BlockCard(
              header: Text(
                'Grafik Pendapatan',
                style: GoogleFonts.dmSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: chartData.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'Belum ada data',
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              color: AppColors.text3,
                            ),
                          ),
                        ),
                      )
                    : BarChartWidget(data: chartData),
              ),
            ),
            const SizedBox(height: 16),

            BlockCard(
              header: Text(
                _period == 'harian' ? 'Rekap Harian' : 'Rekap Bulanan',
                style: GoogleFonts.dmSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
              child: entries.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(32),
                      child: Center(
                        child: Text(
                          'Belum ada transaksi',
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            color: AppColors.text3,
                          ),
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor:
                            WidgetStateProperty.all(AppColors.bg2),
                        columnSpacing: width < 430 ? 24 : 32,
                        headingTextStyle: GoogleFonts.dmSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text3,
                          letterSpacing: 0.5,
                        ),
                        columns: [
                          DataColumn(
                            label: Text(
                              _period == 'harian' ? 'TANGGAL' : 'BULAN',
                            ),
                          ),
                          const DataColumn(label: Text('TRANSAKSI')),
                          const DataColumn(label: Text('TOTAL')),
                        ],
                        rows: entries.reversed.map((e) {
                          return DataRow(
                            cells: [
                              DataCell(
                                Text(
                                  e.key,
                                  style: GoogleFonts.dmSans(
                                    fontSize: 12,
                                    color: AppColors.text,
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  '${e.value['tx']}',
                                  style: GoogleFonts.spaceMono(
                                    fontSize: 12,
                                    color: AppColors.text,
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  Fmt.rupiah(e.value['total'] as double),
                                  style: GoogleFonts.spaceMono(
                                    fontSize: 12,
                                    color: AppColors.accent,
                                  ),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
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
      Get.snackbar(
        'Export',
        'Membuat file...',
        snackPosition: SnackPosition.BOTTOM,
      );

      final path = await ExportService.exportExcel(
        TransactionController.to.transactions,
      );

      Get.snackbar(
        'Berhasil',
        path,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> _exportCsv() async {
    try {
      final path = await ExportService.exportCsv(
        TransactionController.to.transactions,
      );

      Get.snackbar(
        'Berhasil',
        path,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}

class _SafeStatCard extends StatelessWidget {
  final String label;
  final String value;
  final String? sub;

  const _SafeStatCard({
    required this.label,
    required this.value,
    this.sub,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final valueFont = width < 430 ? 21.0 : 26.0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.dmSans(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.7,
              color: AppColors.text3,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  maxLines: 1,
                  style: GoogleFonts.spaceMono(
                    fontSize: valueFont,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                ),
              ),
            ),
          ),
          if (sub != null) ...[
            const SizedBox(height: 6),
            Text(
              sub!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.dmSans(
                fontSize: 11,
                color: AppColors.text3,
              ),
            ),
          ],
        ],
      ),
    );
  }
}