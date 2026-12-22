import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/kora_colors.dart';
import 'annual_plan_screen.dart';
import 'chat_screen.dart';
import 'goals_screen.dart';
import 'home_screen.dart';
import 'metrics_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  void _goToTab(int index) {
    if (_currentIndex == index) return;
    HapticFeedback.selectionClick();
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final kora = context.koraColors;

    final screens = [
      HomeScreen(onNavigateTab: _goToTab),
      const AnnualPlanScreen(),
      const ChatScreen(),
      const GoalsScreen(),
      const MetricsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: _KoraBottomBar(
        currentIndex: _currentIndex,
        onSelect: _goToTab,
        surfaceColor: kora.surfaceContainerHigh,
        borderColor: cs.outlineVariant,
      ),
    );
  }
}

class _KoraBottomBar extends StatelessWidget {
  const _KoraBottomBar({
    required this.currentIndex,
    required this.onSelect,
    required this.surfaceColor,
    required this.borderColor,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;
  final Color surfaceColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final scaffoldBg = Theme.of(context).scaffoldBackgroundColor;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return SizedBox(
      height: 76 + bottomPadding,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          // Barra base
          Container(
            height: 68 + bottomPadding,
            padding: EdgeInsets.only(bottom: bottomPadding),
            decoration: BoxDecoration(
              color: surfaceColor,
              border: Border(
                top: BorderSide(color: borderColor, width: 1),
              ),
            ),
            child: Row(
              children: [
                _NavTabItem(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  label: 'Inicio',
                  selected: currentIndex == 0,
                  onTap: () => onSelect(0),
                ),
                _NavTabItem(
                  icon: Icons.calendar_month_outlined,
                  activeIcon: Icons.calendar_month_rounded,
                  label: 'Plan',
                  selected: currentIndex == 1,
                  onTap: () => onSelect(1),
                ),
                // Espacio para el botón central elevado de Chat
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onSelect(2),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 7),
                        child: Text(
                          'Chat',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: currentIndex == 2
                                ? FontWeight.w700
                                : FontWeight.w600,
                            color: currentIndex == 2
                                ? cs.secondary
                                : cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                _NavTabItem(
                  icon: Icons.savings_outlined,
                  activeIcon: Icons.savings_rounded,
                  label: 'Metas',
                  selected: currentIndex == 3,
                  onTap: () => onSelect(3),
                ),
                _NavTabItem(
                  icon: Icons.pie_chart_outline_rounded,
                  activeIcon: Icons.pie_chart_rounded,
                  label: 'Métricas',
                  selected: currentIndex == 4,
                  onTap: () => onSelect(4),
                ),
              ],
            ),
          ),

          // Botón central terracota elevado de Chat Rápido
          Positioned(
            bottom: 24 + bottomPadding,
            child: GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                onSelect(2);
              },
              child: AnimatedScale(
                scale: currentIndex == 2 ? 1.06 : 1.0,
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutBack,
                child: Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scaffoldBg,
                  ),
                  padding: const EdgeInsets.all(4),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: cs.secondary,
                      boxShadow: Theme.of(context).brightness == Brightness.light
                          ? [
                              BoxShadow(
                                color: cs.secondary.withOpacity(0.35),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: Icon(
                      Icons.chat_bubble_rounded,
                      color: cs.onSecondary,
                      size: 26,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavTabItem extends StatelessWidget {
  const _NavTabItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: selected ? cs.primaryContainer : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Icon(
                selected ? activeIcon : icon,
                size: 22,
                color: selected ? cs.onPrimaryContainer : cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? cs.primary : cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
