import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/kasir_controller.dart';
import '../../controllers/settings_controller.dart';
import '../../models/vehicle_data.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatter.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/invoice_widget.dart';

class KasirScreen extends StatelessWidget {
  const KasirScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final KasirController ctrl;

    if (Get.isRegistered<KasirController>()) {
      ctrl = Get.find<KasirController>();
    } else {
      ctrl = Get.put(KasirController());
    }

    return Scaffold(
      backgroundColor: AppColors.bg,
      resizeToAvoidBottomInset: true,
      body: Column(
        children: [
          _KasirTopBar(ctrl: ctrl),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 800;

                if (isWide) {
                  return Row(
                    children: [
                      SizedBox(
                        width: 420,
                        child: _ServicePanel(ctrl: ctrl),
                      ),
                      Expanded(
                        child: _CartPanel(ctrl: ctrl),
                      ),
                    ],
                  );
                }

                return DefaultTabController(
                  length: 2,
                  child: Column(
                    children: [
                      Container(
                        color: AppColors.bg2,
                        child: const TabBar(
                          labelColor: AppColors.accent,
                          unselectedLabelColor: AppColors.text2,
                          indicatorColor: AppColors.accent,
                          tabs: [
                            Tab(
                              icon: Icon(
                                Icons.local_car_wash_outlined,
                              ),
                              text: 'Layanan',
                            ),
                            Tab(
                              icon: Icon(
                                Icons.receipt_long_outlined,
                              ),
                              text: 'Order',
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            _ServicePanel(
                              ctrl: ctrl,
                              mobile: true,
                            ),
                            _CartPanel(
                              ctrl: ctrl,
                              mobile: true,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _KasirTopBar extends StatelessWidget {
  final KasirController ctrl;

  const _KasirTopBar({
    required this.ctrl,
  });

  @override
  Widget build(BuildContext context) {
    final kasirName =
        AuthController.to.currentUser.value?.nama ?? '—';

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bg2,
        border: Border(
          bottom: BorderSide(
            color: AppColors.border,
          ),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            14,
            10,
            14,
            10,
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
                    style: TextStyle(fontSize: 17),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Doorsmeer POS',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                    Text(
                      'Kasir: $kasirName',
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
              const SizedBox(width: 8),
              AppButton(
                '+ Baru',
                variant: BtnVariant.green,
                onTap: () {
                  FocusScope.of(context).unfocus();
                  ctrl.reset();

                  Get.snackbar(
                    'Siap',
                    'Form transaksi sudah dikosongkan',
                    snackPosition: SnackPosition.BOTTOM,
                  );
                },
              ),
              const SizedBox(width: 8),
              AppButton(
                'Keluar',
                variant: BtnVariant.red,
                onTap: () {
                  FocusScope.of(context).unfocus();
                  AuthController.to.logout();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ServicePanel extends StatelessWidget {
  final KasirController ctrl;
  final bool mobile;

  const _ServicePanel({
    required this.ctrl,
    this.mobile = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bg2,
        border: mobile
            ? null
            : const Border(
                right: BorderSide(
                  color: AppColors.border,
                ),
              ),
      ),
      child: SingleChildScrollView(
        keyboardDismissBehavior:
            ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.all(mobile ? 14 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _VehicleInfoSection(ctrl: ctrl),
            const SizedBox(height: 20),
            _VehicleTypeSection(ctrl: ctrl),
            const SizedBox(height: 20),
            _WashTypeSection(ctrl: ctrl),
            const SizedBox(height: 20),
            _KarpetSection(ctrl: ctrl),
            const SizedBox(height: 20),
            _ExtrasSection(ctrl: ctrl),
            const SizedBox(height: 20),
            _TambahanSection(ctrl: ctrl),
            const SizedBox(height: 20),
            _DiscSection(ctrl: ctrl),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _VehicleInfoSection extends StatelessWidget {
  final KasirController ctrl;

  const _VehicleInfoSection({
    required this.ctrl,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('Data Kendaraan'),
        Text(
          'PLAT NOMOR *',
          style: GoogleFonts.dmSans(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.text2,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: ctrl.platCtrl,
          textCapitalization:
              TextCapitalization.characters,
          textInputAction: TextInputAction.next,
          style: GoogleFonts.spaceMono(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
          decoration: const InputDecoration(
            hintText: 'BK 1234 AB',
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'MEREK / WARNA (OPSIONAL)',
          style: GoogleFonts.dmSans(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.text2,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: ctrl.merkCtrl,
          textInputAction: TextInputAction.done,
          style: GoogleFonts.dmSans(
            fontSize: 13,
            color: AppColors.text,
          ),
          decoration: const InputDecoration(
            hintText: 'Avanza Putih / Fortuner Hitam',
          ),
        ),
      ],
    );
  }
}

class _VehicleTypeSection extends StatelessWidget {
  final KasirController ctrl;

  const _VehicleTypeSection({
    required this.ctrl,
  });

  @override
  Widget build(BuildContext context) {
    final isSmall =
        MediaQuery.of(context).size.width < 500;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('Jenis Kendaraan'),
        Obx(() {
          final selectedId =
              ctrl.selVtype.value?.id;

          final customName =
              ctrl.customVehicleName.value;

          final customPrice =
              ctrl.customVehiclePrice.value;

          return GridView.builder(
            shrinkWrap: true,
            physics:
                const NeverScrollableScrollPhysics(),
            itemCount: kVehicleTypes.length + 1,
            gridDelegate:
                SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio:
                  isSmall ? 1.20 : 1.55,
            ),
            itemBuilder: (context, index) {
              if (index == kVehicleTypes.length) {
                return _CustomVehicleCard(
                  selected:
                      selectedId == 'custom-manual',
                  vehicleName: customName,
                  vehiclePrice: customPrice,
                  onTap: () {
                    _showCustomVehicleDialog(
                      context,
                    );
                  },
                );
              }

              final vehicle = kVehicleTypes[index];
              final selected =
                  selectedId == vehicle.id;

              final price = vehicle.isSpecial
                  ? 'Pilih tipe'
                  : vehicle.bisaNon
                      ? Fmt.rupiah(
                          vehicle.nonHidraulik ?? 0,
                        )
                      : Fmt.rupiah(
                          vehicle.hidraulik ?? 0,
                        );

              return GestureDetector(
                onTap: () {
                  FocusScope.of(context).unfocus();
                  ctrl.selectVtype(vehicle);
                },
                child: AnimatedContainer(
                  duration:
                      const Duration(milliseconds: 150),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.accentBg
                        : AppColors.surface,
                    borderRadius:
                        BorderRadius.circular(12),
                    border: Border.all(
                      color: selected
                          ? AppColors.accent
                          : AppColors.border,
                      width: selected ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      Text(
                        vehicle.ikon,
                        style:
                            const TextStyle(fontSize: 22),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        vehicle.nama,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow:
                            TextOverflow.ellipsis,
                        style: GoogleFonts.dmSans(
                          fontSize: 11,
                          fontWeight:
                              FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        price,
                        maxLines: 1,
                        overflow:
                            TextOverflow.ellipsis,
                        style:
                            GoogleFonts.spaceMono(
                          fontSize: 10,
                          fontWeight:
                              FontWeight.w700,
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }),
      ],
    );
  }

  Future<void> _showCustomVehicleDialog(
    BuildContext context,
  ) async {
    FocusScope.of(context).unfocus();

    ctrl.customNamaCtrl.text =
        ctrl.customVehicleName.value;

    ctrl.customHargaCtrl.text =
        ctrl.customVehiclePrice.value > 0
            ? ctrl.customVehiclePrice.value
                .toStringAsFixed(0)
            : '';

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: AppColors.surface,
          insetPadding:
              const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(16),
            side: const BorderSide(
              color: AppColors.border,
            ),
          ),
          child: SingleChildScrollView(
            keyboardDismissBehavior:
                ScrollViewKeyboardDismissBehavior
                    .onDrag,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Kendaraan Custom',
                  style: GoogleFonts.dmSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Masukkan jenis kendaraan dan harga layanan utama.',
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    color: AppColors.text3,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'JENIS KENDARAAN',
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text2,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 5),
                TextField(
                  controller: ctrl.customNamaCtrl,
                  autofocus: true,
                  textCapitalization:
                      TextCapitalization.words,
                  textInputAction:
                      TextInputAction.next,
                  scrollPadding: EdgeInsets.only(
                    bottom: MediaQuery.of(
                              dialogContext,
                            ).viewInsets.bottom +
                        140,
                  ),
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    color: AppColors.text,
                  ),
                  decoration:
                      const InputDecoration(
                    hintText:
                        'Contoh: Bus Pariwisata',
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'HARGA LAYANAN',
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text2,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 5),
                TextField(
                  controller: ctrl.customHargaCtrl,
                  keyboardType:
                      TextInputType.number,
                  textInputAction:
                      TextInputAction.done,
                  scrollPadding: EdgeInsets.only(
                    bottom: MediaQuery.of(
                              dialogContext,
                            ).viewInsets.bottom +
                        140,
                  ),
                  style:
                      GoogleFonts.spaceMono(
                    fontSize: 13,
                    color: AppColors.text,
                  ),
                  decoration:
                      const InputDecoration(
                    hintText: 'Contoh: 120000',
                    prefixText: 'Rp ',
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        'Batal',
                        onTap: () {
                          FocusScope.of(
                            dialogContext,
                          ).unfocus();

                          Navigator.pop(
                            dialogContext,
                            false,
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: AppButton(
                        'Gunakan',
                        variant:
                            BtnVariant.solid,
                        onTap: () {
                          final nama = ctrl
                              .customNamaCtrl.text
                              .trim();

                          final harga =
                              Fmt.parseMoney(
                            ctrl.customHargaCtrl.text,
                          );

                          final success = ctrl
                              .selectCustomVehicle(
                            nama: nama,
                            harga: harga,
                          );

                          if (!success) return;

                          FocusScope.of(
                            dialogContext,
                          ).unfocus();

                          Navigator.pop(
                            dialogContext,
                            true,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (result == true) {
      Get.snackbar(
        'Berhasil',
        'Kendaraan custom berhasil digunakan',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}

class _CustomVehicleCard extends StatelessWidget {
  final bool selected;
  final String vehicleName;
  final double vehiclePrice;
  final VoidCallback onTap;

  const _CustomVehicleCard({
    required this.selected,
    required this.vehicleName,
    required this.vehiclePrice,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasValue =
        vehicleName.isNotEmpty && vehiclePrice > 0;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration:
            const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.amberBg
              : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? AppColors.amber
                : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.add_circle_outline_rounded,
              size: 25,
              color: AppColors.amber,
            ),
            const SizedBox(height: 4),
            Text(
              hasValue
                  ? vehicleName
                  : 'Kendaraan Custom',
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.dmSans(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: selected
                    ? AppColors.amber
                    : AppColors.text,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              hasValue
                  ? Fmt.rupiah(vehiclePrice)
                  : 'Input jenis & harga',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.spaceMono(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: AppColors.amber,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WashTypeSection extends StatelessWidget {
  final KasirController ctrl;

  const _WashTypeSection({
    required this.ctrl,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final vehicle = ctrl.selVtype.value;
      final selectedWash =
          ctrl.selWash.value;

      if (ctrl.isCustomVehicle) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.amberBg,
            borderRadius:
                BorderRadius.circular(8),
            border: Border.all(
              color: AppColors.amberB,
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline,
                size: 18,
                color: AppColors.amber,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Kendaraan custom memakai harga manual dan tidak memerlukan pilihan jenis cuci.',
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    color: AppColors.amber,
                  ),
                ),
              ),
            ],
          ),
        );
      }

      return Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const SectionHeader('Jenis Cuci'),
          Row(
            children: [
              Expanded(
                child: _WashBtn(
                  ikon: '🔧',
                  label: 'Hidraulik',
                  sub: 'Cuci Kolong',
                  price:
                      vehicle?.bisaHidraulik ==
                              true
                          ? Fmt.rupiah(
                              vehicle?.hidraulik ??
                                  0,
                            )
                          : 'N/A',
                  enabled:
                      vehicle?.bisaHidraulik ==
                          true,
                  selected:
                      selectedWash ==
                          'hidraulik',
                  onTap: () {
                    if (vehicle == null) {
                      Get.snackbar(
                        'Info',
                        'Pilih kendaraan dahulu',
                        snackPosition:
                            SnackPosition.BOTTOM,
                      );
                      return;
                    }

                    ctrl.setWash('hidraulik');
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _WashBtn(
                  ikon: '🚿',
                  label: 'Non Hidraulik',
                  sub: 'Body Only',
                  price:
                      vehicle?.bisaNon == true
                          ? vehicle!.isSpecial
                              ? 'Pilih tipe'
                              : Fmt.rupiah(
                                  vehicle
                                          .nonHidraulik ??
                                      0,
                                )
                          : 'N/A',
                  enabled:
                      vehicle?.bisaNon == true,
                  selected:
                      selectedWash ==
                          'non-hidraulik',
                  onTap: () async {
                    if (vehicle == null) {
                      Get.snackbar(
                        'Info',
                        'Pilih kendaraan dahulu',
                        snackPosition:
                            SnackPosition.BOTTOM,
                      );
                      return;
                    }

                    if (vehicle.id == 'hiace') {
                      final type =
                          await _showHiaceDialog(
                        context,
                      );

                      if (type == null) return;

                      ctrl.hiaceType.value = type;
                    }

                    ctrl.setWash(
                      'non-hidraulik',
                    );
                  },
                ),
              ),
            ],
          ),
          if (vehicle?.catatan.isNotEmpty ==
              true)
            Padding(
              padding:
                  const EdgeInsets.only(top: 8),
              child: Text(
                '⚠ ${vehicle!.catatan}',
                style: GoogleFonts.dmSans(
                  fontSize: 11,
                  color: AppColors.amber,
                ),
              ),
            ),
        ],
      );
    });
  }

  Future<String?> _showHiaceDialog(
    BuildContext context,
  ) {
    return showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text(
            'Pilih Tipe Hiace',
            style: GoogleFonts.dmSans(
              color: AppColors.text,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(
                  'Hiace Premium - ${Fmt.rupiah(60000)}',
                  style: GoogleFonts.dmSans(
                    color: AppColors.text,
                  ),
                ),
                onTap: () {
                  Navigator.pop(
                    dialogContext,
                    'premium',
                  );
                },
              ),
              ListTile(
                title: Text(
                  'Hiace Commuter - ${Fmt.rupiah(55000)}',
                  style: GoogleFonts.dmSans(
                    color: AppColors.text,
                  ),
                ),
                onTap: () {
                  Navigator.pop(
                    dialogContext,
                    'commuter',
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WashBtn extends StatelessWidget {
  final String ikon;
  final String label;
  final String sub;
  final String price;
  final bool enabled;
  final bool selected;
  final VoidCallback onTap;

  const _WashBtn({
    required this.ikon,
    required this.label,
    required this.sub,
    required this.price,
    required this.enabled,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration:
            const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.cyanBg
              : enabled
                  ? AppColors.surface
                  : AppColors.surface2,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected
                ? AppColors.cyanB
                : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Opacity(
          opacity: enabled ? 1 : 0.35,
          child: Column(
            children: [
              Text(
                ikon,
                style:
                    const TextStyle(fontSize: 20),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: GoogleFonts.dmSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? AppColors.cyan
                      : AppColors.text,
                ),
              ),
              Text(
                sub,
                textAlign: TextAlign.center,
                style: GoogleFonts.dmSans(
                  fontSize: 10,
                  color: AppColors.text3,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                price,
                style: GoogleFonts.spaceMono(
                  fontSize: 11,
                  color: selected
                      ? AppColors.cyan
                      : AppColors.text2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KarpetSection extends StatelessWidget {
  final KasirController ctrl;

  const _KarpetSection({
    required this.ctrl,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          'Cuci Karpet (Opsional)',
        ),
        Obx(() {
          final selected =
              ctrl.selKarpet.value;

          return Row(
            children: [
              Expanded(
                child: _KarpetBtn(
                  ikon: '🔲',
                  label: 'Karpet Kecil',
                  price:
                      Fmt.rupiah(kKarpetKecil),
                  selected: selected == 'kecil',
                  onTap: () {
                    ctrl.toggleKarpet('kecil');
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _KarpetBtn(
                  ikon: '⬜',
                  label: 'Karpet Besar',
                  price:
                      Fmt.rupiah(kKarpetBesar),
                  selected: selected == 'besar',
                  onTap: () {
                    ctrl.toggleKarpet('besar');
                  },
                ),
              ),
            ],
          );
        }),
      ],
    );
  }
}

class _KarpetBtn extends StatelessWidget {
  final String ikon;
  final String label;
  final String price;
  final bool selected;
  final VoidCallback onTap;

  const _KarpetBtn({
    required this.ikon,
    required this.label,
    required this.price,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration:
            const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.amberBg
              : AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected
                ? AppColors.amberB
                : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              ikon,
              style:
                  const TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.dmSans(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: selected
                    ? AppColors.amber
                    : AppColors.text,
              ),
            ),
            Text(
              price,
              style: GoogleFonts.spaceMono(
                fontSize: 11,
                color: AppColors.amber,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExtrasSection extends StatelessWidget {
  final KasirController ctrl;

  const _ExtrasSection({
    required this.ctrl,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          'Layanan Tambahan (Opsional)',
        ),
        Obx(() {
          final selectedIds =
              ctrl.selExtras.toList();

          return Column(
            children: kExtras.map((extra) {
              final isSelected =
                  selectedIds.contains(extra.id);

              return GestureDetector(
                onTap: () {
                  ctrl.toggleExtra(extra.id);
                },
                child: AnimatedContainer(
                  duration: const Duration(
                    milliseconds: 120,
                  ),
                  margin: const EdgeInsets.only(
                    bottom: 6,
                  ),
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.greenBg
                        : AppColors.surface,
                    borderRadius:
                        BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.greenB
                          : AppColors.border,
                      width:
                          isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        extra.ikon,
                        style: const TextStyle(
                          fontSize: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,
                          children: [
                            Text(
                              extra.nama,
                              style:
                                  GoogleFonts.dmSans(
                                fontSize: 12,
                                fontWeight:
                                    FontWeight.w600,
                                color:
                                    AppColors.text,
                              ),
                            ),
                            Text(
                              '${extra.desc} • ${Fmt.rupiah(extra.harga)}',
                              style:
                                  GoogleFonts.dmSans(
                                fontSize: 10,
                                color:
                                    AppColors.text3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.green
                              : Colors.transparent,
                          borderRadius:
                              BorderRadius.circular(
                            4,
                          ),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.green
                                : AppColors.border2,
                            width: 1.5,
                          ),
                        ),
                        child: isSelected
                            ? const Icon(
                                Icons.check,
                                size: 12,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        }),
      ],
    );
  }
}

class _TambahanSection extends StatelessWidget {
  final KasirController ctrl;

  const _TambahanSection({
    required this.ctrl,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          'Biaya Tambahan (Opsional)',
        ),
        Text(
          'Untuk biaya tambahan di luar harga layanan utama.',
          style: GoogleFonts.dmSans(
            fontSize: 11,
            color: AppColors.text3,
          ),
        ),
        const SizedBox(height: 8),
        Obx(() {
          final items =
              ctrl.tambahan.toList();

          return Column(
            children: items
                .asMap()
                .entries
                .map((entry) {
              final index = entry.key;
              final item = entry.value;

              return Padding(
                padding:
                    const EdgeInsets.only(
                  bottom: 8,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        onChanged: (value) {
                          item.nama = value;
                          ctrl.refreshTambahan();
                        },
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          color: AppColors.text,
                        ),
                        decoration:
                            const InputDecoration(
                          hintText:
                              'Nama biaya',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 110,
                      child: TextField(
                        keyboardType:
                            TextInputType.number,
                        onChanged: (value) {
                          item.harga =
                              Fmt.parseMoney(
                            value,
                          );

                          ctrl.refreshTambahan();
                        },
                        style:
                            GoogleFonts.spaceMono(
                          fontSize: 12,
                          color: AppColors.text,
                        ),
                        decoration:
                            const InputDecoration(
                          hintText: 'Rp',
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () {
                        ctrl.removeTambahan(
                          index,
                        );
                      },
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color:
                              AppColors.redBg,
                          borderRadius:
                              BorderRadius.circular(
                            6,
                          ),
                          border: Border.all(
                            color:
                                AppColors.redB,
                          ),
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 15,
                          color: AppColors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          );
        }),
        const SizedBox(height: 6),
        AppButton(
          '+ Tambah Biaya',
          variant: BtnVariant.blue,
          full: true,
          onTap: ctrl.addTambahan,
        ),
      ],
    );
  }
}

class _DiscSection extends StatelessWidget {
  final KasirController ctrl;

  const _DiscSection({
    required this.ctrl,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        const SectionHeader('Diskon'),
        TextField(
          controller: ctrl.discCtrl,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          style: GoogleFonts.spaceMono(
            fontSize: 13,
            color: AppColors.text,
          ),
          decoration: const InputDecoration(
            hintText: 'Diskon (Rp)',
          ),
        ),
      ],
    );
  }
}

class _CartPanel extends StatelessWidget {
  final KasirController ctrl;
  final bool mobile;

  const _CartPanel({
    required this.ctrl,
    this.mobile = false,
  });

  @override
  Widget build(BuildContext context) {
    if (!mobile) {
      return Container(
        color: AppColors.bg,
        child: Column(
          children: [
            _CartHeader(ctrl: ctrl),
            Expanded(
              child:
                  _OrderSummary(ctrl: ctrl),
            ),
            _PaymentFooter(ctrl: ctrl),
          ],
        ),
      );
    }

    return Container(
      color: AppColors.bg,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final keyboardOpen =
              MediaQuery.of(context)
                      .viewInsets
                      .bottom >
                  0;

          return SingleChildScrollView(
            keyboardDismissBehavior:
                ScrollViewKeyboardDismissBehavior
                    .onDrag,
            padding:
                const EdgeInsets.only(bottom: 16),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    constraints.maxHeight,
              ),
              child: Column(
                children: [
                  if (!keyboardOpen)
                    _CartHeader(ctrl: ctrl),
                  if (!keyboardOpen)
                    SizedBox(
                      height:
                          constraints.maxHeight >
                                  650
                              ? 250
                              : 170,
                      child: _OrderSummary(
                        ctrl: ctrl,
                      ),
                    ),
                  if (keyboardOpen)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets
                          .symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration:
                          const BoxDecoration(
                        color: AppColors.bg2,
                        border: Border(
                          bottom: BorderSide(
                            color:
                                AppColors.border,
                          ),
                        ),
                      ),
                      child: Text(
                        'Pembayaran',
                        style:
                            GoogleFonts.dmSans(
                          fontSize: 14,
                          fontWeight:
                              FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                  _PaymentFooter(ctrl: ctrl),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CartHeader extends StatelessWidget {
  final KasirController ctrl;

  const _CartHeader({
    required this.ctrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 14,
      ),
      decoration: const BoxDecoration(
        color: AppColors.bg2,
        border: Border(
          bottom: BorderSide(
            color: AppColors.border,
          ),
        ),
      ),
      child:
          ValueListenableBuilder<TextEditingValue>(
        valueListenable: ctrl.platCtrl,
        builder: (
          context,
          platValue,
          _,
        ) {
          return ValueListenableBuilder<
              TextEditingValue>(
            valueListenable: ctrl.merkCtrl,
            builder: (
              context,
              merkValue,
              __,
            ) {
              final plat = platValue.text;
              final merk = merkValue.text;

              return Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ringkasan Order',
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      fontWeight:
                          FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                  Text(
                    plat.isNotEmpty
                        ? '🚗 $plat${merk.isNotEmpty ? ' · $merk' : ''}'
                        : 'Pilih jenis kendaraan dan layanan',
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      color: AppColors.text3,
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _OrderSummary extends StatelessWidget {
  final KasirController ctrl;

  const _OrderSummary({
    required this.ctrl,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final items = ctrl.orderItems;
      final discount = ctrl.disc;

      if (items.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              const Text(
                '🚗',
                style:
                    TextStyle(fontSize: 48),
              ),
              const SizedBox(height: 12),
              Text(
                'Belum ada layanan dipilih.\nPilih kendaraan di tab Layanan.',
                textAlign: TextAlign.center,
                style: GoogleFonts.dmSans(
                  fontSize: 12,
                  color: AppColors.text3,
                ),
              ),
            ],
          ),
        );
      }

      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ...items.map(
            (item) => Container(
              margin:
                  const EdgeInsets.only(
                bottom: 8,
              ),
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius:
                    BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.border,
                ),
              ),
              child: Row(
                children: [
                  Text(
                    item.ikon,
                    style: const TextStyle(
                      fontSize: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item.nama,
                      style:
                          GoogleFonts.dmSans(
                        fontSize: 12,
                        fontWeight:
                            FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                  Text(
                    Fmt.rupiah(item.harga),
                    style:
                        GoogleFonts.spaceMono(
                      fontSize: 13,
                      fontWeight:
                          FontWeight.w700,
                      color: AppColors.green,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (discount > 0)
            Container(
              margin:
                  const EdgeInsets.only(
                bottom: 8,
              ),
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: AppColors.redBg,
                borderRadius:
                    BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.redB,
                ),
              ),
              child: Row(
                children: [
                  const Text(
                    '🏷️',
                    style: TextStyle(
                      fontSize: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Diskon',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.red,
                      ),
                    ),
                  ),
                  Text(
                    '- ${Fmt.rupiah(discount)}',
                    style:
                        GoogleFonts.spaceMono(
                      fontSize: 12,
                      color: AppColors.red,
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    });
  }
}

class _PaymentFooter extends StatelessWidget {
  final KasirController ctrl;

  const _PaymentFooter({
    required this.ctrl,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final subtotal = ctrl.subtotal;
      final discount = ctrl.disc;
      final total = ctrl.total;
      final metode = ctrl.payMode.value;
      final cash = ctrl.cashIn;
      final change = ctrl.kembalian;

      return Container(
        width: double.infinity,
        padding:
            const EdgeInsets.fromLTRB(
          14,
          14,
          14,
          18,
        ),
        decoration: const BoxDecoration(
          color: AppColors.bg2,
          border: Border(
            top: BorderSide(
              color: AppColors.border,
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _summaryRow(
              'Subtotal',
              Fmt.rupiah(subtotal),
            ),
            _summaryRow(
              'Diskon',
              '- ${Fmt.rupiah(discount)}',
              red: true,
            ),
            const Divider(
              color: AppColors.border,
              height: 18,
            ),
            Row(
              children: [
                Text(
                  'TOTAL',
                  style: GoogleFonts.dmSans(
                    fontSize: 16,
                    fontWeight:
                        FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                const Spacer(),
                Text(
                  Fmt.rupiah(total),
                  style:
                      GoogleFonts.spaceMono(
                    fontSize: 16,
                    fontWeight:
                        FontWeight.w700,
                    color: AppColors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _PaymentMethodButton(
                  label: 'Tunai',
                  icon: '💵',
                  active:
                      metode == 'Tunai',
                  onTap: () {
                    ctrl.setPayMode('Tunai');
                  },
                ),
                const SizedBox(width: 6),
                _PaymentMethodButton(
                  label: 'QRIS',
                  icon: '📱',
                  active: metode == 'QRIS',
                  onTap: () {
                    ctrl.setPayMode('QRIS');
                  },
                ),
                const SizedBox(width: 6),
                _PaymentMethodButton(
                  label: 'Transfer',
                  icon: '🏦',
                  active:
                      metode == 'Transfer',
                  onTap: () {
                    ctrl.setPayMode(
                      'Transfer',
                    );
                  },
                ),
              ],
            ),
            if (metode == 'Tunai') ...[
              const SizedBox(height: 10),
              TextField(
                controller: ctrl.cashCtrl,
                keyboardType:
                    TextInputType.number,
                textInputAction:
                    TextInputAction.done,
                scrollPadding:
                    EdgeInsets.only(
                  bottom:
                      MediaQuery.of(context)
                              .viewInsets
                              .bottom +
                          180,
                ),
                onSubmitted: (_) {
                  FocusScope.of(context)
                      .unfocus();
                },
                style:
                    GoogleFonts.spaceMono(
                  fontSize: 13,
                  color: AppColors.text,
                ),
                decoration:
                    const InputDecoration(
                  labelText: 'Jumlah Bayar',
                  hintText:
                      'Masukkan uang pelanggan',
                  prefixText: 'Rp ',
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    'Kembalian',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: AppColors.text2,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    cash <= 0
                        ? 'Rp 0'
                        : change >= 0
                            ? Fmt.rupiah(
                                change,
                              )
                            : 'Kurang ${Fmt.rupiah(-change)}',
                    style:
                        GoogleFonts.spaceMono(
                      fontSize: 12,
                      fontWeight:
                          FontWeight.w700,
                      color: cash <= 0
                          ? AppColors.text2
                          : change >= 0
                              ? AppColors.green
                              : AppColors.red,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  FocusScope.of(context)
                      .unfocus();

                  final transaction =
                      await ctrl.prosesTx();

                  if (transaction == null ||
                      !context.mounted) {
                    return;
                  }

                  final settings =
                      SettingsController
                          .to.settings.value;

                  showDialog<void>(
                    context: context,
                    builder: (
                      dialogContext,
                    ) {
                      return InvoiceSheet(
                        tx: transaction,
                        cfg: settings,
                        onClose: () {
                          Navigator.pop(
                            dialogContext,
                          );
                        },
                        onNewTx: () {
                          Navigator.pop(
                            dialogContext,
                          );

                          ctrl.reset();
                        },
                      );
                    },
                  );
                },
                style:
                    ElevatedButton.styleFrom(
                  backgroundColor:
                      AppColors.accent,
                  foregroundColor:
                      Colors.white,
                  padding:
                      const EdgeInsets.symmetric(
                    vertical: 14,
                  ),
                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  '✓ Proses Transaksi',
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    fontWeight:
                        FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _summaryRow(
    String label,
    String value, {
    bool red = false,
  }) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 3,
      ),
      child: Row(
        children: [
          Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 12,
              color: red
                  ? AppColors.red
                  : AppColors.text2,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style:
                GoogleFonts.spaceMono(
              fontSize: 12,
              color: red
                  ? AppColors.red
                  : AppColors.text2,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodButton
    extends StatelessWidget {
  final String label;
  final String icon;
  final bool active;
  final VoidCallback onTap;

  const _PaymentMethodButton({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration:
              const Duration(milliseconds: 120),
          padding:
              const EdgeInsets.symmetric(
            horizontal: 4,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: active
                ? AppColors.accentBg
                : AppColors.surface,
            borderRadius:
                BorderRadius.circular(8),
            border: Border.all(
              color: active
                  ? AppColors.accent
                  : AppColors.border,
              width: active ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              Text(
                icon,
                style:
                    const TextStyle(fontSize: 12),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow:
                      TextOverflow.ellipsis,
                  style: GoogleFonts.dmSans(
                    fontSize: 10.5,
                    fontWeight:
                        FontWeight.w600,
                    color: active
                        ? AppColors.accent
                        : AppColors.text2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}