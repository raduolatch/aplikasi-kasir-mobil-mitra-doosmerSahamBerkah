import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../controllers/transaction_controller.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatter.dart';
import '../../widgets/bar_chart_widget.dart';
import '../../widgets/common_widgets.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = TransactionController.to;

    return Obx(() {
      final transactions = ctrl.transactions.toList();
      final todayTx = ctrl.todayTx.toList();
      final topVtypes = ctrl.topVtypes.toList();
      final width = MediaQuery.of(context).size.width;
      final isSmall = width < 430;

      return SingleChildScrollView(
        padding: EdgeInsets.all(width < 600 ? 14 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: width >= 900 ? 4 : 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,

              // Dibuat lebih tinggi di layar kecil agar tidak overflow.
              childAspectRatio: isSmall ? 1.18 : 1.55,

              children: [
                _SafeStatCard(
                  label: 'Pendapatan Hari Ini',
                  value: Fmt.rupiah(ctrl.todayRevenue),
                  sub: '${todayTx.length} transaksi',
                ),
                _SafeStatCard(
                  label: 'Total Transaksi',
                  value: '${transactions.length}',
                  sub: 'Semua waktu',
                ),
                _SafeStatCard(
                  label: 'Kendaraan Dicuci',
                  value: '${todayTx.length}',
                  sub: 'Hari ini',
                ),
                _SafeStatCard(
                  label: 'Rata-rata/Transaksi',
                  value: Fmt.rupiah(ctrl.avgPerTx),
                  sub: 'Per kendaraan',
                ),
              ],
            ),
            const SizedBox(height: 20),
            LayoutBuilder(
              builder: (context, box) {
                final wide = box.maxWidth >= 600;

                final chart7Hari = BlockCard(
                  header: Text(
                    '7 Hari Terakhir',
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    child: BarChartWidget(data: ctrl.weeklyData),
                  ),
                );

                final chartLayanan = BlockCard(
                  header: Text(
                    'Layanan Terlaris',
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    child: topVtypes.isEmpty
                        ? Text(
                            'Belum ada data',
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              color: AppColors.text3,
                            ),
                          )
                        : Column(
                            children: topVtypes.map((v) {
                              final maxCount = topVtypes.first['count'] as int;
                              final count = v['count'] as int;
                              final ratio =
                                  maxCount == 0 ? 0.0 : count / maxCount;

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            v['nama'] as String,
                                            style: GoogleFonts.dmSans(
                                              fontSize: 12,
                                              color: AppColors.text,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Text(
                                          '${count}x',
                                          style: GoogleFonts.spaceMono(
                                            fontSize: 11,
                                            color: AppColors.text2,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(2),
                                      child: LinearProgressIndicator(
                                        value: ratio,
                                        backgroundColor: AppColors.surface3,
                                        valueColor:
                                            const AlwaysStoppedAnimation(
                                          AppColors.accent,
                                        ),
                                        minHeight: 4,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                  ),
                );

                if (wide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: chart7Hari),
                      const SizedBox(width: 14),
                      Expanded(child: chartLayanan),
                    ],
                  );
                }

                return Column(
                  children: [
                    chart7Hari,
                    const SizedBox(height: 14),
                    chartLayanan,
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            BlockCard(
              header: Text(
                'Transaksi Terbaru',
                style: GoogleFonts.dmSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
              child: transactions.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(24),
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
                        dataRowColor: WidgetStateProperty.resolveWith(
                          (s) => s.contains(WidgetState.hovered)
                              ? AppColors.surface2
                              : Colors.transparent,
                        ),
                        columnSpacing: 20,
                        headingTextStyle: GoogleFonts.dmSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text3,
                          letterSpacing: 0.5,
                        ),
                        columns: const [
                          DataColumn(label: Text('INVOICE')),
                          DataColumn(label: Text('PLAT')),
                          DataColumn(label: Text('TANGGAL')),
                          DataColumn(label: Text('LAYANAN')),
                          DataColumn(label: Text('TOTAL')),
                          DataColumn(label: Text('METODE')),
                        ],
                        rows: transactions.take(6).map((t) {
                          return DataRow(
                            cells: [
                              DataCell(
                                Text(
                                  t.id,
                                  style: GoogleFonts.spaceMono(
                                    fontSize: 11,
                                    color: AppColors.text2,
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  t.plat,
                                  style: GoogleFonts.spaceMono(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.text,
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  '${t.tanggal}\n${t.waktu}',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 11,
                                    color: AppColors.text2,
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  t.vtypeNama,
                                  style: GoogleFonts.dmSans(
                                    fontSize: 12,
                                    color: AppColors.text,
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  Fmt.rupiah(t.total),
                                  style: GoogleFonts.spaceMono(
                                    fontSize: 12,
                                    color: AppColors.text,
                                  ),
                                ),
                              ),
                              DataCell(_metodeTag(t.metode)),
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

  Widget _metodeTag(String m) {
    final v = m == 'Tunai'
        ? TagVariant.green
        : m == 'QRIS'
            ? TagVariant.blue
            : TagVariant.amber;

    return AppTag(m, variant: v);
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