import 'package:flutter/material.dart';
import '../../core/theme/kora_colors.dart';
import '../../core/theme/kora_theme.dart';

class TrafficLightBar extends StatelessWidget {
  const TrafficLightBar({
    super.key,
    required this.ratio,
    this.height = 10,
    this.customColor,
  });

  final double ratio;
  final double height;
  final Color? customColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final kora = context.koraColors;
    final color = customColor ?? kora.trafficLightColor(ratio);
    final clamped = ratio.clamp(0.0, 1.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: Container(
        height: height,
        width: double.infinity,
        color: cs.surfaceContainerHighest,
        alignment: Alignment.centerLeft,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: clamped),
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) {
            return FractionallySizedBox(
              widthFactor: value,
              child: Container(
                height: height,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(height),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class TrafficLightBadge extends StatelessWidget {
  const TrafficLightBadge({super.key, required this.ratio, this.label});

  final double ratio;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final kora = context.koraColors;
    final fg = kora.trafficLightColor(ratio);
    final bg = kora.trafficLightContainer(ratio);
    final pct = (ratio * 100).round();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label ?? '$pct%',
            style: KoraTheme.tabular(Theme.of(context).textTheme.labelMedium)
                .copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}
