import 'package:flutter/material.dart';

class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key, this.compact = false});
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: compact ? 36 : 48,
          height: compact ? 36 : 48,
          decoration: BoxDecoration(
            color: const Color(0xFF0E6DE5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.shield_outlined, color: Colors.white),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('CampusFix', style: TextStyle(fontSize: compact ? 17 : 23, fontWeight: FontWeight.w800)),
            if (!compact)
              const Text('A better campus, together.', style: TextStyle(fontSize: 12, color: Color(0xFF718096))),
          ],
        ),
      ],
    );
  }
}