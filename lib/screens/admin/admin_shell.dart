import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/transaction_controller.dart';
import '../../utils/app_theme.dart';
import 'dashboard_screen.dart';
import 'history_screen.dart';
import 'monitoring_screen.dart';
import 'price_list_screen.dart';
import 'rekap_screen.dart';
import 'settings_screen.dart';
import 'users_screen.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _selectedIndex = 0;
  bool _drawerOpen = false;

  final _pages = const [
    DashboardScreen(),
    MonitoringScreen(),
    PriceListScreen(),
    HistoryScreen(),
    RekapScreen(),
    UsersScreen(),
    SettingsScreen(),
  ];

  final _titles = const [
    'Dashboard',
    'Monitoring Operasional',
    'Daftar Harga',
    'Histori Pembayaran',
    'Rekap Keuangan',
    'Pengguna',
    'Pengaturan',
  ];

  final _navItems = const [
    _NavItem(icon: Icons.grid_view_rounded, label: 'Dashboard'),
    _NavItem(icon: Icons.monitor_heart_outlined, label: 'Monitoring'),
    _NavItem(icon: Icons.attach_money_rounded, label: 'Daftar Harga'),
    _NavItem(icon: Icons.receipt_long_rounded, label: 'Histori'),
    _NavItem(icon: Icons.bar_chart_rounded, label: 'Rekap'),
    _NavItem(icon: Icons.people_rounded, label: 'Pengguna'),
    _NavItem(icon: Icons.settings_rounded, label: 'Pengaturan'),
  ];

  final _sections = const {
    0: 'Utama',
    2: 'Layanan',
    3: 'Laporan',
    5: 'Sistem',
  };

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 768;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          Row(
            children: [
              if (isWide) _buildSidebar(isWide: true),
              Expanded(
                child: Column(
                  children: [
                    _buildTopBar(isWide),
                    Expanded(child: _pages[_selectedIndex]),
                  ],
                ),
              ),
            ],
          ),
          if (!isWide && _drawerOpen) ...[
            GestureDetector(
              onTap: () => setState(() => _drawerOpen = false),
              child: Container(color: Colors.black.withOpacity(0.70)),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              left: _drawerOpen ? 0 : -240,
              top: 0,
              bottom: 0,
              child: _buildSidebar(isWide: false),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTopBar(bool isWide) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bg2,
        border: Border(
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            isWide ? 24 : 14,
            10,
            isWide ? 24 : 14,
            10,
          ),
          child: Row(
            children: [
              if (!isWide) ...[
                GestureDetector(
                  onTap: () => setState(() => _drawerOpen = !_drawerOpen),
                  child: Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.menu,
                      color: AppColors.text2,
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  _titles[_selectedIndex],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.dmSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
              ),
              StreamBuilder<int>(
                stream: Stream.periodic(
                  const Duration(seconds: 30),
                  (i) => i,
                ),
                builder: (_, __) {
                  final now = DateTime.now();

                  return Text(
                    '${_shortDay(now.weekday)}, ${now.day}/${now.month} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
                    style: GoogleFonts.spaceMono(
                      fontSize: 11,
                      color: AppColors.text3,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSidebar({required bool isWide}) {
    final user = AuthController.to.currentUser.value;

    return SafeArea(
      right: false,
      bottom: false,
      child: Container(
        width: 220,
        decoration: const BoxDecoration(
          color: AppColors.bg2,
          border: Border(
            right: BorderSide(color: AppColors.border),
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.border),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Text(
                        '🚗',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Doorsmeer POS',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.dmSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                        Text(
                          'Panel Admin',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.dmSans(
                            fontSize: 10,
                            color: AppColors.text3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(_navItems.length, (i) {
                    final item = _navItems[i];
                    final sep = _sections[i];
                    final isOn = _selectedIndex == i;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (sep != null) ...[
                          if (i != 0) const SizedBox(height: 6),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
                            child: Text(
                              sep.toUpperCase(),
                              style: GoogleFonts.dmSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.text3,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                        ],
                        GestureDetector(
                          onTap: () => setState(() {
                            _selectedIndex = i;
                            _drawerOpen = false;
                          }),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 120),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            margin: const EdgeInsets.only(bottom: 1),
                            decoration: BoxDecoration(
                              color:
                                  isOn ? AppColors.surface : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              border: isOn
                                  ? Border.all(color: AppColors.border)
                                  : null,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  item.icon,
                                  size: 14,
                                  color: isOn
                                      ? AppColors.text
                                      : AppColors.text2,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    item.label,
                                    style: GoogleFonts.dmSans(
                                      fontSize: 12,
                                      fontWeight: isOn
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                      color: isOn
                                          ? AppColors.text
                                          : AppColors.text2,
                                    ),
                                  ),
                                ),

                                if (i == 1)
                                  Obx(() {
                                    final count = TransactionController
                                            .to
                                            .countByStatus('antri') +
                                        TransactionController
                                            .to
                                            .countByStatus('diproses') +
                                        TransactionController
                                            .to
                                            .countByStatus('selesai');

                                    return _BadgeCount(count: count);
                                  }),

                                if (i == 3)
                                  Obx(() {
                                    final count = TransactionController
                                        .to.transactions.length;

                                    return _BadgeCount(count: count);
                                  }),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.border),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.nama ?? '—',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text,
                          ),
                        ),
                        Text(
                          user?.role ?? '—',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.dmSans(
                            fontSize: 11,
                            color: AppColors.text3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => AuthController.to.logout(),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.redBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.redB),
                      ),
                      child: Text(
                        'Keluar',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.red,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _shortDay(int weekday) {
    const days = [
      'Sen',
      'Sel',
      'Rab',
      'Kam',
      'Jum',
      'Sab',
      'Min',
    ];

    return days[weekday - 1];
  }
}

class _BadgeCount extends StatelessWidget {
  final int count;

  const _BadgeCount({
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    if (count <= 0) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 6,
        vertical: 1,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        '$count',
        style: GoogleFonts.dmSans(
          fontSize: 10,
          color: AppColors.text2,
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;

  const _NavItem({
    required this.icon,
    required this.label,
  });
}