import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/theme/kora_colors.dart';
import '../providers/kora_provider.dart';
import '../widgets/kora_logo.dart';
import '../widgets/member_avatar.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.isReplay = false});

  final bool isReplay;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageCtrl = PageController();
  int _page = 0;

  static const int _totalPages = 4;

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    HapticFeedback.lightImpact();
    if (widget.isReplay) {
      if (mounted) Navigator.of(context).pop();
      return;
    }
    await context.read<KoraProvider>().completeOnboarding();
  }

  void _next() {
    HapticFeedback.selectionClick();
    if (_page < _totalPages - 1) {
      _pageCtrl.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final kora = context.koraColors;

    final slides = [
      _OnboardingSlideData(
        title: 'Bienvenidos a Kora',
        description:
            'Finanzas del hogar claras y compartidas para John Rueda y Laura Celemín, en pesos colombianos (COP \$) y sincronizadas entre ambos celulares.',
        illustration: _WelcomeIllustration(kora: kora),
      ),
      _OnboardingSlideData(
        title: 'Chat Rápido en 3 segundos',
        description:
            'Anota gastos escribiendo natural como en WhatsApp y confirma en 1 toque. Kora aprende tus palabras favoritas.',
        illustration: _ChatIllustration(cs: cs, tt: tt),
      ),
      _OnboardingSlideData(
        title: 'Plan Anual y Pagos Fijos',
        description:
            'Organiza cada año con checklist de pagos fijos, topes mensuales por categoría y compras puntuales de 1 sola vez.',
        illustration: _PlanIllustration(cs: cs, kora: kora, tt: tt),
      ),
      _OnboardingSlideData(
        title: 'Metas de Ahorro y Métricas',
        description:
            'Crea alcancías para viajes y compras con cuota mensual sugerida, y analiza tus gastos por Día, Mes y Año con exportación a Excel/CSV.',
        illustration: _GoalsMetricsIllustration(cs: cs, kora: kora, tt: tt),
      ),
    ];

    final isLast = _page == _totalPages - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Barra superior con botón Saltar / Cerrar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  if (widget.isReplay)
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    )
                  else
                    const SizedBox(width: 48),
                  const Spacer(),
                  if (!isLast)
                    TextButton(
                      onPressed: _finish,
                      child: const Text('Saltar'),
                    )
                  else
                    const SizedBox(height: 48),
                ],
              ),
            ),

            // Slides
            Expanded(
              child: PageView.builder(
                controller: _pageCtrl,
                itemCount: slides.length,
                onPageChanged: (idx) => setState(() => _page = idx),
                itemBuilder: (context, idx) {
                  final slide = slides[idx];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        slide.illustration,
                        const SizedBox(height: 36),
                        Text(
                          slide.title,
                          textAlign: TextAlign.center,
                          style: tt.headlineMedium,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          slide.description,
                          textAlign: TextAlign.center,
                          style: tt.bodyMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Indicador de puntos animado + CTA
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_totalPages, (idx) {
                      final active = idx == _page;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOutCubic,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 26 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active ? cs.secondary : cs.outlineVariant,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: isLast ? cs.secondary : cs.primary,
                        foregroundColor: isLast ? cs.onSecondary : cs.onPrimary,
                      ),
                      onPressed: _next,
                      child: Text(
                        isLast
                            ? (widget.isReplay ? '¡Entendido!' : '¡Empezar!')
                            : 'Siguiente',
                        style: tt.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isLast ? cs.onSecondary : cs.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSlideData {
  const _OnboardingSlideData({
    required this.title,
    required this.description,
    required this.illustration,
  });

  final String title;
  final String description;
  final Widget illustration;
}

class _WelcomeIllustration extends StatelessWidget {
  const _WelcomeIllustration({required this.kora});

  final KoraSemanticColors kora;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: 240,
      height: 200,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            cs.primaryContainer.withOpacity(0.85),
            cs.secondaryContainer.withOpacity(0.85),
          ],
        ),
        borderRadius: BorderRadius.circular(32),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          KoraLogo(size: 84),
          SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              MemberAvatar(memberId: 'john_rueda', size: 38, showBorder: true),
              SizedBox(width: 10),
              MemberAvatar(
                memberId: 'laura_celemin',
                size: 38,
                showBorder: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChatIllustration extends StatelessWidget {
  const _ChatIllustration({required this.cs, required this.tt});

  final ColorScheme cs;
  final TextTheme tt;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 270,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: cs.secondaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                '"almuerzo 20mil"',
                style: tt.labelMedium?.copyWith(color: cs.onSecondaryContainer),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                '"uber 14.5k ayer"',
                style: tt.labelMedium?.copyWith(color: cs.onPrimaryContainer),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(Icons.check_circle_rounded, color: cs.primary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'pague internet 90mil → Listo',
                    style: tt.bodySmall?.copyWith(
                      color: cs.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanIllustration extends StatelessWidget {
  const _PlanIllustration({
    required this.cs,
    required this.kora,
    required this.tt,
  });

  final ColorScheme cs;
  final KoraSemanticColors kora;
  final TextTheme tt;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        children: [
          _MiniCheckRow(
            icon: Icons.home_rounded,
            label: 'Arriendo',
            status: 'Pagado',
            color: kora.healthy,
            tt: tt,
          ),
          const SizedBox(height: 10),
          _MiniCheckRow(
            icon: Icons.bolt_rounded,
            label: 'Energía / Luz',
            status: 'Vence pronto',
            color: cs.secondary,
            tt: tt,
          ),
          const SizedBox(height: 10),
          _MiniCheckRow(
            icon: Icons.shopping_bag_rounded,
            label: 'SOAT (1 vez)',
            status: 'Junio',
            color: cs.tertiary,
            tt: tt,
          ),
        ],
      ),
    );
  }
}

class _MiniCheckRow extends StatelessWidget {
  const _MiniCheckRow({
    required this.icon,
    required this.label,
    required this.status,
    required this.color,
    required this.tt,
  });

  final IconData icon;
  final String label;
  final String status;
  final Color color;
  final TextTheme tt;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withOpacity(0.14),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: color.withOpacity(0.14),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            status,
            style: tt.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _GoalsMetricsIllustration extends StatelessWidget {
  const _GoalsMetricsIllustration({
    required this.cs,
    required this.kora,
    required this.tt,
  });

  final ColorScheme cs;
  final KoraSemanticColors kora;
  final TextTheme tt;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.beach_access_rounded, color: cs.secondary, size: 22),
              const SizedBox(width: 8),
              Text(
                'Vacaciones',
                style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Text(
                '68%',
                style: tt.labelMedium?.copyWith(color: kora.healthy),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: 0.68,
              minHeight: 10,
              color: cs.secondary,
              backgroundColor: cs.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _MiniBar(height: 36, color: cs.primary),
              _MiniBar(height: 56, color: cs.secondary),
              _MiniBar(height: 44, color: cs.tertiary),
              _MiniBar(height: 68, color: kora.healthy),
              _MiniBar(height: 48, color: cs.secondary),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniBar extends StatelessWidget {
  const _MiniBar({required this.height, required this.color});

  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }
}
