# 🎨 Kora — Sistema de Diseño y Especificación UX/UI

> **Guía completa de identidad visual, tokens de diseño (Material 3) y experiencia de usuario para Kora**, optimizada para pantallas **Super AMOLED 6.6" (1080×2340, 120Hz)** de los **Samsung Galaxy A35** de John Rueda y Laura Celemín.

---

## 1. Identidad de Marca — **Kora**

### 1.1. Personalidad Visual
**Kora** (*el núcleo financiero del hogar*) adopta una estética **fresca, limpia, luminosa y moderna** basada en **Verde Esmeralda + Azul Zafiro/Cielo**:
* **Cero tonos café, tierra, beige o naranja/terracota:** paleta 100% limpia y cristalina que luce impecable tanto de día como en pantallas AMOLED de noche.
* **Serena y clara:** mucho aire visual, tarjetas nítidas, jerarquía tipográfica limpia para cifras en **COP `$`** y color usado con intención.
* **Compartida y humana:** las acciones de **John Rueda (`JR`)** y **Laura Celemín (`LC`)** se distinguen al instante con acentos Azul y Turquesa/Esmeralda.
* **Nativa Android 14/15 (One UI):** diseño *edge-to-edge*, animaciones fluidas a 120Hz, modo oscuro azul noche profundo para AMOLED y soporte de dictado por voz nativo de Samsung.

### 1.2. Concepto de Ícono de App (Adaptive Icon)
* **Fondo (`ic_launcher_background`):** Gradiente limpio diagonal de **Verde Esmeralda (`#0F766E`)** hacia **Azul Zafiro profundo (`#1D4ED8`)**.
* **Símbolo central (`ic_launcher_foreground`):** Trazo geométrico minimalista en **Blanco Hielo (`#F5F8FA`)** que fusiona un techo de hogar curvo con un núcleo circular, acentuado con un destello **Azul Cielo (`#38BDF8`)**.
* **Versión Monocromática (`monochrome`):** Silueta limpia para iconos temáticos de Material You / One UI.

---

## 2. Sistema de Diseño (Tokens Material 3)

### 2.1. Paleta de Colores — Modo Claro y Modo Oscuro AMOLED

> **Principio de superficies:**
> * En **Modo Claro**, el fondo base es **Blanco-Hielo (`#F5F8FA`)** —fresco y limpio— con tarjetas en **Blanco Puro (`#FFFFFF`)** y bordes sutiles azulados (`#DCE6EF`).
> * En **Modo Oscuro AMOLED**, el fondo base es **Azul Noche Profundo (`#070B12`)** con capas escalonadas limpias (`#070B12` → `#111827` → `#1E293B`) y bordes definidos (`#263449`), logrando contraste premium sin tonos cafés ni grises apagados.

#### Colores Base y Material 3 (`ColorScheme`)

