# 🏡 Kora — Definición de Proyecto

> **Aplicación móvil nativa Android para la planificación del presupuesto anual, control de gastos y metas de ahorro del hogar.**

---

## 1. Identidad del Proyecto

* **Nombre oficial:** **Kora** *(corto, cálido y moderno para las finanzas del hogar)*.
* **Usuarios:** **John Rueda** y **Laura Celemín** (ambos en **Samsung Galaxy A35** con Android).
* **Moneda por defecto:** Pesos colombianos (**COP \$**).
* **Costo de operación:** **\$0 USD** (100% gratuito, sin dominio, sin servidor propio y sin suscripciones).

---

## 2. Arquitectura y Stack Técnico (100% Gratis)

Ya verificamos que tu PC tiene instalados **Android Studio, Android SDK, JDK 17 y Flutter**, así que podemos compilar el `.apk` directamente y pasarlo a ambos celulares.

| Componente | Tecnología | Por qué |
| :--- | :--- | :--- |
| **App Móvil Nativa** | **Flutter (Dart + Material Design 3)** | Compila a APK nativo ARM súper fluido (120Hz en Samsung A35), gráficos modernos (`fl_chart`), desarrollo rápido y puerta abierta a iOS/Web en el futuro. |
| **Base de Datos** | **Firebase Firestore** *(Plan Spark gratis)* | Sincronización en tiempo real entre ambos celulares, funciona **sin internet** (sincroniza al reconectar) y nunca se pausa por inactividad. |
| **Acceso / Perfiles** | **Selector directo (John Rueda / Laura Celemín) + Firebase Auth Anónimo** | Sin contraseñas ni pantallas de login: al abrir la app por primera vez solo eligen su perfil y queda guardado en el celular. Por debajo, Firebase Auth anónimo protege la conexión sin molestar al usuario. |
| **Notificaciones** | **Notificaciones locales (`flutter_local_notifications`)** | Recordatorios de pagos fijos por vencer sin necesidad de servidor. |
| **Chat de gastos** | **Motor local de lenguaje natural (Reglas + Diccionario)** | Interpreta frases como `"almuerzo 20mil"` al instante, **sin internet y sin pagar APIs de IA**. |
| **Respaldo en Excel** | **Exportación local a CSV** | Permite abrir cualquier mes o el año completo en Excel o Google Sheets cuando quieran. |

---

## 3. Alcance Funcional

### 3.1. Perfiles del Hogar (Sincronización de 2 celulares sin fricción)
* Sin login complejo ni códigos de invitación: al abrir **Kora** por primera vez, aparece una pantalla limpia para elegir quién eres: **John Rueda** o **Laura Celemín**.
* La elección queda guardada en cada Samsung A35 (y se puede cambiar en cualquier momento desde Ajustes).
* Ambos celulares se sincronizan en tiempo real contra el mismo hogar en Firebase Firestore, y cada gasto o aporte muestra quién lo registró (con avatar/iniciales `JR` o `LC`).

### 3.2. Planificación por Año (`2026`, `2027`, ...)
* Selector de año para crear y consultar el plan de cada año de forma independiente (con opción de **clonar** la estructura del año anterior para no empezar de cero).
* Definición de **ingresos mensuales proyectados** del hogar.
* **Presupuesto mensual por categoría** (ej. Alimentación, Vivienda, Transporte, Servicios, Salud, Ocio, Hogar, Otros).

### 3.3. Pagos Mensuales Fijos (Recurrentes)
* Lista de compromisos fijos del hogar: arriendo/cuota, luz, agua, internet, gas, celular, seguros, suscripciones.
* Cada pago tiene: nombre, monto estimado, día de vencimiento y categoría.
* **Checklist mensual:** cada mes se generan automáticamente como *Pendiente* y se marcan como *Pagado* con el monto real (por si la luz llegó un poco más cara o barata).
* Alerta visual y notificación local 2 días antes del vencimiento.

### 3.4. Compras de 1 Sola Vez (Planificadas)
* Para gastos puntuales del año que no son mensuales: ej. *SOAT, impuestos, cambio de llantas, regalo de aniversario, mueble nuevo*.
* Se asignan a un **mes objetivo**, con presupuesto estimado.
* Al comprarlo, se marca como ejecutado con el valor real y se refleja automáticamente en el gasto de ese mes.

