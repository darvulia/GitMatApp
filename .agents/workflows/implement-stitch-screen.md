---
description: Implementa o actualiza una de las 13 pantallas del MVP v1.0 de MatApp siguiendo el diseño UI/UX de Google Stitch (Proyecto ID 6865743278819428915) en modo 100% offline y libre de overflow.
---

# Workflow: Implementar Pantalla desde Google Stitch (`6865743278819428915`)

Sigue estos pasos ordenados para construir o actualizar cualquiera de las **13 pantallas del MVP v1.0** de **MatApp** conforme a `docs/mvp-v1-spec.md` y al diseño **Kinetic Amber**:

## 1. Sincronización de Especificación Funcional y UI/UX
1. Verifica los requisitos funcionales de la pantalla en `docs/mvp-v1-spec.md` (Sección 6 y Sección 10).
2. Lee la guía visual y tokens en `.agents/skills/stitch-ui-ux-sync/SKILL.md` y `.agents/skills/stitch-ui-ux-sync/references/stitch-6865743278819428915-tokens.md`.
3. Si requieres consultar pantallas en vivo desde Google Stitch, utiliza el proyecto `6865743278819428915` vía MCP `stitch`.

## 2. Verificación de Tokens de Tema (`lib/core/theme/`)
1. Confirma el uso exclusivo de tokens `AppColors` y `AppShadows` (`brandYellow #F4B23E`, `brandDark #1D2B4F`, `scaffoldBackground #FFFDF8`, `surfaceWarm #FFFBF3`, `brandMuted #7E889B`).

## 3. Construcción de Componentes UI/UX (100% Offline y Anti-Overflow)
1. Estructura la pantalla con fondo `#FBF9F5` y padding inferior suficiente (`120px-130px`) con `Scaffold(extendBody: true)` para que el contenido fluya detrás de la **cápsula flotante inferior redondeada en las 4 esquinas** (`FloatingAmberBottomNav`, `BorderRadius.circular(30)`, ítems `Inicio`, `Admin`, `+`, `Precios`, `Balance` con punto activo inferior).
2. Tarjetas claras con `BorderRadius.circular(24)`, borde `#FEF3C7` y `AppShadows.soft`; inputs cálidos `#FFFBF3` con `BorderRadius.circular(16)` y borde `#FDE68A`.
3. Aplica protección obligatoria contra `RenderFlex overflowed` en dispositivos físicos con fuentes escaladas (`Expanded`/`Flexible` en `Row`, `TextOverflow.ellipsis` y `FittedBox` en montos y métricas).
4. Conecta el estado exclusivamente mediante Riverpod (`ConsumerWidget` / `ConsumerStatefulWidget`) sin lógica de cálculo en widgets y con cero recursos de red.

## 4. Validación y Despliegue en Dispositivo / Emulador
// turbo
1. Ejecuta el análisis estático:
   `C:\dev\flutter\bin\flutter.bat analyze`
// turbo
2. Ejecuta los tests unitarios:
   `C:\dev\flutter\bin\flutter.bat test`
3. Compila e instala en el teléfono físico conectado o en `emulator-5554`, captura screenshot mediante `adb shell screencap -p /sdcard/...` + `adb pull` y verifica `0` errores y `0` overflows en `logcat`.

## 5. Control de Versiones Manual (Git / GitHub)
1. Informa al usuario los archivos modificados o creados.
2. **NO** ejecutar `git commit` ni `git push` automáticamente; el versionado y publicación en GitHub se realizan de forma estrictamente manual por el usuario.
