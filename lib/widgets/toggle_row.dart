import 'package:flutter/material.dart';
import '../constants.dart';

class ToggleRow extends StatelessWidget {
  final bool value;
  final String label;
  final String statusText;
  final Color statusColor;
  final Color toggleColor;
  final ValueChanged<bool> onChanged;

  const ToggleRow({
    super.key,
    required this.value,
    required this.label,
    required this.statusText,
    required this.statusColor,
    required this.onChanged,
    this.toggleColor = AppColors.blue,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Toggle(value: value, color: toggleColor, onChanged: onChanged),
        const SizedBox(width: 8),
        Expanded(
          child: Row(
            children: [
              Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textPrim, fontWeight: FontWeight.w600)),
              const SizedBox(width: 6),
              Text(statusText, style: TextStyle(fontSize: 11, color: statusColor, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ],
    );
  }
}

class AppToggle extends StatelessWidget {
  final bool value;
  final Color color;
  final ValueChanged<bool> onChanged;

  const AppToggle({super.key, required this.value, required this.onChanged, this.color = AppColors.blue});

  @override
  Widget build(BuildContext context) => _Toggle(value: value, color: color, onChanged: onChanged);
}

class _Toggle extends StatelessWidget {
  final bool value;
  final Color color;
  final ValueChanged<bool> onChanged;

  const _Toggle({required this.value, required this.color, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 42,
        height: 24,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: value ? color : const Color(0x1AFFFFFF),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.all(3),
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 4)],
            ),
          ),
        ),
      ),
    );
  }
}
