# MatApp — Especificación funcional y técnica del MVP
**Versión:** 1.2  
**Fecha:** 17 de diciembre de 2026  
**Estado:** Alcance actualizado con manejo de Precio de Venta por kg en catálogo de materiales y cortes de entrega a fundición

## 1. Propósito

Este documento define el alcance funcional, las reglas de negocio y la especificación técnica de la primera versión operativa de MatApp. La aplicación permitirá controlar, desde un único teléfono móvil, la compra de materiales reciclables, su inventario, los movimientos de caja y las entregas consolidadas a fundición.

El MVP prioriza una operación local, sencilla y confiable. Las funcionalidades de multiusuario, sucursales, terminales POS, integración con básculas, sincronización y servicios en la nube quedan fuera de esta primera versión.

## 2. Decisiones confirmadas

| Parámetro | Decisión | Regla |
|---|---|---|
| Redondeo de efectivo | `none` | No redondear. Conservar el importe exacto a dos decimales. |
| Pago de compras | `immediate` | Toda compra confirmada se paga en el mismo flujo. |
| Inventario insuficiente | `warning` | Advertir, permitir continuar y aceptar existencia negativa. |
| Respaldo | `manual` | El usuario inicia y guarda el respaldo manualmente. |

Estas decisiones son obligatorias para la implementación del MVP y reemplazan cualquier configuración previa incompatible.

## 3. Alcance funcional

### 3.1 Incluido

- Aplicación móvil local para un solo dispositivo.
- Base de datos SQLite administrada con Drift.
- Alta, edición y consulta de materiales (con precio de compra en listas de precios y **precio de venta por kg** independiente para entregas a fundición).
- Clasificaciones de materiales.
- Catálogo de compradores (clientes a quienes se entrega material).
- Catálogo de vendedores (personas o negocios que venden material).
- Listas de precios, clonación de listas y selección de lista predeterminada.
- Registro de compras mediante tickets o boletas de entrada con **carrito multi-ítem** y **modal de selección múltiple de materiales del catálogo** (búsqueda por nombre/código y filtro por clasificación).
- Selección de lista de precios activa en la compra (por defecto la predeterminada) con actualización automática de tarifas por kg.
- Captura de peso bruto, tara (opcional), merma porcentual o en kilogramos, peso neto, precio por kilogramo, **total pagado editable en mostrador** (puede diferir del total calculado a pagar, sin generar crédito ni saldo pendiente) y **proveedor/vendedor opcional**.
- Pago inmediato de compras por efectivo o transferencia.
- **Historial de compras aprobado** con tarjeta KPI de resumen del período (Total gastado, Material neto, Merma y %), filtros combinados por período (`Día`, `Semana`, `Mensual`, `Rango` con fecha inicio/fin y acciones `Limpiar`/`Aplicar`), clasificación y material, y cancelación lógica con reversión.
- **Exportación local del historial filtrado a PDF y Excel (`.xlsx`)** con opciones configurables (resumen financiero, detalle de vendedor y tarifa por kg), descarga local y compartición mediante hoja nativa del sistema operativo (WhatsApp, Correo, Archivos).
- Inventario mediante movimientos de entrada y salida.
- Caja única del negocio: saldo inicial, ingresos, egresos y corte diario.
- Cortes de entrega a fundición con paquetes y tipos de empaque.
- Manifiesto de entrega sin QR.
- Reportes operativos y financieros básicos.
- Respaldo y restauración manual.

### 3.2 Fuera del MVP

- Inicio de sesión, usuarios, roles y permisos.
- Multiempresa y sucursales.
- Múltiples cajas, turnos y estaciones.
- Terminales POS.
- Comunicación con básculas, impresoras u otro hardware.
- Sincronización con nube o uso de API/backend.
- Operación multi-dispositivo.
- Notificaciones push automáticas, envío automatizado vía API de WhatsApp o servidor SMTP de correo *(se permite únicamente compartir archivos PDF/Excel generados localmente mediante el selector/intent nativo del sistema operativo)*.
- Contabilidad fiscal o pólizas contables.
- Liquidación automática de fundición.
- QR, precintos digitales o trazabilidad avanzada por lote.
- Compras a crédito o pagos pendientes.

