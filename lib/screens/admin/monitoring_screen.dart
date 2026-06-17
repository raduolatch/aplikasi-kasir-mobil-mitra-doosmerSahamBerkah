import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../controllers/transaction_controller.dart';
import '../../models/transaction_model.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatter.dart';

class MonitoringScreen extends StatelessWidget {
  const MonitoringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final txC = TransactionController.to;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Monitoring Operasional',
            style: GoogleFonts.dmSans(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Pantau kendaraan dari masuk, antrian, pelayanan, selesai, pembayaran, hingga keluar.',
            style: GoogleFonts.dmSans(
              fontSize: 12,
              color: AppColors.text3,
            ),
          ),
          const SizedBox(height: 18),

          Obx(() {
            // WAJIB baca transactions langsung di dalam Obx.
            // Ini yang memperbaiki error merah GetX.
            final allTx = txC.transactions.toList();

            final antri = allTx.where((tx) => tx.status == 'antri').length;
            final diproses =
                allTx.where((tx) => tx.status == 'diproses').length;
            final selesai =
                allTx.where((tx) => tx.status == 'selesai').length;
            final dibayar =
                allTx.where((tx) => tx.status == 'dibayar').length;
            final keluar = allTx.where((tx) => tx.status == 'keluar').length;

            return LayoutBuilder(
              builder: (context, constraints) {
                int count = 2;

                if (constraints.maxWidth >= 1100) {
                  count = 5;
                } else if (constraints.maxWidth >= 760) {
                  count = 3;
                }

                return GridView.count(
                  crossAxisCount: count,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.25,
                  children: [
                    _StatusCard(
                      title: 'Antri',
                      value: antri.toString(),
                      icon: Icons.queue_outlined,
                      color: const Color(0xFFF59E0B),
                    ),
                    _StatusCard(
                      title: 'Diproses',
                      value: diproses.toString(),
                      icon: Icons.local_car_wash_outlined,
                      color: const Color(0xFF06B6D4),
                    ),
                    _StatusCard(
                      title: 'Selesai',
                      value: selesai.toString(),
                      icon: Icons.task_alt_outlined,
                      color: const Color(0xFF22C55E),
                    ),
                    _StatusCard(
                      title: 'Dibayar',
                      value: dibayar.toString(),
                      icon: Icons.payments_outlined,
                      color: AppColors.accent,
                    ),
                    _StatusCard(
                      title: 'Keluar',
                      value: keluar.toString(),
                      icon: Icons.exit_to_app_outlined,
                      color: AppColors.text2,
                    ),
                  ],
                );
              },
            );
          }),

          const SizedBox(height: 18),

          Obx(() {
            final data = txC.transactions.toList();

            if (data.isEmpty) {
              return const _EmptyCard();
            }

            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Daftar Kendaraan',
                          style: GoogleFonts.dmSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.text,
                          ),
                        ),
                      ),
                      Text(
                        '${data.length} data',
                        style: GoogleFonts.spaceMono(
                          fontSize: 12,
                          color: AppColors.text3,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...data.map(
                    (tx) => _MonitoringItem(
                      tx: tx,
                      onNext: () {
                        txC.updateStatus(
                          tx.id,
                          _nextStatus(tx.status),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  String _nextStatus(String status) {
    switch (status) {
      case 'antri':
        return 'diproses';
      case 'diproses':
        return 'selesai';
      case 'selesai':
        return 'dibayar';
      case 'dibayar':
        return 'keluar';
      case 'keluar':
        return 'keluar';
      default:
        return 'antri';
    }
  }
}

class _StatusCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatusCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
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
          CircleAvatar(
            backgroundColor: color.withOpacity(0.15),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),
          const Spacer(),
          Text(
            title,
            style: GoogleFonts.dmSans(
              fontSize: 12,
              color: AppColors.text3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.spaceMono(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
        ],
      ),
    );
  }
}

class _MonitoringItem extends StatelessWidget {
  final TransactionModel tx;
  final VoidCallback onNext;

  const _MonitoringItem({
    required this.tx,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(tx.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 650;

          if (narrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _mainInfo(color),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _statusBadge(color),
                    const Spacer(),
                    if (tx.status != 'keluar') _nextButton(),
                  ],
                ),
              ],
            );
          }

          return Row(
            children: [
              Expanded(
                child: _mainInfo(color),
              ),
              const SizedBox(width: 10),
              _statusBadge(color),
              const SizedBox(width: 10),
              if (tx.status != 'keluar') _nextButton(),
            ],
          );
        },
      ),
    );
  }

  Widget _mainInfo(Color color) {
    return Row(
      children: [
        CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Icon(
            _statusIcon(tx.status),
            color: color,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${tx.plat.isEmpty ? "-" : tx.plat} • ${tx.vtypeNama}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.dmSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${tx.tanggal} ${tx.waktu} • Kasir: ${tx.kasir}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.dmSans(
                  fontSize: 11,
                  color: AppColors.text3,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Total: ${Fmt.rupiah(tx.total)} • ${tx.metode}',
                style: GoogleFonts.spaceMono(
                  fontSize: 11,
                  color: const Color(0xFF22C55E),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _statusBadge(Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(50),
        border: Border.all(
          color: color.withOpacity(0.35),
        ),
      ),
      child: Text(
        _statusLabel(tx.status),
        style: GoogleFonts.dmSans(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _nextButton() {
    return ElevatedButton(
      onPressed: onNext,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        textStyle: GoogleFonts.dmSans(
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
      child: Text(_nextButtonLabel(tx.status)),
    );
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'antri':
        return 'Antri';
      case 'diproses':
        return 'Diproses';
      case 'selesai':
        return 'Selesai';
      case 'dibayar':
        return 'Dibayar';
      case 'keluar':
        return 'Keluar';
      default:
        return 'Antri';
    }
  }

  String _nextButtonLabel(String status) {
    switch (status) {
      case 'antri':
        return 'Mulai Proses';
      case 'diproses':
        return 'Tandai Selesai';
      case 'selesai':
        return 'Tandai Dibayar';
      case 'dibayar':
        return 'Kendaraan Keluar';
      default:
        return 'Lanjut';
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'antri':
        return Icons.queue_outlined;
      case 'diproses':
        return Icons.local_car_wash_outlined;
      case 'selesai':
        return Icons.task_alt_outlined;
      case 'dibayar':
        return Icons.payments_outlined;
      case 'keluar':
        return Icons.exit_to_app_outlined;
      default:
        return Icons.info_outline;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'antri':
        return const Color(0xFFF59E0B);
      case 'diproses':
        return const Color(0xFF06B6D4);
      case 'selesai':
        return const Color(0xFF22C55E);
      case 'dibayar':
        return AppColors.accent;
      case 'keluar':
        return AppColors.text2;
      default:
        return AppColors.text3;
    }
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        child: Text(
          'Belum ada kendaraan/transaksi untuk dimonitor.',
          style: GoogleFonts.dmSans(
            fontSize: 12,
            color: AppColors.text3,
          ),
        ),
      ),
    );
  }
}