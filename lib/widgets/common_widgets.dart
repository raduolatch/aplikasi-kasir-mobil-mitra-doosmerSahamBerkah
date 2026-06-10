import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_theme.dart';

// ── AppTag ────────────────────────────────────────────────────────
class AppTag extends StatelessWidget {
  final String label;
  final TagVariant variant;

  const AppTag(this.label, {super.key, this.variant = TagVariant.neutral});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: variant.bg,
      borderRadius: BorderRadius.circular(99),
      border: Border.all(color: variant.border),
    ),
    child: Text(
      label,
      style: GoogleFonts.dmSans(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: variant.textColor,
        letterSpacing: 0.3,
      ),
    ),
  );
}

// ── AppButton ─────────────────────────────────────────────────────
enum BtnVariant { solid, ghost, green, red, blue, amber }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final BtnVariant variant;
  final bool full;
  final bool big;
  final String? leading;

  const AppButton(
    this.label, {
    super.key,
    this.onTap,
    this.variant = BtnVariant.ghost,
    this.full    = false,
    this.big     = false,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    Color bg, fg, bd;
    switch (variant) {
      case BtnVariant.solid:
        bg = AppColors.accent; fg = Colors.white; bd = AppColors.accent;
      case BtnVariant.green:
        bg = AppColors.greenBg; fg = AppColors.green; bd = AppColors.greenB;
      case BtnVariant.red:
        bg = AppColors.redBg; fg = AppColors.red; bd = AppColors.redB;
      case BtnVariant.blue:
        bg = AppColors.accentBg; fg = AppColors.accent; bd = AppColors.accentB;
      case BtnVariant.amber:
        bg = AppColors.amberBg; fg = AppColors.amber; bd = AppColors.amberB;
      default:
        bg = AppColors.surface2; fg = AppColors.text; bd = AppColors.border;
    }

    final child = Row(
      mainAxisSize: full ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (leading != null) ...[
          Text(leading!, style: TextStyle(fontSize: big ? 16 : 13)),
          const SizedBox(width: 6),
        ],
        Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: big ? 14 : 12,
            fontWeight: FontWeight.w600,
            color: fg,
          ),
        ),
      ],
    );

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: full ? double.infinity : null,
        padding: EdgeInsets.symmetric(
          horizontal: 14,
          vertical: big ? 12 : 8,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: bd),
        ),
        child: child,
      ),
    );
  }
}

// ── StatCard ──────────────────────────────────────────────────────
class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String? sub;

  const StatCard({super.key, required this.label, required this.value, this.sub});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: GoogleFonts.dmSans(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.text2,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: GoogleFonts.spaceMono(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        if (sub != null) ...[
          const SizedBox(height: 2),
          Text(sub!, style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.text3)),
        ],
      ],
    ),
  );
}

// ── SectionHeader ─────────────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  final String title;

  const SectionHeader(this.title, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        Text(
          title.toUpperCase(),
          style: GoogleFonts.dmSans(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.text3,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(width: 8),
        const Expanded(child: Divider(color: AppColors.border, thickness: 1)),
      ],
    ),
  );
}

// ── BlockCard (tabel container) ───────────────────────────────────
class BlockCard extends StatelessWidget {
  final Widget? header;
  final Widget child;

  const BlockCard({super.key, this.header, required this.child});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (header != null) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: header,
          ),
          const Divider(height: 1, color: AppColors.border),
        ],
        child,
      ],
    ),
  );
}

// ── ToggleRow ─────────────────────────────────────────────────────
class ToggleRow extends StatelessWidget {
  final String label;
  final String? sub;
  final bool value;
  final ValueChanged<bool> onChanged;

  const ToggleRow({
    super.key,
    required this.label,
    this.sub,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.text)),
            if (sub != null) Text(sub!, style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.text3)),
          ],
        ),
      ),
      Switch(
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.green,
        inactiveTrackColor: AppColors.border,
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
    ],
  );
}