## 4. Conceptos del negocio

- **Vendedor:** persona o negocio al que MatApp compra material.
- **Comprador:** persona o negocio al que se entrega o vende material.
- **Material:** tipo de metal o material reciclable, por ejemplo acero, bronce, cobre o aluminio.
- **Clasificación:** agrupación de materiales o calidades.
- **Lista de precios:** conjunto de precios por material. Una lista puede clonarse de otra y una sola se identifica como predeterminada.
- **Ticket de compra:** encabezado de una operación de compra con uno o varios detalles de materiales/pesajes.
- **Movimiento de inventario:** entrada, salida o ajuste de una cantidad de material.
- **Movimiento de caja:** ingreso o egreso monetario.
- **Corte de caja:** cierre de la actividad financiera de un día.
- **Corte de entrega:** consolidación de paquetes de material que salen hacia una fundición o destino.

## 5. Flujo operativo principal

1. Configurar clasificaciones, materiales, vendedores, compradores y lista de precios.
2. Registrar el saldo inicial de caja.
3. Recibir material del vendedor.
4. Capturar uno o varios detalles de pesaje.
5. Calcular tara, merma, peso neto e importe.
6. Confirmar y pagar inmediatamente la compra.
7. Registrar en una única transacción local el ticket pagado, el egreso de caja y la entrada de inventario.
8. Consultar existencias por material.
9. Preparar paquetes y registrar un corte de entrega.
10. Registrar ingresos o gastos adicionales de caja.
11. Realizar el corte de caja al finalizar la jornada.
12. Generar un respaldo manual de la información.

## 6. Reglas de negocio

### 6.1 Cálculo de peso y merma

Se capturan peso bruto y tara. La merma puede expresarse como porcentaje o como cantidad fija en kilogramos.

Fórmulas:

- `peso_con_tara = peso_bruto - tara`
- Si la merma es porcentual: `merma_kg = peso_con_tara * merma_pct / 100`
- Si la merma es fija: `merma_kg = merma_kg_capturada`
- `peso_neto = peso_con_tara - merma_kg`
- `importe_detalle = peso_neto * precio_por_kg`
- `total_compra = suma(importe_detalle)`

Validaciones mínimas:
- Peso bruto, tara, merma y precio no pueden ser negativos.
- Tara no puede ser mayor que el peso bruto.
- Merma no puede ser mayor que el peso después de tara.
- El peso neto no puede ser negativo.
- El detalle debe identificar un material.
- Guardar el porcentaje/cantidad de merma y el precio aplicado como fotografía histórica de la operación; cambios posteriores al catálogo o lista no alteran tickets existentes.

### 6.2 Redondeo: `none` y Total Pagado en mostrador

- No aplicar redondeo automático a múltiplos de $0.50, $1.00 ni otro importe.
- No generar ajuste de redondeo automático (`rounding_adjustment_amount` prohibido).
- El total calculado (`total_payable_cents`) se conserva con precisión monetaria exacta de dos decimales.
- En el flujo de compra se propone `total_paid_cents = total_payable_cents`, pero el operador puede ajustar manualmente el campo **Total Pagado ($)** (*"Puede diferir del total a pagar"*) cuando existe un acuerdo directo en mostrador.
- Esta diferencia **no genera crédito, adeudo ni saldo pendiente**: el ticket queda liquidado de inmediato (`PAID`) y el egreso en caja única (`cash_movements`) registra exactamente `total_paid_cents` (el dinero realmente desembolsado).

Ejemplo: `95.06 kg × $150.00/kg = $14,259.00`. Se calcula exactamente `$14,259.00` (`total_payable_cents = 1425900`) y por defecto se paga `$14,259.00` (`total_paid_cents = 1425900`).

### 6.3 Pago inmediato: `immediate` y Proveedor/Vendedor opcional