| Token Material 3 | Rol / Uso | Modo Claro (HEX) | Modo Oscuro AMOLED (HEX) |
| :--- | :--- | :--- | :--- |
| `primary` | Color principal Kora, progreso saludable, CTAs primarios | `#0F766E` *(Esmeralda)* | `#34D399` *(Esmeralda luminoso)* |
| `onPrimary` | Texto/ícono sobre `primary` | `#FFFFFF` | `#022C22` |
| `primaryContainer` | Contenedores suaves, pills seleccionados | `#D1FAE5` | `#064E3B` |
| `onPrimaryContainer` | Texto sobre `primaryContainer` | `#064E3B` | `#A7F3D0` |
| `secondary` | Color secundario fresco (Turquesa, badges, ahorros) | `#0D9488` *(Turquesa)* | `#2DD4BF` *(Turquesa luminoso)* |
| `onSecondary` | Texto/ícono sobre `secondary` | `#FFFFFF` | `#042F2E` |
| `secondaryContainer` | Contenedor turquesa suave | `#CCFBF1` | `#134E4A` |
| `onSecondaryContainer` | Texto sobre `secondaryContainer` | `#115E59` | `#99F6E4` |
| `tertiary` | Acento destacado (**Botón Chat Rápido**, acciones clave) | `#2563EB` *(Azul Zafiro)* | `#38BDF8` *(Azul Cielo)* |
| `onTertiary` | Texto/ícono sobre `tertiary` | `#FFFFFF` | `#082F49` |
| `tertiaryContainer` | Contenedor azul suave (chips sugeridos, destacados) | `#DBEAFE` | `#0C4A6E` |
| `onTertiaryContainer` | Texto sobre `tertiaryContainer` | `#1E3A8A` | `#E0F2FE` |
| `background` | Fondo base de pantalla | `#F5F8FA` *(Blanco-Hielo)* | `#070B12` *(Azul Noche AMOLED)* |
| `onBackground` | Texto principal | `#0F172A` | `#F1F5F9` |
| `surface` | Tarjetas principales y bottom sheets | `#FFFFFF` | `#111827` |
| `onSurface` | Texto principal sobre tarjetas | `#0F172A` | `#F1F5F9` |
| `surfaceVariant` | Contenedores elevados, barra input, track de barras | `#EAF1F6` | `#1E293B` |
| `onSurfaceVariant` | Texto secundario, subtítulos, etiquetas | `#475569` | `#94A3B8` |
| `outline` | Bordes de inputs activos, divisores visibles | `#B8C8D8` | `#3B4D6B` |
| `outlineVariant` | Bordes hairline de tarjetas (`1.dp`) y separadores | `#DCE6EF` | `#263449` |
| `surfaceContainerHigh` | Barra de navegación inferior, tarjetas elevadas | `#FFFFFF` | `#1E293B` |

#### Semáforo Financiero y Estados Semánticos

| Estado | Significado en Kora | Claro (Texto/Barra) | Claro (Fondo suave) | Oscuro (Texto/Barra) | Oscuro (Fondo suave) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Saludable (`< 80%`)** | Dentro de presupuesto / Ingreso / Pagado | `#059669` | `#D1FAE5` | `#34D399` | `#064E3B` |
| **Precaución (`80%–100%`)** | Cerca del tope / Pago por vencer (≤ 2 días) | `#CA8A04` | `#FEF9C3` | `#FACC15` | `#3B310B` |
| **Excedido (`> 100%`)** | Presupuesto superado / Pago vencido / Eliminar | `#DC2626` | `#FEE2E2` | `#F87171` | `#450A0A` |
| **Informativo / Offline** | Sincronizando / Modo sin internet | `#2563EB` | `#DBEAFE` | `#38BDF8` | `#0C4A6E` |

#### Identidad de Perfiles del Hogar (Avatares `JR` y `LC`)

| Perfil | Iniciales | Color Personalidad | Claro (Fondo Avatar) | Claro (Container suave) | Oscuro (Fondo Avatar) | Oscuro (Container suave) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **John Rueda** | `JR` | Azul Zafiro / Cielo | `#2563EB` *(texto `#FFFFFF`)* | `#DBEAFE` *(texto `#1E3A8A`)* | `#60A5FA` *(texto `#082042`)* | `#172554` *(texto `#DBEAFE`)* |
| **Laura Celemín** | `LC` | Turquesa / Esmeralda | `#0D9488` *(texto `#FFFFFF`)* | `#CCFBF1` *(texto `#115E59`)* | `#2DD4BF` *(texto `#042F2E`)* | `#042F2E` *(texto `#CCFBF1`)* |

#### Paleta Armoniosa para Categorías (Gráficos de Dona y Chips — sin tonos café ni naranja)

| Categoría base | Ícono Material Rounded | Color Claro | Color Oscuro |
| :--- | :--- | :--- | :--- |
| **Alimentación** | `Restaurant` | `#0D9488` *(Turquesa)* | `#2DD4BF` |
| **Vivienda** | `Home` | `#0F766E` *(Esmeralda)* | `#34D399` |
| **Servicios** | `Bolt` | `#0284C7` *(Azul Cielo)* | `#38BDF8` |
| **Transporte** | `DirectionsCar` | `#2563EB` *(Azul Zafiro)* | `#60A5FA` |
| **Salud** | `Favorite` | `#DB2777` *(Frambuesa)* | `#F472B6` |
| **Ocio** | `Celebration` | `#6366F1` *(Índigo)* | `#818CF8` |
| **Hogar** | `Weekend` | `#059669` *(Jade)* | `#6EE7B7` |
| **Otros** | `Category` | `#64748B` *(Pizarra)* | `#94A3B8` |

