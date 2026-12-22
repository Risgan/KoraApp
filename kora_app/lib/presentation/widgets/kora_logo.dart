import 'package:flutter/material.dart';

/// Logo oficial minimalista de Kora (`assets/icon/kora_icon.png`).
class KoraLogo extends StatelessWidget {
  const KoraLogo({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.26),
        boxShadow: [
          BoxShadow(
            color: cs.primary.withOpacity(0.24),
            blurRadius: size * 0.28,
            offset: Offset(0, size * 0.09),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.26),
        child: Image.asset(
          'assets/icon/kora_icon.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