- Una compra no puede confirmarse sin método de pago (`CASH` por defecto o `SPEI_TRANSFER`).
- Métodos permitidos: `CASH` y `SPEI_TRANSFER`.
- No se permite `CREDIT`, saldo pendiente ni pago diferido.
- **Proveedor / Vendedor opcional**: una compra puede vincularse a un vendedor del catálogo (`seller_id`), capturar únicamente un nombre libre en mostrador (`seller_name`), o guardarse sin vendedor asignado (`seller_id = NULL`, `seller_name = NULL`).
- Al confirmar la compra, el ticket queda en estado `PAID`, se registra `paid_at` y un egreso de caja (`OUTFLOW`) por `total_paid_cents` vinculado al ticket.
- El movimiento de caja conserva el método de pago y la referencia de transferencia cuando aplique.
- La compra pagada genera simultáneamente las entradas de inventario (`PURCHASE_IN`) por cada ítem del carrito.
- Si falla cualquiera de los registros relacionados, la transacción completa se revierte.

Estados del ticket:
- `DRAFT`: captura no confirmada.
- `PAID`: compra confirmada y pagada.
- `CANCELLED`: compra cancelada mediante operación de reversión.

No se debe borrar físicamente una compra pagada. La acción de eliminar/cancelar en el historial ejecuta una **cancelación lógica** con confirmación que cambia el estado a `CANCELLED` y genera movimientos inversos de caja e inventario conservando el historial auditable.

### 6.4 Inventario insuficiente: `warning`

- El inventario se calcula por material sumando entradas y restando salidas.
- Al intentar registrar una salida superior a la existencia, mostrar una advertencia con existencia actual, cantidad solicitada y saldo resultante.
- Permitir continuar después de la advertencia.
- Las existencias negativas son válidas y deben mostrarse claramente.
- No bloquear la entrega ni el ajuste por falta de existencia.
- Cada salida debe generar su movimiento correspondiente.
- No modificar movimientos históricos para corregir el saldo; utilizar un movimiento de ajuste.

Fórmula:
`existencia = entradas - salidas + ajustes netos`

Los movimientos se guardan en unidad base de gramos (entero) para evitar errores de precisión. La interfaz puede mostrar kilogramos.

### 6.5 Respaldo manual: `manual`

- El usuario inicia el respaldo desde Configuración.
- El sistema crea un archivo de respaldo en una ubicación elegida por el usuario.
- Mostrar resultado, fecha, hora y ubicación del último respaldo exitoso.
- No ejecutar respaldos automáticos ni depender de una tarea programada del sistema operativo.
- No subir información a la nube.
- Antes de restaurar, validar integridad, versión de esquema y compatibilidad.
- Solicitar confirmación antes de reemplazar la base local.
- Recomendar crear un respaldo actual antes de restaurar.
- La restauración debe cerrar conexiones, validar el archivo y reemplazar la base de forma segura; ante un error, conservar la base anterior.

### 6.6 Listas de precios

- Se pueden crear listas desde cero o clonar una lista existente.
- La clonación copia los materiales y precios de la lista de origen; la nueva lista es independiente.
- Puede existir una sola lista predeterminada activa.
- La lista predeterminada se propone automáticamente al registrar compras.
- El usuario puede seleccionar otra lista disponible para una compra, si el flujo de interfaz lo permite.
- El precio aplicado se copia al detalle del ticket y no cambia si posteriormente se modifica la lista.
- No existe sincronización hacia básculas ni terminales.

### 6.7 Caja única

- MatApp maneja una sola caja lógica para el negocio.
- La caja inicia con un saldo inicial registrado por el usuario.
- Los ingresos aumentan el saldo; los egresos lo disminuyen.
- Cada compra pagada genera un egreso.
- Los gastos se registran como egresos con categoría, importe, fecha y descripción.
- El corte diario presenta saldo inicial, ingresos, compras, otros egresos, saldo esperado, efectivo contado y diferencia.
- La diferencia de arqueo se registra; no debe modificar retroactivamente movimientos.
- No se permiten movimientos monetarios con importe cero o negativo.