---

### 2.2. Tipografía y Formato de Cifras Monetarias (COP `$`)

* **Familia tipográfica:** **`Plus Jakarta Sans`** empaquetada localmente para funcionar **100% offline** con excelente legibilidad y estilo fintech moderno.
* **Regla obligatoria de cifras tabulares (`tnum`):** Todos los montos, porcentajes, fechas numéricas y ejes de gráficos deben aplicar `fontFeatureSettings = "tnum"` para mantener alineación exacta y evitar saltos visuales.
* **Convención de formato COP:**
  * Sin decimales por defecto: `$1.250.000`, `$20.000`, `$14.500`.
  * Separador de miles con punto (`.`).
  * Signo en listas: `-$20.000` (gasto) / `+$300.000` (ingreso o aporte).
  * En ejes de gráficos compactos: `$200k`, `$1.5M`.

#### Escala Tipográfica (Material 3)

| Token | Peso | Tamaño / LineHeight | Tracking | Uso principal |
| :--- | :--- | :--- | :--- | :--- |
| `displayMedium` | Bold (700) | `34.sp` / `40.sp` | `-0.5.sp` | Saldo/Disponible principal en Inicio (`tnum`) |
| `headlineMedium` | Bold (700) | `24.sp` / `30.sp` | `-0.3.sp` | Títulos de pantalla, totales de métricas (`tnum`) |
| `headlineSmall` | SemiBold (600) | `20.sp` / `26.sp` | `-0.2.sp` | Cifras destacadas en tarjetas, montos de metas |
| `titleMedium` | SemiBold (600) | `16.sp` / `22.sp` | `0.sp` | Títulos de tarjetas, nombres de secciones |
| `titleSmall` | Medium (500) | `14.sp` / `20.sp` | `0.sp` | Nombres de movimientos, tabs, chips principales |
| `bodyMedium` | Regular (400) | `14.sp` / `20.sp` | `0.1.sp` | Texto de burbujas del chat, descripciones |
| `bodySmall` | Regular (400) | `12.sp` / `16.sp` | `0.2.sp` | Fechas, notas secundarias, subtítulos |
| `labelMedium` | SemiBold (600) | `12.sp` / `16.sp` | `0.3.sp` | Badges de semáforo, etiquetas de barra inferior |
| `labelSmall` | Medium (500) | `11.sp` / `14.sp` | `0.4.sp` | Iniciales `JR`/`LC`, ejes de gráficos |

---

### 2.3. Espaciados, Radios de Borde y Elevaciones

* **Malla base:** múltiplos de `4.dp`.
* **Padding horizontal estándar de pantalla (Galaxy A35):** `16.dp` (`20.dp` en Onboarding y Selector de Perfil).
* **Separación vertical entre secciones:** `20.dp` (entre tarjetas del mismo bloque: `12.dp`).
* **Padding interno de tarjetas:** `16.dp` (Hero cards: `20.dp`).
* **Radios de borde:**
  * Tarjetas Hero y principales: `24.dp`
  * Tarjetas secundarias, filas agrupadas, inputs: `16.dp`
  * Botones principales y chips: `14.dp` o `CircleShape` (pills)
  * Contenedores de íconos de categoría: `12.dp` (squircle de `40.dp × 40.dp`)
  * `ModalBottomSheet`: `28.dp` en esquinas superiores
  * Botón central de Chat Rápido: `CircleShape` (`56.dp`)
* **Elevación y bordes:**
  * Tarjetas estándar: elevación mínima `0.dp` con borde limpio `1.dp` en `outlineVariant` (`#DCE6EF` claro / `#263449` oscuro).
  * Botón central de Chat Rápido: sombra azulada suave en claro; en oscuro AMOLED, borde de recorte de `3.dp` en `#070B12` con ligero brillo azul cielo.

---

## 3. Componentes Reutilizables Clave

