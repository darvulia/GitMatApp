---
name: metal-purchase-domain
description: >-
  Use this skill when implementing or modifying metal purchase ticket calculations,
  tare and shrinkage (merma porcentual o fija) deductions, price list cloning/defaults,
  immediate payment rules, single cash register cuts, inventory negative-balance warnings,
  or foundry delivery cutoffs in MatApp MVP v1.0.
---

# MatApp Business Domain Skill (MVP v1.0)

Este skill gobierna todas las reglas de negocio, fórmulas aritméticas exactas e invariantes operativas del MVP v1.0 de **MatApp** (`docs/mvp-v1-spec.md`). Ninguna regla de cálculo debe vivir directamente dentro de widgets de Flutter.

---

## 1. Decisiones Inmutables del Dominio

1. **Redondeo Comercial (`none`) y Total Pagado Editable**:
   - **PROHIBIDO** redondear automáticamente totales a múltiplos de \$0.50, \$1.00 u otros importes comerciales.
   - Prohibido agregar ajustes de redondeo (`rounding_adjustment_amount`).
   - El total calculado (`total_payable_cents`) se conserva exacto a **dos decimales** (`cents`). Por defecto `total_paid_cents = total_payable_cents`, pero puede editarse manualmente en mostrador (*"Puede diferir del total a pagar"*) sin generar crédito ni saldo pendiente; el egreso de caja registra `total_paid_cents`. Ejemplo: `95.06 kg × $150.00/kg = $14,259.00` (`1425900` centavos).
2. **Pago Inmediato (`immediate`) y Vendedor Opcional**:
   - Toda compra confirmada exige método de pago (`CASH` o `SPEI_TRANSFER`). **Prohibido** crédito (`CREDIT`) o saldo pendiente.
   - El vendedor (`seller_id` / `seller_name`) es **opcional** en mostrador.
   - Al confirmar, el ticket pasa a `PAID`, registra `paid_at`, crea un egreso `OUTFLOW` en la caja única por `total_paid_cents` y registra entradas `PURCHASE_IN` en inventario por cada ítem del carrito dentro de una sola transacción.
   - Estados válidos del ticket: `DRAFT`, `PAID`, `CANCELLED`.
   - **Prohibido borrar físicamente** compras pagadas; cancelar cambia estado a `CANCELLED` y genera movimientos inversos en caja e inventario.
3. **Inventario Insuficiente (`warning`)**:
   - Fórmula de existencia por material: `existencia_grams = entradas - salidas + ajustes_netos`.
   - Si una salida o entrega supera la existencia actual, **no se bloquea**: el dominio debe devolver una alerta informativa (`InventoryInsufficientWarning`) con existencia actual, cantidad solicitada y saldo negativo resultante, permitiendo confirmar.
4. **Precisión Entera (Cero `double` como fuente de verdad)**:
   - Pesos en **gramos** (`int`, `1 kg = 1000 g`).
   - Dinero en **centavos** (`int`, `$1.00 MXN = 100 cents`).
   - Porcentajes en **puntos base** (`int`, `1.00% = 100 bp`, `100% = 10000 bp`).

---

## 2. Fórmulas Exactas de Pesaje, Tara y Merma

Para cada renglón del ticket (`purchase_ticket_items`):

1. **Peso después de Tara**:
   $$\text{weightAfterTareGrams} = \text{grossWeightGrams} - \text{tareWeightGrams}$$
2. **Cálculo de Merma (`shrinkage_type`)**:
   - Si es `PERCENT` (`shrinkagePctBasisPoints`):
     $$\text{shrinkageWeightGrams} = \text{round}\left(\frac{\text{weightAfterTareGrams} \times \text{shrinkagePctBasisPoints}}{10000}\right)$$
   - Si es `FIXED`:
     $$\text{shrinkageWeightGrams} = \text{capturedShrinkageGrams}$$
3. **Peso Neto**:
   $$\text{netWeightGrams} = \text{weightAfterTareGrams} - \text{shrinkageWeightGrams}$$
4. **Importe del Detalle (en centavos exactos a 2 decimales)**:
   $$\text{lineTotalCents} = \text{round}\left(\frac{\text{netWeightGrams} \times \text{pricePerKgCents}}{1000}\right)$$
5. **Total del Ticket**:
   $$\text{subtotalCents} = \sum \text{lineTotalCents}, \quad \text{totalPayableCents} = \text{subtotalCents}$$

### Validaciones Obligatorias del Renglón y Ticket
- `grossWeightGrams > 0` (al confirmar), `tareWeightGrams >= 0`, `shrinkageWeightGrams >= 0`, `pricePerKgCents > 0`.
- `tareWeightGrams <= grossWeightGrams`.
- `shrinkageWeightGrams <= weightAfterTareGrams` (`netWeightGrams >= 0`).
- Todo renglón debe referenciar un `materialId` válido y guardar una **fotografía histórica** de `pricePerKgCents`, `shrinkageType`, `shrinkagePctBasisPoints` y `shrinkageWeightGrams`.

---

## 3. Reglas de Listas de Precios, Caja Única y Entregas a Fundición

### A. Listas de Precios (`price_lists`)
- Soportar creación desde cero y **clonación** (`cloned_from_id`), copiando todos los `price_list_items` hacia una nueva lista independiente.
- Garantizar que exista **como máximo una sola lista activa con `is_default = 1`**. Al marcar una nueva lista como predeterminada, desmarcar la anterior en la misma transacción.

### B. Caja Única y Corte Diario (`cash_register` & `cash_cuts`)
- Una sola caja lógica en el MVP. Todo movimiento monetario (`INFLOW` / `OUTFLOW`) debe cumplir `amountCents > 0`.
- `expectedBalanceCents = openingBalanceCents + totalInflowsCents - totalOutflowsCents`.
- `differenceCents = countedCashCents - expectedBalanceCents`.
- La diferencia de arqueo queda registrada en `cash_cuts` sin alterar retroactivamente movimientos previos. Corte 100% manual (sin corte automático a medianoche).

### C. Cortes de Entrega a Fundición (`delivery_cutoffs` & `delivery_packages`)
- Tipos de empaque válidos: `SACK` (costal), `BALE` (atado/paca), `DRUM` (tambor), `CUBE` (cubo).
- Paquetes limpios con `0%` de merma (`shrinkage_pct_basis_points = 0`) y destino en texto libre (`destination_name`).
- Cada paquete se valúa con el **precio de venta por kg** (`sale_price_per_kg_cents`, independiente del precio de compra) congelado como fotografía histórica: `estimatedSaleValueCents = round(netWeightGrams * salePricePerKgCents / 1000)` (`rounding = none`). Si un material tiene `sale_price_per_kg_cents = 0`, no se debe usar el precio de compra como fallback silencioso.
- Al pasar a `CONFIRMED`, genera movimientos `DELIVERY_OUT` por paquete y manifiesto PDF/imprimible **sin código QR**.

---

## 4. Folios Transaccionales
- Compras: `CMP-YYYYMMDD-####`
- Entregas: `ENT-YYYYMMDD-####`
- Cortes de caja: `CAJ-YYYYMMDD-####`
- Listas de precios: `LST-####`

---

## 5. Verificación Obligatoria
- Agrega o actualiza pruebas unitarias en `test/` validando cálculos en gramos/centavos, redondeo `none`, merma porcentual vs. fija, prohibición de crédito, alerta de inventario negativo y arqueo de caja.
- Ejecuta `C:\dev\flutter\bin\flutter.bat test` y confirma `All tests passed!`.
