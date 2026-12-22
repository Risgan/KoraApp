import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/theme/kora_colors.dart';
import '../../domain/models/member_profile.dart';
import '../providers/kora_provider.dart';
import '../widgets/kora_logo.dart';
import '../widgets/member_avatar.dart';

class ProfileSelectorScreen extends StatefulWidget {
  const ProfileSelectorScreen({super.key});

  @override
  State<ProfileSelectorScreen> createState() => _ProfileSelectorScreenState();
}

class _ProfileSelectorScreenState extends State<ProfileSelectorScreen> {
  MemberProfile? _selecting;

  Future<void> _onSelect(MemberProfile member) async {
    if (_selecting != null) return;
    HapticFeedback.lightImpact();
    setState(() => _selecting = member);
    await Future.delayed(const Duration(milliseconds: 220));
    if (!mounted) return;
    await context.read<KoraProvider>().selectMember(member);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final kora = context.koraColors;
    final provider = context.watch<KoraProvider>();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            children: [
              const Spacer(flex: 2),
              const KoraLogo(size: 72),
              const SizedBox(height: 20),
              Text(
                'Bienvenido a Kora',
                style: tt.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                '${provider.household.name} · COP \$',
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              const Spacer(flex: 2),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '¿Quién eres en este celular?',
                  style: tt.titleMedium,
                ),
              ),
              const SizedBox(height: 14),
              _ProfileCard(
                member: MemberProfile.johnRueda,
                subtitle: 'Registrar gastos y ahorros como John',
                accentColor: kora.johnAvatar,
                isLoading: _selecting == MemberProfile.johnRueda,
                onTap: () => _onSelect(MemberProfile.johnRueda),
              ),
              const SizedBox(height: 12),
              _ProfileCard(
                member: MemberProfile.lauraCelemin,
                subtitle: 'Registrar gastos y ahorros como Laura',
                accentColor: kora.lauraAvatar,
                isLoading: _selecting == MemberProfile.lauraCelemin,
                onTap: () => _onSelect(MemberProfile.lauraCelemin),
              ),
              const Spacer(flex: 3),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    provider.isCloudSynced
                        ? Icons.cloud_done_rounded
                        : Icons.smartphone_rounded,
                    size: 16,
                    color: cs.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    provider.isCloudSynced
                        ? 'Sincronizado en tiempo real'
                        : 'Modo local listo · Sincronizable con Firebase',
                    style: tt.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Podrás cambiar de perfil en cualquier momento en Ajustes',
                style: tt.labelSmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.member,
    required this.subtitle,
    required this.accentColor,
    required this.isLoading,
    required this.onTap,
  });

  final MemberProfile member;
  final String subtitle;
  final Color accentColor;
  final bool isLoading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Material(
      color: cs.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: isLoading ? accentColor : cs.outlineVariant,
          width: isLoading ? 2 : 1.5,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: SizedBox(
          height: 88,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                MemberAvatar(memberId: member.id, size: 52),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(member.displayName, style: tt.titleMedium),
                      const SizedBox(height: 2),
                      Text(subtitle, style: tt.bodySmall),
                    ],
                  ),
                ),
                if (isLoading)
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: accentColor,
                    ),
                  )
                else
                  Icon(
                    Icons.chevron_right_rounded,
                    color: cs.onSurfaceVariant,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
