# 🏡 Kora — Presupuesto Familiar

Aplicación móvil nativa en **Flutter (Material 3)** + **Firebase** (100% gratuita) para el presupuesto anual, pagos fijos, chat rápido de gastos y metas de ahorro del hogar (**John Rueda** y **Laura Celemín**).

---

## Requisitos previos (en Windows)
* **Flutter** (`C:\src\flutter\bin\flutter.bat`)
* **Android SDK / ADB** (`%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe`)
* Celular Android con **Depuración USB** activada y conectado por cable.

---

## Comandos rápidos (CMD / PowerShell)

Primero entra a la carpeta de la app:

```bat
cd c:\Proyectos\Presupuesto\kora_app
```

### 1. Instalar dependencias (si cambiaste `pubspec.yaml`)
```bat
flutter pub get
```

### 2. Verificar que tu celular esté conectado
**En CMD:**
```bat
"%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" devices
```
**En PowerShell:**
```powershell
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" devices
```
> Debe aparecer tu dispositivo seguido de la palabra `device`.

### 3. Correr la app en vivo en el celular (modo desarrollo con Hot Reload)
```bat
flutter run
```
*(Mientras corre, presiona `r` para Hot Reload o `R` para reiniciar).*

### 4. Validar código y correr pruebas QA
```bat
flutter analyze
flutter test
```

### 5. Generar el Build (`.apk`)
* **APK Release completo (recomendado para instalar en ambos Samsung A35):**
  ```bat
  flutter build apk --release
  ```
  Archivo generado: `kora_app\build\app\outputs\flutter-apk\app-release.apk`

* **APK Release más liviano solo para Samsung A35 (`arm64-v8a`):**
  ```bat
  flutter build apk --release --split-per-abi
  ```
  Archivo generado: `kora_app\build\app\outputs\flutter-apk\app-arm64-v8a-release.apk`

* **APK Debug (compila más rápido para pruebas):**
  ```bat
  flutter build apk --debug
  ```

### 6. Instalar el `.apk` en el celular por CMD / PowerShell
**En CMD:**
```bat
"%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" install -r "c:\Proyectos\Presupuesto\kora_app\build\app\outputs\flutter-apk\app-release.apk"
```

**En PowerShell:**
```powershell
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" install -r "c:\Proyectos\Presupuesto\kora_app\build\app\outputs\flutter-apk\app-release.apk"
```

> El parámetro `-r` actualiza la app encima sin borrar los datos guardados.

### 7. Todo en un solo paso (Compilar + Instalar)
**En CMD:**
```bat
cd /d c:\Proyectos\Presupuesto\kora_app && flutter build apk --release && "%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" install -r "build\app\outputs\flutter-apk\app-release.apk"
```

**En PowerShell:**
```powershell
cd c:\Proyectos\Presupuesto\kora_app; flutter build apk --release; if ($LASTEXITCODE -eq 0) { & "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" install -r "build\app\outputs\flutter-apk\app-release.apk" }
```

---

## Activar sincronización en tiempo real con Firebase (Gratis)
1. Sigue la guía de 6 pasos al final de [ARQUITECTURA.md](ARQUITECTURA.md).
2. Guarda el archivo descargado en: `kora_app\android\app\google-services.json`.
3. Publica las reglas de [firestore.rules](firestore.rules) en Firebase Console.
4. Vuelve a compilar e instalar con el paso **7**.

---

## Documentación del Proyecto
* [DEFINICION_PROYECTO.md](DEFINICION_PROYECTO.md) — Alcance, pantallas y funcionalidades.
* [ARQUITECTURA.md](ARQUITECTURA.md) — Stack Flutter, modelos, Firestore y guía Firebase.
* [DISENO_UX_UI.md](DISENO_UX_UI.md) — Identidad visual, colores y diseño de pantallas.
* [AGENTS.md](AGENTS.md) — Equipo de 4 agentes permanentes del proyecto.
