import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/transaction_model.dart';
import '../models/settings_model.dart';
import '../utils/formatter.dart';
import '../utils/app_theme.dart';
import 'common_widgets.dart';

class InvoiceSheet extends StatelessWidget {
  final TransactionModel tx;
  final SettingsModel cfg;
  final VoidCallback onClose;
  final VoidCallback onNewTx;

  const InvoiceSheet({
    super.key,
    required this.tx,
    required this.cfg,
    required this.onClose,
    required this.onNewTx,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Paper ──────────────────────────────────────────
          Container(
            width: 320,
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.75),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: DefaultTextStyle(
                style: GoogleFonts.spaceMono(fontSize: 11, color: Colors.black),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Column(
                      children: [
                        const Text('🚗', style: TextStyle(fontSize: 28)),
                        const SizedBox(height: 6),
                        Text(
                          cfg.namaToko.toUpperCase(),
                          style: GoogleFonts.spaceMono(fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: 1, color: Colors.black),
                          textAlign: TextAlign.center,
                        ),
                        Text(cfg.alamat, style: const TextStyle(fontSize: 10, color: Color(0xFF888888)), textAlign: TextAlign.center),
                        Text('Telp. ${cfg.telp}', style: const TextStyle(fontSize: 10, color: Color(0xFF888888)), textAlign: TextAlign.center),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: _Dashes(),
                    ),
                    // Meta
                    _metaBox(),
                    // Plat
                    _platBox(),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 6),
                      child: _Dashes(),
                    ),
                    // Items
                    ...tx.items.asMap().entries.map((e) => _itemRow(e.key, e.value)),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 6),
                      child: _Dashes(),
                    ),
                    if (tx.disc > 0)
                      _payRow('🏷️ Diskon', '- ${Fmt.rupiah(tx.disc)}'),
                    _totalRow(),
                    const Padding(padding: EdgeInsets.symmetric(vertical: 4), child: _Dashes()),
                    _payRow('Bayar (${tx.metode})', Fmt.rupiah(tx.bayar)),
                    if (tx.kembalian > 0)
                      _payRow('Kembalian', Fmt.rupiah(tx.kembalian)),
                    // Footer
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: _Dashes(),
                    ),
                    Text(cfg.note, style: const TextStyle(fontSize: 10, color: Color(0xFF888888)), textAlign: TextAlign.center),
                    const SizedBox(height: 4),
                    Text(cfg.footer, style: const TextStyle(fontSize: 9, color: Color(0xFF888888)), textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // ── Actions ────────────────────────────────────────
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppButton('Tutup',      onTap: onClose),
              const SizedBox(width: 8),
              AppButton('Cetak',      onTap: () => _print(context), variant: BtnVariant.blue),
              const SizedBox(width: 8),
              AppButton('Baru',       onTap: onNewTx, variant: BtnVariant.solid),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metaBox() => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(8),
    color: const Color(0xFFF5F5F5),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('No : ${tx.id}'),
        Text('Tgl: ${tx.tanggal} ${tx.waktu}'),
        Text('Kasir: ${tx.kasir}'),
      ],
    ),
  );

  Widget _platBox() => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(8),
    color: const Color(0xFFE8F0FF),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('🚗 PLAT: ${tx.plat}', style: GoogleFonts.spaceMono(fontWeight: FontWeight.w700, fontSize: 11, color: Colors.black)),
        if (tx.merk.isNotEmpty) Text(tx.merk, style: const TextStyle(fontSize: 10, color: Color(0xFF666666))),
      ],
    ),
  );

  Widget _itemRow(int idx, TxItem item) => Padding(
    padding: EdgeInsets.only(bottom: 3, left: idx == 0 ? 0 : 8),
    child: Row(
      children: [
        Expanded(
          child: Text(
            '${item.ikon} ${item.nama}',
            style: TextStyle(
              fontSize: idx == 0 ? 11 : 10,
              fontWeight: idx == 0 ? FontWeight.w700 : FontWeight.w400,
              color: idx == 0 ? Colors.black : const Color(0xFF666666),
            ),
          ),
        ),
        Text(
          '${idx == 0 ? '' : '+ '}${Fmt.rupiah(item.harga)}',
          style: TextStyle(
            fontSize: idx == 0 ? 11 : 10,
            color: idx == 0 ? Colors.black : const Color(0xFF666666),
          ),
        ),
      ],
    ),
  );

  Widget _payRow(String label, String val) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [Text(label), Text(val)],
    ),
  );

  Widget _totalRow() => Container(
    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
    color: const Color(0xFFF0F0F0),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text('TOTAL', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.black)),
        Text(Fmt.rupiah(tx.total), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.black)),
      ],
    ),
  );

  Future<void> _print(BuildContext context) async {
    final doc = pw.Document();
    doc.addPage(pw.Page(
      pageFormat: PdfPageFormat(80 * PdfPageFormat.mm, double.infinity, marginAll: 5 * PdfPageFormat.mm),
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Center(child: pw.Text(cfg.namaToko.toUpperCase(), style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold))),
          pw.Center(child: pw.Text(cfg.alamat, style: const pw.TextStyle(fontSize: 9))),
          pw.Divider(),
          pw.Text('No: ${tx.id}'),
          pw.Text('Tgl: ${tx.tanggal} ${tx.waktu}'),
          pw.Text('Kasir: ${tx.kasir}'),
          pw.Text('Plat: ${tx.plat}'),
          if (tx.merk.isNotEmpty) pw.Text(tx.merk),
          pw.Divider(),
          ...tx.items.map((i) => pw.Text('${i.nama}  ${Fmt.rupiah(i.harga)}')),
          pw.Divider(),
          if (tx.disc > 0) pw.Text('Diskon: -${Fmt.rupiah(tx.disc)}'),
          pw.Text('TOTAL: ${Fmt.rupiah(tx.total)}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 13)),
          pw.Text('Bayar: ${Fmt.rupiah(tx.bayar)}'),
          if (tx.kembalian > 0) pw.Text('Kembalian: ${Fmt.rupiah(tx.kembalian)}'),
          pw.Divider(),
          pw.Center(child: pw.Text(cfg.note, style: const pw.TextStyle(fontSize: 9))),
        ],
      ),
    ));
    await Printing.layoutPdf(onLayout: (_) => doc.save());
  }
}

class _Dashes extends StatelessWidget {
  const _Dashes();
  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(double.infinity, 1),
    painter: _DashPainter(),
  );
}

class _DashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFFCCCCCC)..strokeWidth = 1;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + 5, 0), paint);
      x += 10;
    }
  }
  @override
  bool shouldRepaint(_) => false;
}
