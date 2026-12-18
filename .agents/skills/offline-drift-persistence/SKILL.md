---
name: offline-drift-persistence
description: >-
  Use this skill when creating, modifying, querying, migrating, or backing up/restoring
  local SQLite tables, DAOs, seed data, atomic transactions, or repositories in MatApp
  MVP v1.0 using Drift.
---

# Offline Drift Persistence & Manual Backup Skill (MVP v1.0)

Este skill define el modelo de datos oficial, las reglas transaccionales y el flujo de respaldo/restauración manual para la base de datos **SQLite 100% Offline** de MatApp mediante **Drift** (`lib/database/app_database.dart`), alineado con `docs/mvp-v1-spec.md`.

---

## 1. Principios de Almacenamiento en SQLite

1. **Claves Foráneas Activas**: En `beforeOpen`, ejecutar siempre `await customStatement('PRAGMA foreign_keys = ON');`.
2. **Convención de Nombres y Tipos**:
   - Nombres de tablas y columnas en `snake_case`.
   - Llaves primarias `id TEXT PRIMARY KEY` (UUID v4).
   - **Dinero en centavos**: `INTEGER` (`*_cents`), nunca `REAL`.
   - **Pesos en gramos**: `INTEGER` (`*_grams`), nunca `REAL`.
   - **Merma porcentual**: `INTEGER` en puntos base (`*_basis_points`, `1% = 100`).
   - **Fechas**: `TEXT` en formato ISO-8601.
3. **Cero Borrado Físico Transaccional**: Prohibido ejecutar `DELETE` sobre `purchase_tickets` pagados, `inventory_movements`, `cash_movements`, `cash_cuts` o `delivery_cutoffs` confirmados.

---

## 2. Esquema Oficial del MVP v1.1 (17 Tablas)

### 2.1 Catálogos
1. **`material_classifications`**: `id`, `name`, `description`, `is_active` (default 1), `created_at`, `updated_at`.
2. **`materials`**: `id`, `classification_id` (FK), `code` (UNIQUE NULL), `name`, `description`, `quality_label` (NULL), `icon_name` (NULL), `default_shrinkage_pct`, `sale_price_per_kg_cents` (default 0, precio de venta por kg en centavos), `is_active` (default 1), `created_at`, `updated_at`.
3. **`sellers`**: `id`, `name`, `phone`, `notes`, `is_active` (default 1), `created_at`, `updated_at`.
4. **`buyers`**: `id`, `name`, `phone`, `notes`, `is_active` (default 1), `created_at`, `updated_at`.

### 2.2 Listas de Precios
5. **`price_lists`**: `id`, `folio` (`UNIQUE`, `LST-####`), `name`, `description`, `cloned_from_id` (FK self NULL), `is_default` (default 0), `is_active` (default 1), `created_at`, `updated_at`. *(Garantizar transaccionalmente una sola lista activa con `is_default = 1`)*.
6. **`price_list_items`**: `id`, `price_list_id` (FK), `material_id` (FK), `price_per_kg_cents` (`INTEGER`), `created_at`, `updated_at`. Restricción `UNIQUE(price_list_id, material_id)`.

### 2.3 Compras (Sin `rounding_adjustment_amount` ni `CREDIT`)
7. **`purchase_tickets`**: `id`, `folio` (`UNIQUE`, `CMP-YYYYMMDD-####`), `seller_id` (FK NULL, opcional), `seller_name` (NULL, texto libre o snapshot), `price_list_id` (FK NULL), `purchase_date`, `subtotal_cents`, `total_payable_cents`, `total_paid_cents` (default 0, importe real pagado en mostrador), `total_gross_weight_grams`, `total_shrinkage_weight_grams`, `total_net_weight_grams`, `payment_method` (`CASH` | `SPEI_TRANSFER`), `payment_reference`, `status` (`DRAFT` | `PAID` | `CANCELLED`), `notes`, `created_at`, `paid_at`, `cancelled_at`.
8. **`purchase_ticket_items`**: `id`, `purchase_ticket_id` (FK), `material_id` (FK), `material_code` (NULL), `material_name`, `classification_id` (NULL), `classification_name` (NULL), `quality_label` (NULL), `gross_weight_grams`, `tare_weight_grams` (default 0), `shrinkage_type` (`PERCENT` | `FIXED`), `shrinkage_pct_basis_points`, `shrinkage_weight_grams` (default 0), `net_weight_grams`, `price_per_kg_cents`, `line_total_cents`, `quality_notes`, `created_at`.

### 2.4 Inventario
9. **`inventory_movements`**: `id`, `material_id` (FK), `movement_type` (`PURCHASE_IN` | `DELIVERY_OUT` | `ADJUSTMENT_IN` | `ADJUSTMENT_OUT` | `CANCELLATION_IN` | `CANCELLATION_OUT`), `quantity_grams` (`CHECK > 0`), `reference_type`, `reference_id`, `notes`, `created_at`.
   - *Consulta de existencia*: `SUM(CASE WHEN movement_type IN ('PURCHASE_IN','ADJUSTMENT_IN','CANCELLATION_IN') THEN quantity_grams ELSE -quantity_grams END)`. Puede ser negativa (`warning`).