Fórmulas:
- `saldo_esperado = saldo_inicial + ingresos - egresos`
- `diferencia = efectivo_contado - saldo_esperado`

El cierre automático a medianoche no forma parte del MVP. El usuario realiza el corte manualmente al terminar la jornada.

### 6.8 Cortes de entrega a fundición

- Un corte agrupa paquetes de material que salen del inventario.
- Cada paquete identifica material, clasificación/calidad, tipo de empaque, cantidad de empaques, peso neto y **precio de venta por kilogramo** (`sale_price_per_kg_cents`), guardado como fotografía histórica independiente del precio de compra.
- Al agregar un paquete se propone el precio de venta registrado en `materials.sale_price_per_kg_cents` (si es `$0.00`, se solicita capturarlo manualmente sin tomar por error el precio de compra).
- Tipos de empaque iniciales: costal, atado/paca, tambor y cubo.
- Los paquetes se consideran limpios y con 0% de merma para la entrega, de acuerdo con la regla operativa definida.
- El destino se captura como texto libre; no se requiere catálogo de fundiciones en el MVP.
- El manifiesto se genera en PDF o formato imprimible y no incluye QR.
- Al confirmar el corte se registran salidas de inventario por material.
- Si la salida deja inventario negativo, mostrar advertencia y permitir continuar.
- No se incluye pesaje camionero certificado ni integración con hardware.

### 6.9 Historial de compras y exportación de reportes (PDF / Excel `.xlsx`)

- El historial muestra únicamente compras confirmadas (`PAID`) con KPIs agregados del conjunto filtrado:
  - `total_spent_cents = SUM(total_paid_cents)` (o `SUM(line_total_cents)` cuando se filtra por material/clasificación específica).
  - `total_net_weight_grams = SUM(net_weight_grams)`.
  - `total_shrinkage_weight_grams = SUM(shrinkage_weight_grams)` y porcentaje de merma respecto al peso bruto total.
- Filtros combinables en tiempo real:
  - **Período**: `Día`, `Semana`, `Mensual` y `Rango` (con campos `Fecha inicio` y `Fecha fin` + botones `Limpiar` y `Aplicar`).
  - **Categoría / Clasificación**: `Todas las categorías` o cualquier clasificación activa (`No Ferrosos`, `Ferrosos`, `Aleaciones`, etc.).
  - **Material**: `Todos` o un material específico del catálogo.
- **Exportación local desde modal (`Exportar Historial`)**:
  - Hereda automáticamente el alcance de filtros activos (período, categoría, cantidad de registros e importe total).
  - Formatos soportados 100% offline: **Documento PDF** (impresión/mostrador con KPIs) y **Hoja de Cálculo Excel (`.xlsx`)** (datos tabulados con peso bruto, neto, merma y tarifas por kg).
  - Opciones configurables por checkbox:
    1. `Incluir resumen financiero (Total gastado, Material neto, Merma)`.
    2. `Incluir detalle de vendedor y tarifa por kg`.
  - Acciones disponibles: `Descargar Reporte` (almacenamiento local), `Enviar por WhatsApp` y `Enviar por Correo` (ambas mediante compartición nativa del sistema operativo con el archivo generado localmente).

## 7. Modelo de datos propuesto

La base local se organiza en las siguientes tablas. Todas las tablas transaccionales deben contar con identificador único, fecha de creación y referencias consistentes. Los nombres se expresan en `snake_case`.

### 7.1 Catálogos

#### `material_classifications`
- `id TEXT PRIMARY KEY`
- `name TEXT NOT NULL`
- `description TEXT NULL`
- `is_active INTEGER NOT NULL DEFAULT 1`
- `created_at TEXT NOT NULL`
- `updated_at TEXT NOT NULL`