### 3.1. Barra Inferior de 5 Pestañas + Botón Central de Chat Rápido
* **Estructura:** 5 posiciones fijas: `Inicio` | `Plan` | **`[Chat]` (central elevado)** | `Metas` | `Métricas`.
* **Geometría:**
  * Altura base: `70.dp` + padding de barra de navegación del sistema.
  * Fondo: `surface` (`#FFFFFF` claro / `#111827` oscuro) con borde superior `1.dp` en `outlineVariant`.
  * **Botón central de Chat Rápido:** círculo de `56.dp` con gradiente fresco **Azul Zafiro → Esmeralda** (`#2563EB` → `#0F766E` en claro / `#38BDF8` → `#34D399` en oscuro), elevado `14.dp`, rodeado por un anillo de `4.dp` del color `background` (`#F5F8FA` / `#070B12`). Ícono `ChatBubbleRounded` en blanco (`#FFFFFF` claro / `#070B12` oscuro).
  * **Pestañas laterales:** ícono `24.dp` + pill indicador en `primaryContainer` + etiqueta `11.sp`.
* **Microinteracción:** rebote suave al tocar + feedback háptico ligero.

### 3.2. Tarjeta de Progreso y Semáforo de Presupuesto
* **Barra de progreso orgánica:** altura `10.dp`, extremos redondeados, fondo `surfaceVariant`, relleno animado que cambia de color según umbral:
  * `< 80%`: Verde Esmeralda saludable.
  * `80% – 100%`: Amarillo solar limpio.
  * `> 100%`: Carmesí excedido (muestra badge `+$45.000 sobre tope`).
* **Badge de semáforo:** pill compacto con punto indicador de `6.dp` + porcentaje en `tnum`.

### 3.3. Fila de Movimiento (Inicio, Métricas y Plan)
* **Izquierda:** Squircle `42.dp` con ícono de categoría tintado al 14% del color de categoría.
* **Centro:** Descripción (`titleSmall`, 1 línea con elipsis) + línea secundaria con categoría, hora/fecha y **mini-avatar `JR` (azul) o `LC` (turquesa)** (`18.dp`).
* **Derecha:** Monto en `titleSmall` Bold (`tnum`). Gastos en `onSurface`, ingresos/aportes en Esmeralda saludable.

### 3.4. Burbujas y Tarjeta Inteligente de Confirmación (Chat Rápido)
* **Burbuja de usuario (derecha):** Radio `20.dp` (esquina inferior derecha `6.dp`). Fondo en el container del perfil activo (`JR` azul hielo `#DBEAFE`/`#172554`, `LC` turquesa suave `#CCFBF1`/`#042F2E`).
* **Tarjeta Inteligente de Kora (izquierda):** Superficie `surface`, borde `1.dp` en `primary` (35% opacidad), radio `20.dp`:
  * Encabezado: badge de tipo (`Gasto` / `Pago Fijo` / `Ahorro`) + fecha detectada (`Hoy`, `Ayer`).
  * Cuerpo: squircle de categoría + descripción + **monto grande** (`headlineSmall`, `tnum`).
  * Acciones (1 toque): **`Confirmar`** (botón sólido `primary`), **`Categoría`** (despliega chips inline para corregir y enseñar al diccionario local), e ícono **`Editar`** (abre Pantalla 7).
  * **Estado confirmado:** se compacta con check esmeralda `"Guardado · Alimentación · $20.000"`.

### 3.5. Estados Vacíos Amigables (Empty States)
* Círculo de `72.dp` en `primaryContainer` (o `tertiaryContainer`) con ícono redondeado de `32.dp`, título cercano, subtítulo en `onSurfaceVariant` y CTA claro.

---

## 4. Flujo Inicial (Splash + Onboarding) y las 8 Pantallas

