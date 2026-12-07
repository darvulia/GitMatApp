# MatApp — Especificación funcional y técnica del MVP
**Versión:** 1.0  
**Fecha:** 5 de diciembre de 2026  
**Estado:** Alcance base acordado para implementación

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
- Alta, edición y consulta de materiales.
- Clasificaciones de materiales.
- Catálogo de compradores (clientes a quienes se entrega material).
- Catálogo de vendedores (personas o negocios que venden material).
- Listas de precios, clonación de listas y selección de lista predeterminada.
- Registro de compras mediante tickets o boletas de entrada.
- Captura de peso bruto, tara, merma porcentual o en kilogramos, peso neto y precio por kilogramo.
- Pago inmediato de compras por efectivo o transferencia.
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
- Notificaciones push, WhatsApp o correo.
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

### 6.2 Redondeo: `none`

- No aplicar redondeo a múltiplos de $0.50, $1.00 ni otro importe.
- No generar ajuste de redondeo.
- El total se calcula con precisión monetaria de dos decimales.
- El mismo total debe aparecer en ticket, pago y movimiento de caja.
- No debe existir una columna `rounding_adjustment_amount` en el modelo del MVP.

Ejemplo: `95.06 kg × $150.00/kg = $14,259.00`. Se registra y paga exactamente `$14,259.00`.

### 6.3 Pago inmediato: `immediate`

- Una compra no puede confirmarse sin seleccionar el método de pago.
- Métodos permitidos: `CASH` y `SPEI_TRANSFER`.
- No se permite `CREDIT`, saldo pendiente ni pago diferido.
- Al confirmar la compra, el ticket queda en estado `PAID`.
- Se registra `paid_at` y un egreso de caja vinculado al ticket.
- El movimiento de caja conserva el método de pago y la referencia de transferencia cuando aplique.
- La compra pagada genera simultáneamente la entrada de inventario.
- Si falla cualquiera de los registros relacionados, la transacción completa se revierte.

Estados del ticket:
- `DRAFT`: captura no confirmada.
- `PAID`: compra confirmada y pagada.
- `CANCELLED`: compra cancelada mediante operación de reversión.

No se debe borrar físicamente una compra pagada. La cancelación genera movimientos inversos de caja e inventario y conserva el historial.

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
- Cada paquete identifica material, clasificación/calidad, tipo de empaque, cantidad de empaques y peso neto.
- Tipos de empaque iniciales: costal, atado/paca, tambor y cubo.
- Los paquetes se consideran limpios y con 0% de merma para la entrega, de acuerdo con la regla operativa definida.
- El destino se captura como texto libre; no se requiere catálogo de fundiciones en el MVP.
- El manifiesto se genera en PDF o formato imprimible y no incluye QR.
- Al confirmar el corte se registran salidas de inventario por material.
- Si la salida deja inventario negativo, mostrar advertencia y permitir continuar.
- No se incluye pesaje camionero certificado ni integración con hardware.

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
- `default_shrinkage_pct REAL NOT NULL DEFAULT 0`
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
- `seller_id TEXT NOT NULL REFERENCES sellers(id)`
- `price_list_id TEXT NULL REFERENCES price_lists(id)`
- `purchase_date TEXT NOT NULL`
- `subtotal_cents INTEGER NOT NULL`
- `total_payable_cents INTEGER NOT NULL`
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

Guardar el precio y los datos de merma utilizados al momento de la compra como datos históricos.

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
5. Nueva compra: vendedor, lista de precios, detalles de pesaje, merma, importe y método de pago.
6. Detalle de compra: ticket, estado y datos de pago.
7. Inventario: existencia por material, movimientos y saldos negativos destacados.
8. Nueva entrega: destino, paquetes, material, empaque y peso.
9. Cortes de entrega: historial y manifiesto imprimible.
10. Caja: saldo inicial, ingresos, gastos, movimientos y saldo esperado.
11. Corte de caja: resumen del día, captura de efectivo contado y diferencia.
12. Reportes: compras por periodo/material/vendedor, inventario y caja.
13. Configuración y respaldo: exportar/restaurar manualmente y datos básicos de la aplicación.

---
**Fin del documento — MatApp MVP v1.0**
