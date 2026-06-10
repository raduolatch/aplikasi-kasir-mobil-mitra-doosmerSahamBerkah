import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../controllers/auth_controller.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final users = AuthController.to.users;

      return SingleChildScrollView(
        padding: EdgeInsets.all(
          MediaQuery.of(context).size.width < 600 ? 14 : 24,
        ),
        child: BlockCard(
          header: Row(
            children: [
              Expanded(
                child: Text(
                  'Pengguna',
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
              ),
              AppButton(
                '+ Tambah',
                variant: BtnVariant.solid,
                onTap: () => _showAddDialog(context),
              ),
            ],
          ),
          child: users.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      'Belum ada pengguna',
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
                      (states) => states.contains(WidgetState.hovered)
                          ? AppColors.surface2
                          : Colors.transparent,
                    ),
                    columnSpacing: 24,
                    headingTextStyle: GoogleFonts.dmSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text3,
                      letterSpacing: 0.5,
                    ),
                    columns: const [
                      DataColumn(label: Text('USERNAME')),
                      DataColumn(label: Text('NAMA')),
                      DataColumn(label: Text('ROLE')),
                      DataColumn(label: Text('TERAKHIR LOGIN')),
                      DataColumn(label: Text('')),
                    ],
                    rows: users.map((user) {
                      return DataRow(
                        cells: [
                          DataCell(
                            Text(
                              user.username,
                              style: GoogleFonts.spaceMono(
                                fontSize: 12,
                                color: AppColors.text,
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              user.nama,
                              style: GoogleFonts.dmSans(
                                fontSize: 12,
                                color: AppColors.text,
                              ),
                            ),
                          ),
                          DataCell(
                            AppTag(
                              user.role,
                              variant: user.isAdmin
                                  ? TagVariant.red
                                  : TagVariant.blue,
                            ),
                          ),
                          DataCell(
                            Text(
                              user.lastLogin,
                              style: GoogleFonts.dmSans(
                                fontSize: 11,
                                color: AppColors.text3,
                              ),
                            ),
                          ),
                          DataCell(
                            user.isAdmin
                                ? const SizedBox.shrink()
                                : AppButton(
                                    'Hapus',
                                    variant: BtnVariant.red,
                                    onTap: () => _confirmDelete(
                                      context,
                                      user.id,
                                      user.nama,
                                    ),
                                  ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
        ),
      );
    });
  }

  void _confirmDelete(
    BuildContext context,
    int id,
    String nama,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColors.border),
          ),
          title: Text(
            'Hapus Pengguna?',
            style: GoogleFonts.dmSans(
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          content: Text(
            'Hapus akun "$nama"?',
            style: GoogleFonts.dmSans(
              color: AppColors.text2,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Batal',
                style: GoogleFonts.dmSans(
                  color: AppColors.text2,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                await AuthController.to.deleteUser(id);

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
              },
              child: Text(
                'Hapus',
                style: GoogleFonts.dmSans(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showAddDialog(BuildContext context) {
    final userCtrl = TextEditingController();
    final namaCtrl = TextEditingController();
    final passCtrl = TextEditingController();

    String role = 'kasir';
    bool isSaving = false;
    bool obscurePassword = true;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final keyboardHeight =
                MediaQuery.of(context).viewInsets.bottom;
            final screenHeight =
                MediaQuery.of(context).size.height;

            return Dialog(
              backgroundColor: AppColors.surface,
              insetPadding: EdgeInsets.fromLTRB(
                16,
                24,
                16,
                keyboardHeight > 0 ? 12 : 24,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(
                  color: AppColors.border,
                ),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 460,
                  maxHeight: screenHeight -
                      keyboardHeight -
                      48,
                ),
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tambah Pengguna',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 16,
                                    fontWeight:
                                        FontWeight.w700,
                                    color: AppColors.text,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Buat akun admin atau kasir baru',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 12,
                                    color: AppColors.text3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: isSaving
                                ? null
                                : () {
                                    FocusScope.of(context)
                                        .unfocus();
                                    Navigator.pop(
                                      dialogContext,
                                    );
                                  },
                            icon: const Icon(
                              Icons.close,
                              color: AppColors.text2,
                            ),
                            tooltip: 'Tutup',
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      _field(
                        context: context,
                        label: 'USERNAME',
                        controller: userCtrl,
                        hint: 'Username',
                        enabled: !isSaving,
                        textInputAction:
                            TextInputAction.next,
                      ),
                      const SizedBox(height: 12),

                      _field(
                        context: context,
                        label: 'NAMA LENGKAP',
                        controller: namaCtrl,
                        hint: 'Nama lengkap',
                        enabled: !isSaving,
                        textInputAction:
                            TextInputAction.next,
                        textCapitalization:
                            TextCapitalization.words,
                      ),
                      const SizedBox(height: 12),

                      _field(
                        context: context,
                        label: 'PASSWORD',
                        controller: passCtrl,
                        hint: 'Password',
                        enabled: !isSaving,
                        obscure: obscurePassword,
                        textInputAction:
                            TextInputAction.done,
                        suffixIcon: IconButton(
                          onPressed: isSaving
                              ? null
                              : () {
                                  setDialogState(() {
                                    obscurePassword =
                                        !obscurePassword;
                                  });
                                },
                          icon: Icon(
                            obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: AppColors.text2,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      Text(
                        'ROLE',
                        style: GoogleFonts.dmSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text2,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 5),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface2,
                          borderRadius:
                              BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.border,
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: role,
                            dropdownColor:
                                AppColors.surface2,
                            isExpanded: true,
                            style: GoogleFonts.dmSans(
                              fontSize: 13,
                              color: AppColors.text,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'kasir',
                                child: Text('Kasir'),
                              ),
                              DropdownMenuItem(
                                value: 'admin',
                                child: Text('Admin'),
                              ),
                            ],
                            onChanged: isSaving
                                ? null
                                : (value) {
                                    if (value == null) {
                                      return;
                                    }

                                    setDialogState(() {
                                      role = value;
                                    });
                                  },
                          ),
                        ),
                      ),

                      const SizedBox(height: 22),

                      Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              'Batal',
                              onTap: isSaving
                                  ? null
                                  : () {
                                      FocusScope.of(context)
                                          .unfocus();
                                      Navigator.pop(
                                        dialogContext,
                                      );
                                    },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: AppButton(
                              isSaving
                                  ? 'Menyimpan...'
                                  : 'Simpan',
                              variant: BtnVariant.solid,
                              onTap: isSaving
                                  ? null
                                  : () async {
                                      FocusScope.of(context)
                                          .unfocus();

                                      final username =
                                          userCtrl.text.trim();
                                      final nama =
                                          namaCtrl.text.trim();
                                      final password =
                                          passCtrl.text;

                                      if (username.isEmpty) {
                                        Get.snackbar(
                                          'Error',
                                          'Username wajib diisi',
                                          snackPosition:
                                              SnackPosition
                                                  .BOTTOM,
                                        );
                                        return;
                                      }

                                      if (nama.isEmpty) {
                                        Get.snackbar(
                                          'Error',
                                          'Nama lengkap wajib diisi',
                                          snackPosition:
                                              SnackPosition
                                                  .BOTTOM,
                                        );
                                        return;
                                      }

                                      if (password.isEmpty) {
                                        Get.snackbar(
                                          'Error',
                                          'Password wajib diisi',
                                          snackPosition:
                                              SnackPosition
                                                  .BOTTOM,
                                        );
                                        return;
                                      }

                                      setDialogState(() {
                                        isSaving = true;
                                      });

                                      try {
                                        final error =
                                            await AuthController
                                                .to
                                                .addUser(
                                          username: username,
                                          nama: nama,
                                          password: password,
                                          role: role,
                                        );

                                        if (error != null) {
                                          if (dialogContext
                                              .mounted) {
                                            setDialogState(() {
                                              isSaving = false;
                                            });
                                          }

                                          Get.snackbar(
                                            'Error',
                                            error,
                                            snackPosition:
                                                SnackPosition
                                                    .BOTTOM,
                                          );
                                          return;
                                        }

                                        if (dialogContext
                                            .mounted) {
                                          Navigator.pop(
                                            dialogContext,
                                          );
                                        }

                                        Get.snackbar(
                                          'Berhasil',
                                          'Pengguna ditambahkan',
                                          snackPosition:
                                              SnackPosition
                                                  .BOTTOM,
                                        );
                                      } catch (error) {
                                        if (dialogContext
                                            .mounted) {
                                          setDialogState(() {
                                            isSaving = false;
                                          });
                                        }

                                        Get.snackbar(
                                          'Error',
                                          'Gagal menambahkan pengguna: $error',
                                          snackPosition:
                                              SnackPosition
                                                  .BOTTOM,
                                        );
                                      }
                                    },
                            ),
                          ),
                        ],
                      ),

                      SizedBox(
                        height: keyboardHeight > 0 ? 12 : 0,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      userCtrl.dispose();
      namaCtrl.dispose();
      passCtrl.dispose();
    });
  }

  Widget _field({
    required BuildContext context,
    required String label,
    required TextEditingController controller,
    required String hint,
    bool obscure = false,
    bool enabled = true,
    TextInputAction textInputAction =
        TextInputAction.next,
    TextCapitalization textCapitalization =
        TextCapitalization.none,
    Widget? suffixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.text2,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          enabled: enabled,
          obscureText: obscure,
          textInputAction: textInputAction,
          textCapitalization: textCapitalization,
          scrollPadding: EdgeInsets.only(
            bottom:
                MediaQuery.of(context).viewInsets.bottom +
                    140,
          ),
          onSubmitted: textInputAction ==
                  TextInputAction.done
              ? (_) => FocusScope.of(context).unfocus()
              : null,
          style: GoogleFonts.dmSans(
            fontSize: 13,
            color: AppColors.text,
          ),
          decoration: InputDecoration(
            hintText: hint,
            suffixIcon: suffixIcon,
          ),
        ),
      ],
    );
  }
}