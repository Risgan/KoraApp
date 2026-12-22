import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/kora_colors.dart';
import '../../domain/models/models.dart';
import '../../domain/services/csv_exporter.dart';
import '../providers/kora_provider.dart';
import '../widgets/member_avatar.dart';
import 'onboarding_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final kora = context.koraColors;
    final provider = context.watch<KoraProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes del Hogar')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // 1. Perfil activo
          Text('Perfil activo en este celular', style: tt.titleSmall),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _MemberChoiceCard(
                  member: MemberProfile.johnRueda,
                  selected: provider.activeMember == MemberProfile.johnRueda,
                  accent: kora.johnAvatar,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    provider.selectMember(MemberProfile.johnRueda);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MemberChoiceCard(
                  member: MemberProfile.lauraCelemin,
                  selected: provider.activeMember == MemberProfile.lauraCelemin,
                  accent: kora.lauraAvatar,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    provider.selectMember(MemberProfile.lauraCelemin);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          // 2. Apariencia
          Text('Apariencia', style: tt.titleSmall),
          const SizedBox(height: 10),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                value: ThemeMode.system,
                icon: Icon(Icons.brightness_auto_rounded, size: 18),
                label: Text('Auto'),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                icon: Icon(Icons.light_mode_rounded, size: 18),
                label: Text('Claro'),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                icon: Icon(Icons.dark_mode_rounded, size: 18),
                label: Text('AMOLED'),
              ),
            ],
            selected: {provider.themeMode},
            onSelectionChanged: (set) => provider.setThemeMode(set.first),
          ),
          const SizedBox(height: 22),

          // 3. Hogar y Finanzas
          Text('Hogar y Finanzas', style: tt.titleSmall),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.home_rounded),
                  title: const Text('Nombre del hogar'),
                  subtitle: Text(provider.household.name),
                  trailing: const Icon(Icons.edit_rounded, size: 18),
                  onTap: () => _editHouseholdName(context, provider),
                ),
                const Divider(),
                const ListTile(
                  leading: Icon(Icons.attach_money_rounded),
                  title: Text('Moneda'),
                  subtitle: Text('COP \$ — Peso colombiano'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // 4. Categorías y Diccionario del Chat
          Row(
            children: [
              Expanded(
                child: Text(
                  'Categorías y Diccionario del Chat',
                  style: tt.titleSmall,
                ),
              ),
              TextButton.icon(
                onPressed: () => _showAddCategoryDialog(context, provider),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Nueva'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < provider.categories.length; i++) ...[
                  if (i > 0) const Divider(),
                  _CategoryDictionaryTile(category: provider.categories[i]),
                ],
              ],
            ),
          ),
          const SizedBox(height: 22),

          // 5. Recordatorios
          Text('Recordatorios de pagos fijos', style: tt.titleSmall),
          const SizedBox(height: 10),
          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.notifications_active_rounded),
              title: const Text('Avisar 2 días antes'),
              subtitle: Text(
                'Alertas visuales en Inicio a las ${provider.reminderHour}:00',
              ),
              value: provider.remindersEnabled,
              onChanged: (v) => provider.setRemindersEnabled(v),
            ),
          ),
          const SizedBox(height: 22),

          // 6. Datos y Respaldo
          Text('Datos y Sincronización', style: tt.titleSmall),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    provider.isCloudSynced
                        ? Icons.cloud_done_rounded
                        : Icons.smartphone_rounded,
                    color: provider.isCloudSynced ? kora.healthy : kora.info,
                  ),
                  title: Text(
                    provider.isCloudSynced
                        ? 'Conectado a Firebase Firestore'
                        : 'Modo Local (sin nube)',
                  ),
                  subtitle: Text(
                    provider.isCloudSynced
                        ? 'Sincronización en tiempo real + soporte offline activo'
                        : 'Tus datos se guardan en este celular. Agrega google-services.json para sincronizar ambos Samsung A35.',
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.file_download_rounded),
                  title: const Text('Exportar todos los datos a CSV'),
                  subtitle: const Text('Compatible con Excel y Google Sheets'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    try {
                      await CsvExporter.exportAndShare(
                        transactions: provider.transactions,
                        categories: provider.categories,
                        fileName: 'kora_respaldo_${DateTime.now().year}.csv',
                      );
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error al exportar: $e')),
                        );
                      }
                    }
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.menu_book_rounded),
                  title: const Text('Ver guía de uso (Onboarding)'),
                  subtitle: const Text('Repasa cómo funciona Kora paso a paso'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const OnboardingScreen(isReplay: true),
                      ),
                    );
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: const Text('Kora'),
                  subtitle: Text(
                    'Versión ${AppConstants.appVersion} · Hogar Forero Celemín',
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editHouseholdName(
    BuildContext context,
    KoraProvider provider,
  ) async {
    final ctrl = TextEditingController(text: provider.household.name);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nombre del hogar'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      await provider.updateHouseholdName(result);
    }
  }

  Future<void> _showAddCategoryDialog(
    BuildContext context,
    KoraProvider provider,
  ) async {
    final nameCtrl = TextEditingController();
    final kwCtrl = TextEditingController();
    var selectedColor = AppConstants.categoryPalette.first;
    var selectedIcon = 'category';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Nueva categoría'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: kwCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Palabras clave (separadas por coma)',
                    hintText: 'ej: mascotas, veterinario, concentrado',
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AppConstants.categoryPalette.map((hex) {
                    return GestureDetector(
                      onTap: () => setState(() => selectedColor = hex),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Color(hex),
                          shape: BoxShape.circle,
                          border: selectedColor == hex
                              ? Border.all(
                                  color: Theme.of(ctx).colorScheme.onSurface,
                                  width: 2.5,
                                )
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    'shopping_cart',
                    'pets',
                    'school',
                    'checkroom',
                    'favorite',
                    'celebration',
                    'category',
                  ].map((iconName) {
                    final isSel = selectedIcon == iconName;
                    return InkWell(
                      onTap: () => setState(() => selectedIcon = iconName),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isSel
                              ? Theme.of(ctx).colorScheme.primaryContainer
                              : null,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child:
                            Icon(AppConstants.iconForName(iconName), size: 20),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                if (name.isEmpty) return;
                final kws = kwCtrl.text
                    .split(',')
                    .map((e) => e.trim().toLowerCase())
                    .where((e) => e.isNotEmpty)
                    .toList();
                await provider.saveCategory(
                  Category(
                    id: 'cat_${const Uuid().v4().substring(0, 8)}',
                    name: name,
                    iconName: selectedIcon,
                    colorHex: selectedColor,
                    keywords: kws,
                    sortOrder: provider.categories.length + 1,
                  ),
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Crear'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MemberChoiceCard extends StatelessWidget {
  const _MemberChoiceCard({
    required this.member,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final MemberProfile member;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Material(
      color: cs.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: selected ? accent : cs.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              MemberAvatar(memberId: member.id, size: 38),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.firstName,
                      style:
                          tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      selected ? 'Activo' : 'Cambiar',
                      style: tt.bodySmall?.copyWith(
                        color: selected ? accent : cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                Icon(Icons.check_circle_rounded, color: accent, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryDictionaryTile extends StatelessWidget {
  const _CategoryDictionaryTile({required this.category});

  final Category category;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<KoraProvider>();
    final catColor = Color(category.colorHex);

    return ExpansionTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: catColor.withOpacity(0.14),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          AppConstants.iconForName(category.iconName),
          color: catColor,
          size: 20,
        ),
      ),
      title: Text(category.name),
      subtitle: Text('${category.keywords.length} palabras clave'),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ...category.keywords.map(
                (kw) => InputChip(
                  label: Text(kw),
                  onDeleted: () => provider.removeKeyword(category.id, kw),
                ),
              ),
              ActionChip(
                avatar: const Icon(Icons.add_rounded, size: 16),
                label: const Text('Agregar palabra'),
                onPressed: () async {
                  final ctrl = TextEditingController();
                  final kw = await showDialog<String>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text('Palabra clave para ${category.name}'),
                      content: TextField(
                        controller: ctrl,
                        autofocus: true,
                        decoration: const InputDecoration(
                          hintText: 'Ej: d1, rapi, parqueadero',
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: const Text('Cancelar'),
                        ),
                        FilledButton(
                          onPressed: () =>
                              Navigator.of(ctx).pop(ctrl.text.trim()),
                          child: const Text('Agregar'),
                        ),
                      ],
                    ),
                  );
                  if (kw != null && kw.isNotEmpty) {
                    await provider.learnKeyword(category.id, kw);
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