### 3.5. Metas de Ahorro (Viajes, Vacaciones, Compras Grandes)
* Alcancías virtuales ilimitadas: ej. *Vacaciones diciembre*, *Viaje a la playa*, *Fondo de emergencia*, *TV nueva*.
* Cada meta incluye:
  * Nombre, ícono y color.
  * **Monto objetivo** y **fecha límite** (opcional).
  * **Cuota mensual sugerida automática:** calcula cuánto deberían ahorrar cada mes para llegar a tiempo.
  * Historial de aportes (fecha, monto y quién aportó) y barra de progreso en porcentaje.

### 3.6. Chat Rápido de Registro (Fácil e Intuitivo)
Una pantalla estilo chat (como escribirse a sí mismos en WhatsApp) diseñada para anotar gastos en **3 segundos** sin llenar formularios largos.

* **Ejemplos que entenderá automáticamente:**
  * `"almuerzo 20mil"` → Gasto **\$20.000** | Categoría: *Alimentación* | Hoy.
  * `"uber 14.5k ayer"` → Gasto **\$14.500** | Categoría: *Transporte* | Ayer.
  * `"mercado 185000"` → Gasto **\$185.000** | Categoría: *Alimentación* | Hoy.
  * `"pague internet 90mil"` → Marca el pago fijo *Internet* del mes como pagado por **\$90.000**.
  * `"ahorro vacaciones 300mil"` → Suma **\$300.000** a la meta *Vacaciones*.
* **Confirmación en 1 toque:** El chat responde con una tarjeta compacta mostrando lo que entendió y botones rápidos: **`Confirmar`**, **`Cambiar categoría`** o **`Editar`**.
* **Aprendizaje local:** Si corriges la categoría de una palabra (ej. `"d1"` → *Mercado*), la app lo recuerda para la próxima vez.

### 3.7. Métricas y Gráficos (Día, Mes y Año)
* **Vista Diaria:**
  * Total gastado hoy y lista de movimientos del día.
  * **Presupuesto diario sugerido:** cuánto queda disponible por día hasta fin de mes para no pasarse.
  * Promedio de gasto diario del mes actual.
* **Vista Mensual:**
  * **Presupuestado vs. Ejecutado** (barra principal + detalle por cada categoría con semáforo: verde `< 80%`, amarillo `80–100%`, rojo `> 100%`).
  * **Gráfico de dona (pie chart):** porcentaje de gasto por categoría.
  * **Gráfico de barras por día del mes (1 al 31):** para identificar qué días o fines de semana se gasta más.
  * Balance del mes: `Ingresos - (Gastos Fijos + Variables + Compras 1 vez + Ahorros)`.
* **Vista Anual:**
  * **Gráfico de barras de 12 meses:** comparación mensual de *Ingresos vs. Gastos vs. Ahorro*.
  * Acumulado anual ejecutado vs. planificado.
  * Porcentaje de avance global de todas las metas del año.

---

## 4. Mapa de Pantallas (8 pantallas en total)

La app tendrá **5 pestañas principales** en la barra inferior (con el **Chat** en el centro para acceso inmediato) y **3 pantallas secundarias**.

```mermaid
flowchart TD
    Auth["1. Selector de Perfil (John Rueda / Laura Celemín)"] --> Main["Navegación Principal (5 Pestañas)"]
    Main --> Home["2. Inicio (Resumen del Mes)"]
    Main --> Plan["3. Plan Anual (Fijos / Presupuesto / 1 Sola Vez)"]
    Main --> Chat["4. Chat Rápido (Registro Inteligente)"]
    Main --> Goals["5. Metas y Ahorros"]
    Main --> Metrics["6. Métricas (Día / Mes / Año)"]
    Home --> Detail["7. Detalle / Edición de Movimiento"]
    Home --> Settings["8. Ajustes del Hogar y Exportar CSV"]
```

### Detalle de cada pantalla

1. **Selector de Perfil (Bienvenida):** Pantalla minimalista con dos tarjetas (**John Rueda** y **Laura Celemín**). Solo aparece la primera vez que abren la app.
2. **Inicio (Dashboard):**
   * Saldo/disponible del mes y "disponible para hoy".
   * Barra de ejecución mensual (Presupuestado vs. Ejecutado).
   * Próximos pagos fijos por vencer (con botón rápido de marcar pagado).
   * Resumen visual de las 2–3 metas principales.