### 2.5 Caja Única y Cortes
10. **`cash_register`**: `id`, `opening_balance_cents`, `opened_at`, `is_open` (default 1), `closed_at`, `created_at`.
11. **`cash_movement_categories`**: `id`, `name`, `direction` (`INFLOW` | `OUTFLOW`), `is_active` (default 1).
12. **`cash_movements`**: `id`, `cash_register_id` (FK), `category_id` (FK NULL), `direction` (`INFLOW` | `OUTFLOW`), `amount_cents` (`CHECK > 0`), `payment_method` (` NULL` | `CASH` | `SPEI_TRANSFER`), `reference_type`, `reference_id`, `description`, `movement_at`, `created_at`.
13. **`cash_cuts`**: `id`, `folio` (`UNIQUE`, `CAJ-YYYYMMDD-####`), `cash_register_id` (FK), `cut_date`, `opening_balance_cents`, `total_inflows_cents`, `total_outflows_cents`, `expected_balance_cents`, `counted_cash_cents`, `difference_cents`, `notes`, `created_at`.

### 2.6 Cortes de Entrega y Respaldo
14. **`delivery_cutoffs`**: `id`, `folio` (`UNIQUE`, `ENT-YYYYMMDD-####`), `buyer_id` (FK NULL), `destination_name`, `delivery_date`, `status` (`DRAFT` | `CONFIRMED` | `CANCELLED`), `notes`, `created_at`, `confirmed_at`.
15. **`delivery_packages`**: `id`, `delivery_cutoff_id` (FK), `material_id` (FK), `package_type` (`SACK` | `BALE` | `DRUM` | `CUBE`), `package_count` (default 1), `net_weight_grams`, `shrinkage_pct_basis_points` (default 0), `reference_price_per_kg_cents` (default 0), `sale_price_per_kg_cents` (default 0), `notes`, `created_at`.
16. **`backup_history`** *(opcional recomendada)*: `id`, `code`, `file_name`, `file_path`, `created_at`, `file_size_bytes`, `status` (`SUCCESS` | `FAILED`), `notes`.
17. **`report_exports`** *(opcional recomendada)*: `id`, `format` (`PDF` | `XLSX`), `period_type` (`DAY` | `WEEK` | `MONTH` | `RANGE`), `start_date`, `end_date`, `classification_filter`, `material_filter`, `include_financial_summary`, `include_seller_and_rate_detail`, `record_count`, `total_spent_cents`, `file_name`, `file_path`, `shared_via` (`DOWNLOAD` | `WHATSAPP` | `EMAIL` | NULL), `created_at`.

---

## 3. Patrones Transaccionales Obligatorios en Drift

1. **Confirmar Compra (`transaction`)**:
   - Validar ticket y líneas $\rightarrow$ Generar folio `CMP-YYYYMMDD-####` $\rightarrow$ Insertar `purchase_tickets` (`PAID`) y `purchase_ticket_items` $\rightarrow$ Insertar `cash_movements` (`OUTFLOW`, `reference_type: 'PURCHASE_TICKET'`) $\rightarrow$ Insertar `inventory_movements` (`PURCHASE_IN` por ítem). Si falla un paso, Drift hace rollback completo.
2. **Cancelar Compra Pagada (`transaction`)**:
   - Marcar `purchase_tickets.status = 'CANCELLED'` y `cancelled_at` $\rightarrow$ Insertar `cash_movements` (`INFLOW` de reversión) $\rightarrow$ Insertar `inventory_movements` (`CANCELLATION_OUT` por ítem).
3. **Confirmar Corte de Entrega (`transaction`)**:
   - Generar folio `ENT-YYYYMMDD-####` $\rightarrow$ Guardar `delivery_cutoffs` (`CONFIRMED`) y `delivery_packages` $\rightarrow$ Insertar `inventory_movements` (`DELIVERY_OUT` por paquete).

---

## 4. Respaldo y Restauración Manual (`manual`)

- **Exportar Respaldo**: Ejecutar `VACUUM INTO '<target_path>'` o asegurar checkpoint de WAL (`PRAGMA wal_checkpoint(FULL)`) antes de copiar el archivo hacia la ruta elegida manualmente por el usuario, registrando el resultado en `backup_history`.
- **Restaurar Respaldo**:
  1. Abrir el archivo candidato en modo solo lectura temporal y verificar `PRAGMA integrity_check;`, existencia de tablas requeridas y `PRAGMA user_version` (`schemaVersion` compatible).
  2. Crear copia temporal de seguridad de la BD actual.
  3. Cerrar `AppDatabase`, reemplazar el archivo local, reabrir la conexión e invalidar providers de Riverpod. Ante fallo, restituir la copia previa automáticamente.

---

## 5. Regeneración y Verificación
1. Tras editar tablas o migraciones (`schemaVersion` + `onUpgrade`), ejecuta:
   ```powershell
   C:\dev\flutter\bin\dart.bat run build_runner build --delete-conflicting-outputs
   ```
2. Ejecuta `C:\dev\flutter\bin\flutter.bat analyze` y `C:\dev\flutter\bin\flutter.bat test` (incluyendo pruebas con `NativeDatabase.memory()` para transacciones y rollbacks).