#### `materials`
- `id TEXT PRIMARY KEY`
- `classification_id TEXT NOT NULL REFERENCES material_classifications(id)`
- `code TEXT NULL UNIQUE`
- `name TEXT NOT NULL`
- `description TEXT NULL`
- `quality_label TEXT NULL` *(etiqueta de grado/calidad/estado, p. ej. `Primera`, `Segunda`, `Calidad A`, `Limpio`, `Estándar`)*
- `icon_name TEXT NULL` *(identificador de ícono local para tarjetas del catálogo, p. ej. `bolt`, `layers`, `hexagon`, `view_in_ar`, `precision_manufacturing`)*
- `default_shrinkage_pct REAL NOT NULL DEFAULT 0`
- `sale_price_per_kg_cents INTEGER NOT NULL DEFAULT 0` *(precio de venta base por kg en centavos para cortes de entrega; no altera las listas de precios de compra)*
- `is_active INTEGER NOT NULL DEFAULT 1`
- `created_at TEXT NOT NULL`
- `updated_at TEXT NOT NULL`

#### `sellers`
- `id TEXT PRIMARY KEY`
- `name TEXT NOT NULL`
- `phone TEXT NULL`
- `notes TEXT NULL`
- `is_active INTEGER NOT NULL DEFAULT 1`
- `created_at TEXT NOT NULL`
- `updated_at TEXT NOT NULL`

#### `buyers`
- `id TEXT PRIMARY KEY`
- `name TEXT NOT NULL`
- `phone TEXT NULL`
- `notes TEXT NULL`
- `is_active INTEGER NOT NULL DEFAULT 1`
- `created_at TEXT NOT NULL`
- `updated_at TEXT NOT NULL`

### 7.2 Listas de precios

#### `price_lists`
- `id TEXT PRIMARY KEY`
- `name TEXT NOT NULL`
- `description TEXT NULL`
- `cloned_from_id TEXT NULL REFERENCES price_lists(id)`
- `is_default INTEGER NOT NULL DEFAULT 0`
- `is_active INTEGER NOT NULL DEFAULT 1`
- `created_at TEXT NOT NULL`
- `updated_at TEXT NOT NULL`

Regla de integridad: garantizar mediante lógica transaccional que solo una lista activa sea predeterminada.

#### `price_list_items`
- `id TEXT PRIMARY KEY`
- `price_list_id TEXT NOT NULL REFERENCES price_lists(id)`
- `material_id TEXT NOT NULL REFERENCES materials(id)`
- `price_per_kg_cents INTEGER NOT NULL`
- `created_at TEXT NOT NULL`
- `updated_at TEXT NOT NULL`
- Restricción única: `(price_list_id, material_id)`.

### 7.3 Compras

#### `purchase_tickets`
- `id TEXT PRIMARY KEY`
- `folio TEXT NOT NULL UNIQUE`
- `seller_id TEXT NULL REFERENCES sellers(id)` *(opcional; puede ser `NULL` para compras de mostrador sin vendedor catalogado)*
- `seller_name TEXT NULL` *(nombre libre de proveedor/vendedor o fotografía histórica del nombre del vendedor seleccionado)*
- `price_list_id TEXT NULL REFERENCES price_lists(id)`
- `purchase_date TEXT NOT NULL`
- `subtotal_cents INTEGER NOT NULL`
- `total_payable_cents INTEGER NOT NULL`
- `total_paid_cents INTEGER NOT NULL DEFAULT 0` *(importe efectivamente pagado en mostrador; por defecto igual a `total_payable_cents`, editable sin generar crédito)*
- `total_gross_weight_grams INTEGER NOT NULL DEFAULT 0`
- `total_shrinkage_weight_grams INTEGER NOT NULL DEFAULT 0`
- `total_net_weight_grams INTEGER NOT NULL DEFAULT 0`
- `payment_method TEXT NOT NULL CHECK (payment_method IN ('CASH','SPEI_TRANSFER'))`
- `payment_reference TEXT NULL`
- `status TEXT NOT NULL CHECK (status IN ('DRAFT','PAID','CANCELLED'))`
- `notes TEXT NULL`
- `created_at TEXT NOT NULL`
- `paid_at TEXT NULL`
- `cancelled_at TEXT NULL`

