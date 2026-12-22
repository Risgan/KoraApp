# Equipo de Agentes — Kora

**Kora** es una aplicación móvil nativa en **Flutter (Dart 3.5 / Material 3)** + **Firebase Firestore & Auth Anónimo** (100% gratuita) para el presupuesto anual, gastos fijos, chat rápido de gastos y metas de ahorro del hogar de **John Rueda** y **Laura Celemín** (Samsung Galaxy A35, moneda `COP $`).

## Documentos Fuente del Proyecto
* [DEFINICION_PROYECTO.md](DEFINICION_PROYECTO.md) — Alcance funcional, 8 pantallas y plan por fases.
* [ARQUITECTURA.md](ARQUITECTURA.md) — Stack Flutter 3.24.0 / Dart 3.5.0, estructura `kora_app/`, modelos, Firestore y `ChatExpenseParser`.
* [DISENO_UX_UI.md](DISENO_UX_UI.md) — Identidad visual ("fintech doméstico cálido"), tokens Material 3 (Claro + Oscuro AMOLED) y especificación de las 8 pantallas.
* [firestore.rules](firestore.rules) — Reglas de seguridad para `households/kora_hogar`.

## Roles del Equipo (Skills Persistentes en `.agents/skills/`)
Al trabajar en nuevas funcionalidades, correcciones o fases de **Kora**, coordina estos 4 roles especializados (puedes cargar su `SKILL.md` o invocarlos como subagentes):

1. **`kora-architect`** (`.agents/skills/kora-architect/SKILL.md`): Arquitectura Flutter/Firebase, modelos, reglas de seguridad y contratos de datos.
2. **`kora-ux-ui`** (`.agents/skills/kora-ux-ui/SKILL.md`): Identidad visual, modo claro/oscuro AMOLED, componentes Material 3 y experiencia de usuario.
3. **`kora-flutter-dev`** (`.agents/skills/kora-flutter-dev/SKILL.md`): Implementación en `kora_app/`, `ChatExpenseParser`, `fl_chart`, Firebase/fallback local y compilación `.apk`.
4. **`kora-qa`** (`.agents/skills/kora-qa/SKILL.md`): Pruebas unitarias (`flutter test`), `flutter analyze`, validación de cálculos financieros COP y calidad visual.
