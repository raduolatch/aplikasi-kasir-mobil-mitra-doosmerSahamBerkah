import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/vehicle_data.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatter.dart';
import '../../widgets/common_widgets.dart';

class PriceListScreen extends StatelessWidget {
  const PriceListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return SingleChildScrollView(
      padding: EdgeInsets.all(width < 600 ? 14 : 24),
      child: Column(
        children: [
          BlockCard(
            header: Row(
              children: [
                Expanded(
                  child: Text(
                    'Daftar Harga Doorsmeer',
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                ),
                const AppTag('Read-only', variant: TagVariant.cyan),
              ],
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(AppColors.bg2),
                columnSpacing: 20,
                headingTextStyle: GoogleFonts.dmSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text3,
                  letterSpacing: 0.5,
                ),
                columns: const [
                  DataColumn(label: Text('JENIS KENDARAAN')),
                  DataColumn(label: Text('HIDRAULIK')),
                  DataColumn(label: Text('NON HIDRAULIK')),
                  DataColumn(label: Text('KETERANGAN')),
                ],
                rows: kVehicleTypes.map((v) {
                  final nonText = v.isSpecial
                      ? 'Premium ${Fmt.rupiah(v.hargaSpecial?['premium'] ?? 0)}\nCommuter ${Fmt.rupiah(v.hargaSpecial?['commuter'] ?? 0)}'
                      : v.bisaNon
                          ? Fmt.rupiah(v.nonHidraulik ?? 0)
                          : 'N/A';

                  return DataRow(
                    cells: [
                      DataCell(
                        SizedBox(
                          width: 180,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${v.ikon} ${v.nama}',
                                style: GoogleFonts.dmSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.text,
                                ),
                              ),
                              Text(
                                v.contoh,
                                style: GoogleFonts.dmSans(
                                  fontSize: 10,
                                  color: AppColors.text3,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          v.bisaHidraulik ? Fmt.rupiah(v.hidraulik ?? 0) : 'N/A',
                          style: GoogleFonts.spaceMono(
                            fontSize: 12,
                            color: v.bisaHidraulik ? AppColors.accent : AppColors.text3,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          nonText,
                          style: GoogleFonts.spaceMono(
                            fontSize: 12,
                            color: v.bisaNon ? AppColors.accent : AppColors.text3,
                          ),
                        ),
                      ),
                      DataCell(
                        SizedBox(
                          width: 220,
                          child: Text(
                            v.catatan.isNotEmpty ? v.catatan : '—',
                            style: GoogleFonts.dmSans(
                              fontSize: 11,
                              color: v.catatan.isNotEmpty ? AppColors.amber : AppColors.text3,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          BlockCard(
            header: Text(
              'Layanan Tambahan',
              style: GoogleFonts.dmSans(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(AppColors.bg2),
                columnSpacing: 24,
                headingTextStyle: GoogleFonts.dmSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text3,
                  letterSpacing: 0.5,
                ),
                columns: const [
                  DataColumn(label: Text('LAYANAN')),
                  DataColumn(label: Text('HARGA')),
                  DataColumn(label: Text('KETERANGAN')),
                ],
                rows: <DataRow>[
                  ...kExtras.map<DataRow>((e) {
                    return DataRow(
                      cells: [
                        DataCell(
                          Text(
                            '${e.ikon} ${e.nama}',
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            Fmt.rupiah(e.harga),
                            style: GoogleFonts.spaceMono(fontSize: 12, color: AppColors.accent),
                          ),
                        ),
                        DataCell(
                          Text(e.desc, style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.text3)),
                        ),
                      ],
                    );
                  }),
                  DataRow(cells: [
                    DataCell(Text('🔲 Karpet Kecil', style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.text))),
                    DataCell(Text(Fmt.rupiah(kKarpetKecil), style: GoogleFonts.spaceMono(fontSize: 12, color: AppColors.accent))),
                    DataCell(Text('Per lembar karpet ukuran kecil', style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.text3))),
                  ]),
                  DataRow(cells: [
                    DataCell(Text('⬜ Karpet Besar', style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.text))),
                    DataCell(Text(Fmt.rupiah(kKarpetBesar), style: GoogleFonts.spaceMono(fontSize: 12, color: AppColors.accent))),
                    DataCell(Text('Per lembar karpet ukuran besar', style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.text3))),
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
