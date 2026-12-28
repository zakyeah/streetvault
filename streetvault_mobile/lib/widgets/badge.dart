import 'package:flutter/material.dart';

class ConditionBadge extends StatelessWidget {
  final String type;
  const ConditionBadge({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final isThrift = type == 'THRIFT';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isThrift ? const Color(0xFFFFEFD5) : const Color(0xFFE6F0FF),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        type,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: isThrift ? const Color(0xFFB86E00) : const Color(0xFF224466),
        ),
      ),
    );
  }
}