### Pantalla 0A: Splash Screen (Carga Inicial)
* **Objetivo UX:** Arranque instantáneo, limpio y elegante mientras se cargan preferencias locales y Firebase Auth anónimo.
* **Diseño:**
  * Fondo completo en `background` (`#F5F8FA` claro / `#070B12` oscuro AMOLED) con un halo radial muy sutil detrás del logo (Esmeralda/Azul al 8% de opacidad).
  * **Centro:** Logo minimalista de **Kora** (`84.dp` con gradiente Esmeralda `#0F766E` → Azul Zafiro `#2563EB`) + wordmark `"Kora"` en `headlineMedium` Bold y subtítulo discreto `"Finanzas del hogar"`.
  * **Parte inferior:** Indicador de progreso lineal ultra-delgado (`height = 3.dp`, `width = 120.dp`, radio circular) o `CircularProgressIndicator` pequeño (`20.dp`, trazo `2.5.dp`) en `primary` + texto discreto `"Preparando tu hogar..."`.
  * **Duración:** transición suave (`fade`, ~600–900ms) hacia **Onboarding** (si es primera vez), **Selector de Perfil** (si no eligió perfil) o directo a **Inicio**.

### Pantalla 0B: Onboarding Paso a Paso (4 Slides — Primera Vez)
* **Objetivo UX:** Explicar en menos de 15 segundos cómo funciona Kora antes de elegir perfil, con opción de saltar en cualquier momento.
* **Layout estructural:**
  * **Barra superior:** Botón texto discreto **`Omitir`** arriba a la derecha (lleva directo al Selector de Perfil).
  * **Área central (PageView con 4 slides):** Ilustración/composición visual minimalista dentro de una tarjeta suave (`24.dp` radio) con íconos en Esmeralda, Turquesa y Azul + título (`headlineMedium`) + descripción breve (máx. 2 líneas).
    1. **Slide 1 — Tu hogar en sintonía:** *"Bienvenidos a Kora"* · Presupuesto anual compartido en tiempo real entre **John** y **Laura**, siempre en pesos colombianos (`COP $`).
    2. **Slide 2 — Registra en 3 segundos:** *"Habla o escribe como en un chat"* · Anota `"almuerzo 20mil"` o `"pague luz 140k"` en el Chat Rápido, incluso sin internet.
    3. **Slide 3 — Cero pagos olvidados:** *"Plan anual y pagos fijos"* · Controla tus compromisos mensuales con checklist, alertas antes de vencer y compras puntuales del año.
    4. **Slide 4 — Metas y claridad total:** *"Ahorren para sus sueños"* · Crea alcancías para viajes o compras y revisa gráficas claras por Día, Mes y Año.
  * **Pie fijo:**
    * Indicador de 4 puntos animados (el activo se estira en *pill* de `24.dp` en `primary`).
    * Botón ancho completo (o alineado a la derecha): **`Siguiente`** en slides 1–3 y **`Elegir mi perfil`** (sólido en `primary` Esmeralda) en el slide 4.

---

### Pantalla 1: Selector de Perfil (Bienvenida)
* **Objetivo UX:** Entrada instantánea en **1 toque**, sin contraseñas. Solo aparece la primera vez (después del Onboarding).
* **Layout estructural:**
  ```text
  ┌──────────────────────────────────┐
  │        [Logo Kora 64dp]          │
  │      Bienvenido a Kora           │
  │   Hogar Rueda Celemín · COP $    │
  │                                  │
  │  ¿Quién eres en este celular?    │
  │                                  │
  │  ┌────────────────────────────┐  │
  │  │ (JR)  John Rueda         > │  │
  │  │       Registrar como John  │  │
  │  └────────────────────────────┘  │
  │                                  │
  │  ┌────────────────────────────┐  │
  │  │ (LC)  Laura Celemín      > │  │
  │  │       Registrar como Laura │  │
  │  └────────────────────────────┘  │
  │                                  │
  │  Sincronizado en tiempo real     │
  │  Podrás cambiarlo en Ajustes     │
  └──────────────────────────────────┘
  ```
* **Detalles visuales:**
  * Tarjetas de `88.dp`, radio `24.dp`, borde `1.5.dp` en `outlineVariant`.
  * Avatares de `52.dp`: **`JR`** en Azul Zafiro/Cielo (`#2563EB` / `#60A5FA`) y **`LC`** en Turquesa/Esmeralda (`#0D9488` / `#2DD4BF`).

