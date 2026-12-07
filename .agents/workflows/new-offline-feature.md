---
description: Crea una nueva funcionalidad del MVP v1.0 en MatApp bajo Clean Architecture, persistencia 100% offline con Drift SQLite (enteros en centavos/gramos) y diseño UI/UX Kinetic Amber (Stitch 6865743278819428915).
---

# Workflow: Nueva Funcionalidad Offline-First (MatApp MVP v1.0)

Utiliza este flujo paso a paso para implementar cualquiera de las fases del MVP v1.0 (`docs/mvp-v1-spec.md`):

## 1. Capa de Dominio (`lib/features/<feature>/domain/`)
1. Verifica que la funcionalidad esté dentro del alcance del MVP v1.0 (sin login, sin crédito, sin redondeo comercial, sin QR, sin sincronización nube).
2. Define la entidad inmutable en `domain/entities/` con `Equatable`, utilizando enteros para dinero (`*_cents`), pesos (`*_grams`) y porcentajes (`*_basis_points`).
3. Aplica las reglas y fórmulas del skill `metal-purchase-domain` (tara, merma `PERCENT`/`FIXED`, pago `immediate` con `CASH` o `SPEI_TRANSFER`, inventario `warning` con saldos negativos permitidos, caja única).
4. Declara el contrato en `domain/repositories/` y los casos de uso en `domain/usecases/`.

## 2. Capa de Datos y Persistencia Local (`lib/database/` y `data/`)
1. Revisa el esquema oficial y patrones transaccionales en `.agents/skills/offline-drift-persistence/SKILL.md`.
2. Si agregas o modificas tablas en `lib/database/app_database.dart`, incrementa `schemaVersion`, define la migración en `onUpgrade` y prohíbe borrados físicos en registros transaccionales confirmados.
// turbo
3. Regenera el código de Drift si se modificó la base de datos:
   `C:\dev\flutter\bin\dart.bat run build_runner build --delete-conflicting-outputs`
4. Implementa las escrituras multi-tabla (ej. ticket + egreso de caja + entrada de inventario) dentro de bloques `transaction(() async { ... })` en Drift.

## 3. Capa de Presentación (`lib/features/<feature>/presentation/`)
1. Crea los providers reactivos (`StreamProvider` / `NotifierProvider`) en `presentation/providers/`.
2. Construye la pantalla y widgets siguiendo el skill `stitch-ui-ux-sync` (Proyecto Stitch `6865743278819428915`):
   - Fondo `#FFFDF8`, tarjetas `#FFFFFF` `rounded-3xl`, tarjetas destacadas `#1D2B4F`, inputs cálidos `#FFFBF3`, CTA `#1D2B4F` / `#F4B23E`.
   - Protección anti-overflow (`Expanded`, `Flexible`, `TextOverflow.ellipsis`, `FittedBox`, `SafeArea`).
3. Usa `DateFormatter` y `NumberFormatter` de `lib/core/utils/` mostrando importes exactos a 2 decimales.

## 4. Pruebas y Verificación
1. Agrega pruebas unitarias y transaccionales en `test/` cubriendo casos normales, validaciones y casos borde (rollback, inventario negativo, unicidad de lista predeterminada).
// turbo
2. Ejecuta `C:\dev\flutter\bin\flutter.bat analyze` y `C:\dev\flutter\bin\flutter.bat test`.

## 5. Control de Versiones Manual (Git / GitHub)
1. Informa al usuario los archivos creados o modificados.
2. **NO** ejecutar `git commit` ni `git push` automáticamente; el control de versiones es estrictamente manual por parte del usuario.
