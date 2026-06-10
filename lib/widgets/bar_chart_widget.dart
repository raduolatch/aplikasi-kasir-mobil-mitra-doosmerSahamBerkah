import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_theme.dart';

class BarChartWidget extends StatelessWidget {
  final List<Map<String, dynamic>> data; // [{label, rev}]

  const BarChartWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final maxRev = data.fold<double>(0, (m, d) => m < (d['rev'] as double) ? (d['rev'] as double) : m);
    final maxVal = maxRev < 1 ? 1.0 : maxRev;

    return SizedBox(
      height: 100,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: data.map((d) {
          final rev   = d['rev'] as double;
          final label = d['label'] as String;
          final ratio = rev / maxVal;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Flexible(
                    child: FractionallySizedBox(
                      alignment: Alignment.bottomCenter,
                      heightFactor: ratio.clamp(0.02, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: rev > 0 ? AppColors.accent : AppColors.surface3,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: GoogleFonts.dmSans(fontSize: 9, color: AppColors.text3),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
