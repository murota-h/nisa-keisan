import 'package:flutter/material.dart';
import '../constants.dart';

class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final String? sub;
  final bool glow;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    this.sub,
    this.glow = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0x66000000),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.21)),
        boxShadow: glow ? [BoxShadow(color: color.withValues(alpha: 0.18), blurRadius: 18)] : null,
      ),
      child: Column(
        children: [
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, color: AppColors.textMute, fontWeight: FontWeight.w600, letterSpacing: 0.04)),
          const SizedBox(height: 4),
          Text(value,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: color, height: 1.2)),
          if (sub != null) ...[
            const SizedBox(height: 3),
            Text(sub!, textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, color: AppColors.textMute)),
          ],
        ],
      ),
    );
  }
}
