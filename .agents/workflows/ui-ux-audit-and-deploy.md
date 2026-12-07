---
description: Ejecuta una auditoría completa del MVP v1.0 y UI/UX (Stitch 6865743278819428915), verifica operación 100% offline, corre pruebas y despliega en dispositivo físico o emulador Android.
---

# Workflow: Auditoría MVP v1.0, UI/UX, Verificación Offline y Despliegue

Ejecuta este flujo antes de cerrar cualquier iteración de interfaz o funcionalidad en **MatApp**:

## 1. Auditoría de Cumplimiento Offline y Decisiones del MVP v1.0
1. Verifica cero referencias a `Image.network`, `NetworkImage`, `http`, `dio` o fuentes remotas en `lib/`.
2. Verifica cumplimiento de las 4 decisiones obligatorias (`docs/mvp-v1-spec.md`):
   - Redondeo `none` (2 decimales exactos desde centavos `int`, sin ajuste de redondeo).
   - Pago `immediate` (`CASH` o `SPEI_TRANSFER` únicamente, sin crédito).
   - Inventario `warning` (advierte sin bloquear y muestra saldos negativos).
   - Respaldo `manual` (exportación/restauración manual validada, sin tareas automáticas ni nube).
3. Confirma uso de `DateFormatter` y `NumberFormatter` nativos.

## 2. Auditoría Visual y Anti-Overflow (Stitch `6865743278819428915`)
1. Comprueba cumplimiento de la paleta **Kinetic Amber** (`#FBF9F5`, `#F4B23E`, `#1D2B4F`, `#141E38`, `#FFFBF3`).
2. Verifica que filas (`Row`), KPIs y la **cápsula inferior flotante redondeada en las 4 esquinas** (`FloatingAmberBottomNav` con `SafeArea`, punto indicador activo y FAB central `+`) se mantengan idénticos en todas las pantallas y soporten escalado de fuente sin `RenderFlex overflowed`.

## 3. Verificación de Calidad de Código y Pruebas
// turbo
1. Análisis estático:
   `C:\dev\flutter\bin\flutter.bat analyze`
// turbo
2. Pruebas unitarias y transaccionales:
   `C:\dev\flutter\bin\flutter.bat test`

## 4. Despliegue y Validación en Dispositivo Físico o Emulador
// turbo
1. Detecta el dispositivo activo (`<SERIAL>` físico o `emulator-5554`):
   `& "C:\Users\Nebular\AppData\Local\Android\Sdk\platform-tools\adb.exe" devices -l`
// turbo
2. Compila, instala y reinicia:
   `C:\dev\flutter\bin\flutter.bat build apk --debug`
   `& "C:\Users\Nebular\AppData\Local\Android\Sdk\platform-tools\adb.exe" -s <SERIAL> install -r -d -t -g build\app\outputs\flutter-apk\app-debug.apk`
   `& "C:\Users\Nebular\AppData\Local\Android\Sdk\platform-tools\adb.exe" -s <SERIAL> shell am force-stop com.purchmat.matapp`
   `& "C:\Users\Nebular\AppData\Local\Android\Sdk\platform-tools\adb.exe" -s <SERIAL> shell am start -n com.purchmat.matapp/.MainActivity`
3. Captura screenshot con `adb shell screencap -p /sdcard/audit.png` + `adb pull` y revisa `logcat` para garantizar 0 errores y 0 overflows.

## 5. Control de Versiones Manual (Git / GitHub)
1. Reporta los archivos modificados.
2. **NO** ejecutar `git commit` ni `git push` automáticamente; el control de versiones queda reservado al usuario de manera manual.
