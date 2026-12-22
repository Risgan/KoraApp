# 🔥 Guía Paso a Paso: Crear y Conectar Firebase Gratis para Kora

Esta guía te lleva de cero a tener **Kora** sincronizada en tiempo real entre los dos **Samsung Galaxy A35** (John Rueda y Laura Celemín), usando el **Plan Spark (100% gratis, \$0 USD, sin tarjeta de crédito)**.

---

## Paso 1: Crear el proyecto en Firebase
1. Abre **[https://console.firebase.google.com](https://console.firebase.google.com)** e inicia sesión con tu cuenta de Google.
2. Haz clic en **"Crear un proyecto"** (o **"Agregar proyecto"**).
3. Nombre del proyecto: escribe **`Kora Hogar`** (o `kora-hogar`) y haz clic en **Continuar**.
4. En la pantalla de *Google Analytics*, puedes **desactivarlo** (no lo necesitamos y hace todo más rápido) y haz clic en **Crear proyecto**.
5. Espera unos segundos y haz clic en **Continuar**.

---

## Paso 2: Registrar tu app Android (`com.kora.app`)
1. En la pantalla principal del proyecto, haz clic en el ícono de **Android** (el robot verde).
2. Llena los campos así:
   * **Nombre del paquete de Android:** `com.kora.app` *(exactamente así, en minúsculas)*.
   * **Sobrenombre de la app (opcional):** `Kora`.
   * **Certificado SHA-1:** déjalo vacío (no es necesario).
3. Haz clic en **Registrar app**.

---

## Paso 3: Descargar y ubicar `google-services.json`
1. En el paso 2 de Firebase, haz clic en el botón azul **"Descargar google-services.json"**.
2. Copia ese archivo exactamente en esta carpeta de tu computador:
   ```text
   c:\Proyectos\Presupuesto\kora_app\android\app\google-services.json
   ```
   > **Importante:** Debe quedar dentro de `android\app\` y llamarse exactamente `google-services.json` (si se descargó como `google-services (1).json`, renómbralo a `google-services.json`).
3. En Firebase Console haz clic en **Siguiente → Siguiente → Ir a la consola** *(el código de Gradle ya está configurado automáticamente en Kora, no tienes que editar nada)*.

---

## Paso 4: Activar Autenticación Anónima (sin pantallas de login)
Esto permite que ambos celulares se autentiquen de forma invisible en segundo plano para proteger sus datos.

1. En el menú izquierdo de Firebase, entra a **Compilación → Authentication**.
2. Haz clic en **Comenzar**.
3. En la pestaña **Sign-in method** (Método de acceso), busca **Anónimo** (*Anonymous*).
4. Activa el interruptor **Habilitar** y haz clic en **Guardar**.

---

## Paso 5: Crear la base de datos Cloud Firestore y aplicar reglas
1. En el menú izquierdo, entra a **Compilación → Firestore Database**.
2. Haz clic en **Crear base de datos**.
3. Ubicación: elige **`us-east1`** o **`us-central1`** (la más cercana/rápida para Colombia) y haz clic en **Siguiente**.
4. Elige **Comenzar en modo de producción** y haz clic en **Crear**.
5. Cuando termine de crearse, entra a la pestaña superior **Reglas** (*Rules*).
6. Abre el archivo [firestore.rules](firestore.rules) de este proyecto, copia **todo su contenido**, pégalo en el editor de Firebase reemplazando lo que había, y haz clic en **Publicar**.

---

## Paso 6: Recompilar e instalar Kora en ambos Samsung Galaxy A35
Como ya pusiste `google-services.json` en `kora_app\android\app\`, Kora detectará Firebase automáticamente al compilar.

Conecta el primer Samsung A35 por USB, abre **PowerShell** y corre:

```powershell
cd c:\Proyectos\Presupuesto\kora_app
flutter build apk --release
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" install -r "c:\Proyectos\Presupuesto\kora_app\build\app\outputs\flutter-apk\app-release.apk"
```

Luego desconecta ese celular, conecta el segundo Samsung A35 y corre solo la línea de instalación:

```powershell
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" install -r "c:\Proyectos\Presupuesto\kora_app\build\app\outputs\flutter-apk\app-release.apk"
```

---

## ¿Cómo verificar que ya quedó conectado?
1. Abre **Kora** en cualquiera de los dos celulares.
2. Ve a **Ajustes** (ícono de engranaje arriba a la derecha en Inicio).
3. En la sección de estado verás: **"Conectado a Firebase (Tiempo real)"** en verde.
4. Haz una prueba: registra `"cafe 8mil"` desde el chat de un celular y verás que aparece al instante en el otro.

---

## Dudas frecuentes
* **¿Me van a cobrar algo?** No. El Plan Spark incluye 50.000 lecturas y 20.000 escrituras *por día*. Para 2 personas en un hogar, usarán menos del 1% del límite gratuito.
* **¿Qué pasa si anoto un gasto sin señal en el supermercado?** Kora tiene caché offline activado: lo guarda en el celular y lo sincroniza automáticamente en cuanto vuelva el Wi-Fi o los datos.
* **¿Debo subir `google-services.json` a GitHub si algún día hago un repo público?** No, mantenlo privado en tu PC (o en un repositorio privado).