3. **Plan Anual:**
   * Selector de año arriba (`2026`, `2027`, `+ Nuevo Año`).
   * 3 sub-pestañas: **Pagos Fijos** (checklist mensual), **Presupuesto** (topes por categoría) y **Compras 1 Vez** (gastos puntuales del año).
4. **Chat Rápido *(botón central)*:**
   * Conversación limpia con el historial reciente del hogar.
   * Caja de texto abajo (con soporte de dictado por voz del teclado de Samsung).
   * Sugerencias rápidas (chips) como `"Almuerzo"`, `"Mercado"`, `"Transporte"`, `"Ahorro"`.
5. **Metas y Ahorros:**
   * Tarjetas por cada meta (viaje, vacaciones, compra) con progreso visual, fecha meta y cuota mensual sugerida.
   * Botón `+ Aportar` y `+ Nueva Meta`.
6. **Métricas y Gráficos:**
   * Selector de periodo: **Día | Mes | Año**.
   * Gráficos interactivos (dona por categoría, barras diarias, comparativa anual de 12 meses).
   * Botón **Exportar a CSV (Excel/Sheets)**.
7. **Detalle / Edición de Movimiento:**
   * Modal o pantalla para corregir monto, fecha, categoría, nota o eliminar un registro.
8. **Ajustes del Hogar:**
   * Cambiar de perfil activo (**John Rueda** / **Laura Celemín**).
   * Administrar categorías personalizadas y palabras clave del chat.
   * Configurar moneda (por defecto `COP $`) y recordatorios locales.

---

## 5. Modelo de Datos en Firebase Firestore

Todo vive dentro de un documento de hogar (`households/{householdId}`), protegido con reglas de seguridad para que **solo ustedes dos** puedan leer o escribir sus datos:

```text
households/kora_hogar
 ├── name ("Hogar Forero Celemín"), currency ("COP"), members: ["john_rueda", "laura_celemin"]
 ├── categories/{categoryId}        -> nombre, icono, color, keywords: ["almuerzo", "cena", ...]
 ├── annualPlans/{year}             -> ej. "2026": ingresoMensualEstimado, presupuestoPorCategoria
 ├── fixedPayments/{fixedId}        -> nombre, montoEstimado, diaVencimiento, categoriaId, activo
 ├── oneTimePurchases/{itemId}      -> año, mes, nombre, montoEstimado, montoReal, estado, categoriaId
 ├── savingsGoals/{goalId}          -> nombre, icono, montoObjetivo, montoActual, fechaMeta, tipo
 │    └── contributions/{contribId} -> monto, fecha, registradoPor ("john_rueda" | "laura_celemin"), nota
 └── transactions/{txId}            -> tipo (gasto/ingreso/fijo/ahorro), monto, categoriaId,
                                       descripcion, fecha, año, mes, dia, registradoPor, textoOriginalChat
```

---

## 6. Plan de Construcción por Fases

Para ir probando la app en sus Samsung A35 desde temprano y no complicar todo de golpe:

* **Fase 1 — Base y Conexión:** Crear el proyecto Flutter (Dart + Material 3), configurar Firebase (Firestore + Auth anónimo), selector de perfil (**John Rueda / Laura Celemín**) y la navegación de 5 pestañas.
* **Fase 2 — Chat Rápido + Movimientos:** Implementar el parser local (`"almuerzo 20mil"`), el registro en tiempo real y el historial sincronizado entre ambos celulares.
* **Fase 3 — Plan Anual, Pagos Fijos y Compras 1 Vez:** Creación de planes por año, checklist mensual de pagos fijos y compras puntuales.
* **Fase 4 — Metas de Ahorro:** Alcancías para viajes/vacaciones/compras, aportes y cálculo automático de cuota mensual.
* **Fase 5 — Métricas, Gráficos y Exportación:** Gráficos por día, mes y año, botón de exportar a CSV y compilación del `.apk` final para ambos Samsung A35.

---

## 7. Fuera de Alcance (para mantenerlo gratis y simple en v1)
* Conexión automática con bancos (requiere APIs pagas y permisos bancarios).
* Lectura de facturas con cámara vía IA paga (se podría agregar en el futuro con OCR local gratis).
* Versión web o iOS (enfoque 100% Android para sus Samsung A35).