No incluir `rounding_adjustment_amount`, `CREDIT` ni `CREDIT_PENDING`.

#### `purchase_ticket_items`
- `id TEXT PRIMARY KEY`
- `purchase_ticket_id TEXT NOT NULL REFERENCES purchase_tickets(id)`
- `material_id TEXT NOT NULL REFERENCES materials(id)`
- `material_code TEXT NULL` *(fotografía histórica del código del material)*
- `material_name TEXT NOT NULL DEFAULT ''` *(fotografía histórica del nombre del material)*
- `classification_id TEXT NULL` *(fotografía histórica de la clasificación para filtros rápidos en historial)*
- `classification_name TEXT NULL` *(fotografía histórica del nombre de clasificación)*
- `quality_label TEXT NULL` *(fotografía histórica de calidad/grado del material)*
- `gross_weight_grams INTEGER NOT NULL`
- `tare_weight_grams INTEGER NOT NULL DEFAULT 0`
- `shrinkage_type TEXT NOT NULL CHECK (shrinkage_type IN ('PERCENT','FIXED'))`
- `shrinkage_pct_basis_points INTEGER NULL`
- `shrinkage_weight_grams INTEGER NOT NULL DEFAULT 0`
- `net_weight_grams INTEGER NOT NULL`
- `price_per_kg_cents INTEGER NOT NULL`
- `line_total_cents INTEGER NOT NULL`
- `quality_notes TEXT NULL`
- `created_at TEXT NOT NULL`

Guardar el precio, los datos de merma y la fotografía histórica de material/clasificación/calidad utilizados al momento de la compra.

### 7.4 Inventario

#### `inventory_movements`
- `id TEXT PRIMARY KEY`
- `material_id TEXT NOT NULL REFERENCES materials(id)`
- `movement_type TEXT NOT NULL CHECK (movement_type IN ('PURCHASE_IN','DELIVERY_OUT','ADJUSTMENT_IN','ADJUSTMENT_OUT','CANCELLATION_IN','CANCELLATION_OUT'))`
- `quantity_grams INTEGER NOT NULL CHECK (quantity_grams > 0)`
- `reference_type TEXT NOT NULL`
- `reference_id TEXT NOT NULL`
- `notes TEXT NULL`
- `created_at TEXT NOT NULL`

La existencia se calcula mediante consulta agregada. `PURCHASE_IN`, `ADJUSTMENT_IN` y `CANCELLATION_IN` suman; los tipos `*_OUT` restan. La regla `warning` significa que el resultado puede ser negativo.

### 7.5 Caja y cortes

#### `cash_register`
- `id TEXT PRIMARY KEY`
- `opening_balance_cents INTEGER NOT NULL`
- `opened_at TEXT NOT NULL`
- `is_open INTEGER NOT NULL DEFAULT 1`
- `closed_at TEXT NULL`
- `created_at TEXT NOT NULL`

Solo se mantiene una caja lógica en el MVP. El saldo corriente se deriva de los movimientos, no de modificaciones manuales del saldo.

#### `cash_movement_categories`
- `id TEXT PRIMARY KEY`
- `name TEXT NOT NULL`
- `direction TEXT NOT NULL CHECK (direction IN ('INFLOW','OUTFLOW'))`
- `is_active INTEGER NOT NULL DEFAULT 1`

#### `cash_movements`
- `id TEXT PRIMARY KEY`
- `cash_register_id TEXT NOT NULL REFERENCES cash_register(id)`
- `category_id TEXT NULL REFERENCES cash_movement_categories(id)`
- `direction TEXT NOT NULL CHECK (direction IN ('INFLOW','OUTFLOW'))`
- `amount_cents INTEGER NOT NULL CHECK (amount_cents > 0)`
- `payment_method TEXT NULL CHECK (payment_method IS NULL OR payment_method IN ('CASH','SPEI_TRANSFER'))`
- `reference_type TEXT NULL`
- `reference_id TEXT NULL`
- `description TEXT NOT NULL`
- `movement_at TEXT NOT NULL`
- `created_at TEXT NOT NULL`

