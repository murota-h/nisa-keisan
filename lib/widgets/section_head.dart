import 'package:flutter/material.dart';

class SectionHead extends StatelessWidget {
  final String text;
  const SectionHead(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(text,
          style: const TextStyle(fontSize: 14, color: Color(0xFFE2E8F0), fontWeight: FontWeight.w800)),
    );
  }
}