---

### Pantalla 2: Inicio (Dashboard del Mes)
* **Objetivo UX:** Responder en **2 segundos**: *¿Cómo vamos este mes? ¿Cuánto podemos gastar hoy? ¿Qué vence pronto?*
* **Layout estructural:**
  * **Header:** Saludo dinámico (*Buenos días, John*), mes actual y a la derecha el **avatar activo (`JR` o `LC`)** para ir a **Ajustes (Pantalla 8)**.
  * **Hero Card:** Fondo con sutil gradiente Esmeralda → Azul Zafiro (en claro: blanco con acento esmeralda muy limpio; en oscuro: `#111827` con brillo sutil `#0F766E` al 18%), monto disponible en `displayMedium` (`tnum`), pill de semáforo arriba a la derecha, barra de ejecución mensual y sub-píldora destacada en `tertiaryContainer` con **"Disponible para hoy: `$92.000`"**.
  * **Próximos pagos fijos:** Carrusel horizontal (`168.dp` por tarjeta). Los que vencen en `≤ 2 días` muestran badge amarillo solar; los vencidos, carmesí. Botón **`Pagar`** en 1 toque.
  * **Top Metas:** Tarjeta agrupada con las 2–3 metas prioritarias, barra compacta (`6.dp`) en Turquesa/Esmeralda y porcentaje.
  * **Movimientos recientes:** Últimos 4–5 registros del hogar con avatar `JR`/`LC` (tocables para abrir Pantalla 7).

---

### Pantalla 3: Plan Anual
* **Objetivo UX:** Planificar el año con orden separando compromisos fijos, topes por categoría y compras puntuales.
* **Estructura:**
  * **Header:** `"Plan Anual"` + selector de año en pill (`< 2026 >` + `+ Nuevo año` con opción de **Clonar año anterior**).
  * **Tarjeta Resumen:** Ingreso mensual proyectado (editable) vs. Total presupuestado + margen libre proyectado.
  * **Sub-pestañas (Segmented Pill):** **`Pagos Fijos`** | **`Presupuesto`** | **`Compras 1 Vez`**.
  * **Pagos Fijos:** Selector de mes, contador `5 de 8 pagados`, lista ordenada (Pendientes arriba, Pagados abajo con check esmeralda) y botón rápido **`Marcar pagado`** con monto real.
  * **Presupuesto:** Topes por categoría con barra de consumo y semáforo, edición rápida.
  * **Compras 1 Vez:** Agrupadas por mes objetivo, estado `Planeado` / `Ejecutado` y acción **`Marcar comprado`**.

---

### Pantalla 4: Chat Rápido *(Pestaña Central Destacada)*
* **Objetivo UX:** Registrar gastos, pagos fijos o ahorros en **3 segundos** con sensación de mensajería moderna 100% offline.
* **Estructura:**
  * **Header:** `"Chat Rápido · Hogar"` + indicador de estado (`● En línea` en Esmeralda o `● Sin conexión · Local` en Azul).
  * **Feed compartido:** Burbujas con separadores de fecha (`Hoy`, `Ayer`), diferenciando `JR` (azul) y `LC` (turquesa) y tarjetas inteligentes de confirmación en 1 toque (`Confirmar`, `Categoría`, `Editar`).
  * **Chips rápidos encima del input:** `"Almuerzo"`, `"Mercado"`, `"Transporte"`, `"Café"`, `"Ahorro"`, `"Pago fijo"`.
  * **Caja de texto inferior:** Radio `24.dp`, superficie `surfaceVariant`, borde `1.dp` (cambia a `primary` al enfocar), soporte nativo para dictado por voz de Samsung y botón enviar circular `44.dp` en **Azul Zafiro (`#2563EB`) / Azul Cielo (`#38BDF8`)**.

---