Cada compra pagada genera un movimiento `OUTFLOW` vinculado al ticket. Evitar generar un segundo egreso manual para la misma compra.

#### `cash_cuts`
- `id TEXT PRIMARY KEY`
- `folio TEXT NOT NULL UNIQUE`
- `cash_register_id TEXT NOT NULL REFERENCES cash_register(id)`
- `cut_date TEXT NOT NULL`
- `opening_balance_cents INTEGER NOT NULL`
- `total_inflows_cents INTEGER NOT NULL`
- `total_outflows_cents INTEGER NOT NULL`
- `expected_balance_cents INTEGER NOT NULL`
- `counted_cash_cents INTEGER NULL`
- `difference_cents INTEGER NULL`
- `notes TEXT NULL`
- `created_at TEXT NOT NULL`

### 7.6 Entregas

#### `delivery_cutoffs`
- `id TEXT PRIMARY KEY`
- `folio TEXT NOT NULL UNIQUE`
- `buyer_id TEXT NULL REFERENCES buyers(id)`
- `destination_name TEXT NOT NULL`
- `delivery_date TEXT NOT NULL`
- `status TEXT NOT NULL CHECK (status IN ('DRAFT','CONFIRMED','CANCELLED'))`
- `notes TEXT NULL`
- `created_at TEXT NOT NULL`
- `confirmed_at TEXT NULL`

#### `delivery_packages`
- `id TEXT PRIMARY KEY`
- `delivery_cutoff_id TEXT NOT NULL REFERENCES delivery_cutoffs(id)`
- `material_id TEXT NOT NULL REFERENCES materials(id)`
- `package_type TEXT NOT NULL CHECK (package_type IN ('SACK','BALE','DRUM','CUBE'))`
- `package_count INTEGER NOT NULL DEFAULT 1`
- `net_weight_grams INTEGER NOT NULL`
- `shrinkage_pct_basis_points INTEGER NOT NULL DEFAULT 0`
- `sale_price_per_kg_cents INTEGER NOT NULL DEFAULT 0` *(fotografía histórica del precio de venta aplicado al paquete en centavos/kg)*
- `notes TEXT NULL`
- `created_at TEXT NOT NULL`

Al confirmar la entrega, cada paquete genera un movimiento `DELIVERY_OUT`. La salida se realiza dentro de una transacción.

### 7.7 Respaldo

#### `backup_history` (opcional)
- `id TEXT PRIMARY KEY`
- `file_name TEXT NOT NULL`
- `created_at TEXT NOT NULL`
- `file_size_bytes INTEGER NULL`
- `status TEXT NOT NULL CHECK (status IN ('SUCCESS','FAILED'))`
- `notes TEXT NULL`

### 7.8 Exportación de reportes locales

#### `report_exports` (opcional recomendada)
- `id TEXT PRIMARY KEY`
- `format TEXT NOT NULL CHECK (format IN ('PDF','XLSX'))`
- `period_type TEXT NOT NULL CHECK (period_type IN ('DAY','WEEK','MONTH','RANGE'))`
- `start_date TEXT NULL`
- `end_date TEXT NULL`
- `classification_filter TEXT NULL`
- `material_filter TEXT NULL`
- `include_financial_summary INTEGER NOT NULL DEFAULT 1`
- `include_seller_and_rate_detail INTEGER NOT NULL DEFAULT 1`
- `record_count INTEGER NOT NULL DEFAULT 0`
- `total_spent_cents INTEGER NOT NULL DEFAULT 0`
- `file_name TEXT NOT NULL`
- `file_path TEXT NOT NULL`
- `shared_via TEXT NULL CHECK (shared_via IS NULL OR shared_via IN ('DOWNLOAD','WHATSAPP','EMAIL'))`
- `created_at TEXT NOT NULL`

## 8. Relaciones principales

