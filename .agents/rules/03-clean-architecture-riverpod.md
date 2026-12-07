# Regla 03: Clean Architecture, Riverpod y Estándares de Código (MVP v1.0)

MatApp sigue una separación estricta por capas bajo **Clean Architecture** organizada por módulos funcionales (`lib/features/<feature>/`), manteniendo toda la lógica de cálculo y reglas del MVP fuera de los widgets.

## 1. Módulos Funcionales del MVP
La organización en `lib/features/` cubre los dominios del MVP v1.0:
- `dashboard/` — Resumen operativo de caja única, compras del día, inventario/acopio y accesos rápidos.
- `catalogs/` (o `materials/`, `sellers/`, `buyers/`) — Clasificaciones de materiales, materiales, vendedores y compradores.
- `price_lists/` — Listas de precios, clonación transaccional y gestión de lista única predeterminada.
- `purchases/` — Tickets de compra multi-detalle, cálculo de tara/merma/neto, pago inmediato (`CASH` / `SPEI_TRANSFER`) y cancelación por reversión.
- `inventory/` — Movimientos de inventario (`PURCHASE_IN`, `DELIVERY_OUT`, `ADJUSTMENT_*`, `CANCELLATION_*`), consulta de existencias (incluyendo negativos) y alertas `warning`.
- `cash_register/` — Caja única del negocio, saldo inicial, categorías, ingresos/egresos y cortes diarios (`cash_cuts`) con arqueo.
- `deliveries/` — Cortes de entrega a fundición (`delivery_cutoffs`), paquetes (`SACK`, `BALE`, `DRUM`, `CUBE`) y generación de manifiesto PDF/imprimible sin QR.
- `reports/` — Reportes operativos y financieros por rango de fechas, vendedor, material, inventario y caja.
- `settings_backup/` — Configuración básica, exportación de respaldo manual SQLite y restauración validada.

## 2. Estructura de Capas por Feature
Cada módulo debe respetar:

1. **`domain/` (Puro Dart — Cero dependencias de Flutter UI o Drift)**:
   - `entities/`: Clases inmutables con `Equatable` operando con tipos exactos (gramos `int`, centavos `int`, puntos base `int`) y lógica de dominio pura.
   - `repositories/`: Contratos abstractos (`abstract class ...Repository`).
   - `usecases/`: Casos de uso atómicos (ej. `ConfirmImmediatePurchaseUseCase`, `ClonePriceListUseCase`, `ConfirmDeliveryCutoffUseCase`, `CreateManualBackupUseCase`).
2. **`data/` (Implementación e Infraestructura Local)**:
   - `models/`: Mapeo limpio entre filas generadas por Drift (`snake_case` en SQLite) y entidades de dominio.
   - `datasources/`: Acceso a `AppDatabase` y ejecución de bloques `transaction(() async { ... })`.
   - `repositories/`: Implementación concreta de repositorios transformando errores técnicos en `DatabaseFailure`, `ValidationFailure` o `BackupRestoreFailure`.
3. **`presentation/` (UI/UX Stitch + Estado Reactivo)**:
   - `providers/`: Providers de `flutter_riverpod` (`StreamProvider`, `FutureProvider`, `NotifierProvider`).
   - `screens/` y `widgets/`: Interfaz construida con el sistema **Kinetic Amber** (`6865743278819428915`), sin lógica aritmética de negocio incrustada en widgets.

## 3. Reglas de Gestión de Estado (Riverpod)
- **Prohibido acceder a `AppDatabase` desde `Widget`s**: Todo widget consume estado mediante `ref.watch(...)` y dispara comandos mediante `ref.read(...)`.
- **Reactividad Completa**: Al confirmar o cancelar una compra, los `StreamProvider` de tickets, saldo de caja única, existencias de inventario y métricas del Dashboard deben actualizarse automáticamente.
- **Reinicio Limpio tras Restaurar Respaldo**: Al restaurar manualmente un archivo SQLite válido, se deben cerrar las conexiones activas e invalidar los providers (`ref.invalidate(...)`) para reflejar el estado restaurado sin datos residuales en memoria.
- **Manejo Explícito de `AsyncValue`**: Todo `AsyncValue` en la UI debe manejar `.when(data: ..., loading: ..., error: ...)` respetando la estética `#FFFDF8` / `#1D2B4F` / `#F4B23E`.

## 4. Calidad y Pruebas Obligatorias
- Todo cálculo de tara, merma (`PERCENT` y `FIXED`), importe exacto en centavos sin redondeo comercial, unicidad de lista predeterminada, reversión de compra, arqueo de caja e inventario negativo debe contar con pruebas unitarias en `test/`.
- El comando `flutter analyze` debe reportar **0 issues** antes de finalizar cualquier entrega.