### Pantalla 5: Metas y Ahorros
* **Objetivo UX:** Hacer motivador el ahorro en pareja (viajes, vacaciones, compras grandes, fondo de emergencia).
* **Estructura:**
  * **Header:** `"Metas y Ahorros"` + botón **`+ Nueva Meta`**.
  * **Banner Resumen:** Tarjeta en gradiente suave Esmeralda/Turquesa con **Total Ahorrado**, avance global y metas activas.
  * **Tarjetas de Metas (`24.dp` radio):** Ícono temático en círculo de color (`48.dp`), nombre, fecha meta, porcentaje en pill, cifras `actual / objetivo` (`tnum`), barra de progreso gruesa (`10.dp`), píldora de **cuota mensual sugerida** (`"Ahorra $200.000/mes para llegar a tiempo"`), avatares de aportantes (`JR`, `LC`) y botón **`+ Aportar`** (bottom sheet rápido con chips `+$50k`, `+$100k`, cuota sugerida).

---

### Pantalla 6: Métricas y Gráficos (Día / Mes / Año)
* **Objetivo UX:** Visualizar las finanzas del hogar con gráficos limpios y de alto contraste en AMOLED.
* **Header:** `"Métricas"` + botón **`Exportar CSV`** (pill outline con descarga por mes o año completo).
* **Selector de Periodo:** **`Día`** | **`Mes`** | **`Año`**.
  * **Día:** Selector de fecha, KPIs *Gastado hoy* y *Presupuesto diario sugerido*, promedio diario del mes y lista de movimientos del día.
  * **Mes:** Selector de mes, tarjeta de balance (`Ingresos | Gastos + Fijos | Ahorro`), **Gráfico de Dona interactivo** por categoría (colores esmeralda/turquesa/zafiro/índigo/frambuesa, sin cafés) + lista con semáforo, y **Gráfico de Barras diarias (1–31)** resaltando el día pico en **Azul Zafiro/Cielo** y el promedio con línea punteada.
  * **Año:** Selector de año, **Gráfico de 12 meses** comparando **Ingresos** (Esmeralda), **Gastos** (Azul Zafiro/Cielo) y **Ahorro** (Turquesa), acumulado anual ejecutado vs. planificado y avance global de metas.

---

### Pantalla 7: Modal / Detalle y Edición de Movimiento
* **Presentación:** `ModalBottomSheet` (`28.dp` esquinas superiores) con tipo de movimiento, badge de autor (`JR`/`LC`), texto original del chat (si aplica), campo de monto grande editable (`displayMedium`, `tnum`), grid de categorías, descripción, selector rápido de fecha (`Hoy`, `Ayer`, calendario), botón **`Guardar cambios`** y **`Eliminar movimiento`** (con confirmación).

---

### Pantalla 8: Ajustes del Hogar
* **Tarjetas agrupadas limpias:**
  1. **Perfil activo:** Cambio en 1 toque entre **John Rueda (`JR`)** y **Laura Celemín (`LC`)**.
  2. **Apariencia:** `Automático` | `Claro` | `Oscuro AMOLED`.
  3. **Hogar y Moneda:** `Hogar Rueda Celemín` · `COP $`.
  4. **Categorías y Diccionario del Chat:** Gestión de categorías y palabras aprendidas localmente.
  5. **Recordatorios Locales:** Alerta 2 días antes de pagos fijos + hora preferida.
  6. **Datos y Respaldo:** Exportar CSV, estado de sincronización Firestore y opción **"Ver guía de bienvenida nuevamente"** (reabrir Onboarding).

---

## 5. Checklist de Calidad Visual (Galaxy A35)

* [ ] **Cero tonos café/tierra/naranja:** Verificado en modo claro, oscuro AMOLED, categorías, alertas y gráficos.
* [ ] **Edge-to-Edge real:** Barras de estado y navegación transparentes con contraste correcto.
* [ ] **AMOLED Azul Noche Profundo:** Fondo `#070B12`, tarjetas `#111827`, elevadas `#1E293B` y bordes `#263449`.
* [ ] **Cifras Tabulares (`tnum`):** Verificadas en todos los montos COP y gráficos.
* [ ] **Accesibilidad táctil:** Áreas mínimas `48.dp × 48.dp` y `imePadding()` fluido en Chat Rápido.
* [ ] **Feedback háptico sutil:** Al avanzar onboarding, elegir perfil, pulsar Chat, confirmar gasto, pagar fijo o aportar a meta.