- `material_classifications` 1:N `materials`.
- `materials` 1:N `price_list_items`.
- `price_lists` 1:N `price_list_items`.
- `sellers` 1:N `purchase_tickets`.
- `purchase_tickets` 1:N `purchase_ticket_items`.
- `purchase_tickets` 1:N `inventory_movements` mediante referencia polimórfica.
- `purchase_tickets` 1:N `cash_movements` mediante referencia polimórfica.
- `materials` 1:N `inventory_movements`.
- `cash_register` 1:N `cash_movements`.
- `cash_register` 1:N `cash_cuts`.
- `buyers` 1:N `delivery_cutoffs`.
- `delivery_cutoffs` 1:N `delivery_packages`.
- `delivery_packages` generan movimientos de inventario por referencia.

## 9. Arquitectura técnica

### 9.1 Stack
No se requiere backend, API, PostgreSQL, Supabase, autenticación ni sincronización para el MVP.

### 9.2 Organización sugerida del proyecto
Separar la interfaz, lógica de negocio y acceso a datos. La lógica de cálculos no debe residir directamente en widgets.

### 9.3 Precisión y almacenamiento
Para evitar errores de punto flotante:
- Dinero: almacenar en centavos como `INTEGER`.
- Peso: almacenar en gramos como `INTEGER`.
- Porcentajes: almacenar en puntos base (`1% = 100` puntos base) o definir una escala entera consistente.
- Fechas: ISO-8601 en UTC o con offset explícito; presentar fecha/hora local en UI.
- No usar `double` como fuente de verdad para importes monetarios.

Conversión:
- `kg = grams / 1000`
- `MXN = cents / 100`

### 9.4 Transacciones
Confirmar compra en una transacción Drift:
1. Validar ticket y detalles.
2. Insertar ticket en estado `PAID` y sus detalles.
3. Insertar movimiento de egreso en caja.
4. Insertar entradas de inventario por material.
5. Confirmar la transacción.

### 9.5 Folios
Generar folios legibles para:
- Compras: `CMP-YYYYMMDD-####`
- Entregas: `ENT-YYYYMMDD-####`
- Cortes de caja: `CAJ-YYYYMMDD-####`
- Listas de precios: `LST-####`

## 10. Pantallas del MVP

1. Inicio / resumen: caja actual, compras del día, inventario resumido y accesos rápidos.
2. Catálogos: materiales, clasificaciones, vendedores y compradores.
3. Materiales: alta, edición, clasificación y merma predeterminada.
4. Listas de precios: listado, crear, clonar, editar y definir predeterminada.
5. **Registrar Compra de Material (Carrito Multi-Ítem)** + **Modal Seleccionar Material del Catálogo (`01-01`)**: selección múltiple de materiales con buscador por nombre/código y chips de clasificación, selector de lista de precios, captura de peso bruto y merma por ítem, fecha de compra, resumen de peso neto aprovechable y total a pagar, campo editable `Total Pagado ($)`, proveedor/vendedor opcional y notas sobre suciedad.
6. **Registro de Compras / Historial Homologado (`02`)** + **Modal Exportar Historial PDF/Excel (`02-01`)**: tarjeta KPI del período (Total gastado, Material neto, Merma y %), filtros por `Día`/`Semana`/`Mensual`/`Rango` (con fecha inicio/fin y `Limpiar`/`Aplicar`), chips de categoría y material, listado de compras con cancelación lógica y modal de exportación PDF/Excel (`.xlsx`) con descarga local y compartición nativa (WhatsApp / Correo).
7. Inventario: existencia por material, movimientos y saldos negativos destacados.
8. Nueva entrega: destino, paquetes, material, empaque y peso.
9. Cortes de entrega: historial y manifiesto imprimible.
10. Caja: saldo inicial, ingresos, gastos, movimientos y saldo esperado.
11. Corte de caja: resumen del día, captura de efectivo contado y diferencia.
12. Reportes: compras por periodo/material/vendedor, inventario y caja.
13. Configuración y respaldo: exportar/restaurar manualmente y datos básicos de la aplicación.

---
**Fin del documento — MatApp MVP v1.0**
