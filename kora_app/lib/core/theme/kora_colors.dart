import 'package:flutter/material.dart';

@immutable
class KoraSemanticColors extends ThemeExtension<KoraSemanticColors> {
  const KoraSemanticColors({
    required this.healthy,
    required this.healthyContainer,
    required this.warning,
    required this.warningContainer,
    required this.exceeded,
    required this.exceededContainer,
    required this.info,
    required this.infoContainer,
    required this.johnAvatar,
    required this.johnOnAvatar,
    required this.johnContainer,
    required this.johnOnContainer,
    required this.lauraAvatar,
    required this.lauraOnAvatar,
    required this.lauraContainer,
    required this.lauraOnContainer,
    required this.surfaceContainerHigh,
  });

  final Color healthy;
  final Color healthyContainer;
  final Color warning;
  final Color warningContainer;
  final Color exceeded;
  final Color exceededContainer;
  final Color info;
  final Color infoContainer;

  final Color johnAvatar;
  final Color johnOnAvatar;
  final Color johnContainer;
  final Color johnOnContainer;

  final Color lauraAvatar;
  final Color lauraOnAvatar;
  final Color lauraContainer;
  final Color lauraOnContainer;

  final Color surfaceContainerHigh;

  static const light = KoraSemanticColors(
    healthy: Color(0xFF10B981),
    healthyContainer: Color(0xFFD1FAE5),
    warning: Color(0xFFCA8A04),
    warningContainer: Color(0xFFFEF9C3),
    exceeded: Color(0xFFF43F5E),
    exceededContainer: Color(0xFFFFE4E6),
    info: Color(0xFF2563EB),
    infoContainer: Color(0xFFDBEAFE),
    johnAvatar: Color(0xFF2563EB),
    johnOnAvatar: Color(0xFFFFFFFF),
    johnContainer: Color(0xFFDBEAFE),
    johnOnContainer: Color(0xFF1E3A8A),
    lauraAvatar: Color(0xFF0D9488),
    lauraOnAvatar: Color(0xFFFFFFFF),
    lauraContainer: Color(0xFFCCFBF1),
    lauraOnContainer: Color(0xFF115E59),
    surfaceContainerHigh: Color(0xFFFFFFFF),
  );

  static const dark = KoraSemanticColors(
    healthy: Color(0xFF34D399),
    healthyContainer: Color(0xFF064E3B),
    warning: Color(0xFFFACC15),
    warningContainer: Color(0xFF3A3007),
    exceeded: Color(0xFFFB7185),
    exceededContainer: Color(0xFF4C0519),
    info: Color(0xFF38BDF8),
    infoContainer: Color(0xFF123552),
    johnAvatar: Color(0xFF60A5FA),
    johnOnAvatar: Color(0xFF0B1F42),
    johnContainer: Color(0xFF13294B),
    johnOnContainer: Color(0xFFDBEAFE),
    lauraAvatar: Color(0xFF2DD4BF),
    lauraOnAvatar: Color(0xFF042F2E),
    lauraContainer: Color(0xFF0F3D36),
    lauraOnContainer: Color(0xFFCCFBF1),
    surfaceContainerHigh: Color(0xFF101827),
  );

  /// Devuelve el color de semáforo según ratio (0.0 .. >1.0)
  Color trafficLightColor(double ratio) {
    if (ratio > 1.0) return exceeded;
    if (ratio >= 0.8) return warning;
    return healthy;
  }

  Color trafficLightContainer(double ratio) {
    if (ratio > 1.0) return exceededContainer;
    if (ratio >= 0.8) return warningContainer;
    return healthyContainer;
  }

  @override
  KoraSemanticColors copyWith({
    Color? healthy,
    Color? healthyContainer,
    Color? warning,
    Color? warningContainer,
    Color? exceeded,
    Color? exceededContainer,
    Color? info,
    Color? infoContainer,
    Color? johnAvatar,
    Color? johnOnAvatar,
    Color? johnContainer,
    Color? johnOnContainer,
    Color? lauraAvatar,
    Color? lauraOnAvatar,
    Color? lauraContainer,
    Color? lauraOnContainer,
    Color? surfaceContainerHigh,
  }) {
    return KoraSemanticColors(
      healthy: healthy ?? this.healthy,
      healthyContainer: healthyContainer ?? this.healthyContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      exceeded: exceeded ?? this.exceeded,
      exceededContainer: exceededContainer ?? this.exceededContainer,
      info: info ?? this.info,
      infoContainer: infoContainer ?? this.infoContainer,
      johnAvatar: johnAvatar ?? this.johnAvatar,
      johnOnAvatar: johnOnAvatar ?? this.johnOnAvatar,
      johnContainer: johnContainer ?? this.johnContainer,
      johnOnContainer: johnOnContainer ?? this.johnOnContainer,
      lauraAvatar: lauraAvatar ?? this.lauraAvatar,
      lauraOnAvatar: lauraOnAvatar ?? this.lauraOnAvatar,
      lauraContainer: lauraContainer ?? this.lauraContainer,
      lauraOnContainer: lauraOnContainer ?? this.lauraOnContainer,
      surfaceContainerHigh: surfaceContainerHigh ?? this.surfaceContainerHigh,
    );
  }

  @override
  KoraSemanticColors lerp(ThemeExtension<KoraSemanticColors>? other, double t) {
    if (other is! KoraSemanticColors) return this;
    return KoraSemanticColors(
      healthy: Color.lerp(healthy, other.healthy, t)!,
      healthyContainer: Color.lerp(healthyContainer, other.healthyContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t)!,
      exceeded: Color.lerp(exceeded, other.exceeded, t)!,
      exceededContainer: Color.lerp(exceededContainer, other.exceededContainer, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      johnAvatar: Color.lerp(johnAvatar, other.johnAvatar, t)!,
      johnOnAvatar: Color.lerp(johnOnAvatar, other.johnOnAvatar, t)!,
      johnContainer: Color.lerp(johnContainer, other.johnContainer, t)!,
      johnOnContainer: Color.lerp(johnOnContainer, other.johnOnContainer, t)!,
      lauraAvatar: Color.lerp(lauraAvatar, other.lauraAvatar, t)!,
      lauraOnAvatar: Color.lerp(lauraOnAvatar, other.lauraOnAvatar, t)!,
      lauraContainer: Color.lerp(lauraContainer, other.lauraContainer, t)!,
      lauraOnContainer: Color.lerp(lauraOnContainer, other.lauraOnContainer, t)!,
      surfaceContainerHigh:
          Color.lerp(surfaceContainerHigh, other.surfaceContainerHigh, t)!,
    );
  }
}

extension KoraColorsBuildContext on BuildContext {
  KoraSemanticColors get koraColors =>
      Theme.of(this).extension<KoraSemanticColors>() ?? KoraSemanticColors.light;
}
