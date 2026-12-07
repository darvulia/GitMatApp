---
name: flutter-ux-verification
description: >-
  Use this skill to verify code quality, run unit/widget and transactional tests,
  deploy MatApp to the Android emulator (emulator-5554) or a connected physical Android
  phone via ADB, and perform visual UI/UX and zero-overflow validation.
---

# Flutter UI/UX, Overflow & Device Verification Skill

Este skill estandariza el proceso de verificación técnica, funcional (criterios de aceptación del MVP v1.0) y visual de **MatApp** en Windows tanto en emulador Android (`Medium_Phone_API_37.0` / `emulator-5554`) como en teléfono físico conectado por USB.

---

## 1. Rutas del Entorno Local
- **Flutter CLI**: `C:\dev\flutter\bin\flutter.bat`
- **Dart CLI**: `C:\dev\flutter\bin\dart.bat`
- **ADB CLI**: `C:\Users\Nebular\AppData\Local\Android\Sdk\platform-tools\adb.exe`
- **Paquete Android**: `com.purchmat.matapp`
- **Actividad Principal**: `com.purchmat.matapp/.MainActivity`

---

## 2. Flujo de Validación en 4 Etapas

### Etapa 1: Análisis Estático (Zero Warnings / Zero Errors)
```powershell
C:\dev\flutter\bin\flutter.bat analyze
```
*Criterio de éxito*: `No issues found!`.

### Etapa 2: Ejecución de Pruebas Unitarias y Transaccionales del MVP
```powershell
C:\dev\flutter\bin\flutter.bat test
```
*Criterio de éxito*: `All tests passed!` (validando cálculos exactos en gramos/centavos, redondeo `none`, pago inmediato `PAID`, inventario negativo `warning` y transacciones Drift).

### Etapa 3: Compilación e Instalación en Dispositivo Destino (Físico o Emulador)
1. Identifica los dispositivos conectados y autorizados (`device`):
   ```powershell
   & "C:\Users\Nebular\AppData\Local\Android\Sdk\platform-tools\adb.exe" devices -l
   ```
   *(Usa el `<SERIAL>` del teléfono físico conectado si está disponible, o `emulator-5554` en su defecto).*
2. Compila e instala el APK de depuración:
   ```powershell
   C:\dev\flutter\bin\flutter.bat build apk --debug
   & "C:\Users\Nebular\AppData\Local\Android\Sdk\platform-tools\adb.exe" -s <SERIAL> install -r -d -t -g build\app\outputs\flutter-apk\app-debug.apk
   & "C:\Users\Nebular\AppData\Local\Android\Sdk\platform-tools\adb.exe" -s <SERIAL> shell am force-stop com.purchmat.matapp
   & "C:\Users\Nebular\AppData\Local\Android\Sdk\platform-tools\adb.exe" -s <SERIAL> shell am start -n com.purchmat.matapp/.MainActivity
   ```

### Etapa 4: Auditoría Visual UI/UX y Cero Overflow
1. Captura la pantalla de forma limpia en binario PNG (evitando redirección `>` de PowerShell 5.1 que corrompe binarios a UTF-16LE):
   ```powershell
   & "C:\Users\Nebular\AppData\Local\Android\Sdk\platform-tools\adb.exe" -s <SERIAL> shell screencap -p /sdcard/matapp_audit.png
   & "C:\Users\Nebular\AppData\Local\Android\Sdk\platform-tools\adb.exe" -s <SERIAL> pull /sdcard/matapp_audit.png current_ui_audit.png
   ```
2. Revisa `logcat` en busca de excepciones de Flutter o desbordamientos de layout con escalado de fuente real:
   ```powershell
   & "C:\Users\Nebular\AppData\Local\Android\Sdk\platform-tools\adb.exe" -s <SERIAL> logcat -d | Select-String -Pattern "EXCEPTION CAUGHT BY|RenderFlex overflowed|LocaleDataException|SqliteException"
   ```
3. Verifica visualmente:
   - Cero franjas amarillas/negras (`RIGHT/BOTTOM OVERFLOWED BY X PIXELS`).
   - La barra inferior es una **cápsula flotante redondeada en las 4 esquinas** (`#F4B23E`, `BorderRadius.circular(30)`) separada de los bordes laterales e inferior, con `Inicio`, `Admin`, `+` central elevado (`#141E38`), `Precios`, `Balance` y punto indicador inferior en la pestaña activa, respetando `SafeArea`.
   - Fidelidad con la paleta **Kinetic Amber** (`#FBF9F5`, `#F4B23E`, `#1D2B4F`, `#141E38`) del proyecto Stitch `6865743278819428915`.

---

## 3. Política de Control de Versiones (Git / GitHub)
- **Cero Commits o Pushes Automáticos**: Al finalizar la verificación, el agente **NO** debe ejecutar `git commit` ni `git push`.
- Toda operación de guardado y sincronización en Git/GitHub es estrictamente manual por parte del usuario (regla `.agents/rules/04-git-version-control.md`).
