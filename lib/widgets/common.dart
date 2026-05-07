import 'package:flutter/material.dart';
import '../constants.dart';

Widget buildPanel({required Widget child}) {
  return Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0x0FFFFFFF),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.border),
    ),
    child: child,
  );
}

Widget buildChipBtn({required String label, required bool active, required Color color, required VoidCallback onTap}) {
  return GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: active ? color.withValues(alpha: 0.19) : Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: active ? color : Colors.white.withValues(alpha: 0.2), width: active ? 1.5 : 1),
      ),
      child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: active ? color : AppColors.textSub)),
    ),
  );
}

Widget buildNumField({required String hint, required String value, required ValueChanged<String> onChanged}) {
  return TextField(
    controller: TextEditingController(text: value)..selection = TextSelection.collapsed(offset: value.length),
    keyboardType: TextInputType.number,
    style: const TextStyle(fontSize: 13, color: AppColors.textPrim),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.textDim, fontSize: 13),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.1),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: const BorderSide(color: AppColors.blue)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      isDense: true,
    ),
    onChanged: onChanged,
  );
}
