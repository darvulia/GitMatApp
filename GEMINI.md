# MatApp — Workspace Rules & Project Guidelines (MVP v1.0)

MatApp (`com.purchmat.matapp`) es una aplicación móvil **100% Offline-First** para un único dispositivo, desarrollada en **Flutter** bajo **Clean Architecture** y **Riverpod**, diseñada para controlar la compra de materiales reciclables (**Acero, Bronce, Cobre, Aluminio**, entre otros), su inventario, listas de precios, movimientos de caja única y cortes de entrega consolidados a fundición.

La especificación completa de referencia reside en `docs/mvp-v1-spec.md`. Toda la interfaz de usuario y experiencia (UI/UX) está basada estrictamente en el diseño del proyecto de **Google Stitch ID `6865743278819428915`** (*Flutter UI App Design — Kinetic Amber Delivery / Mobile App UI*).

---

## 1. Decisiones Innegociables del MVP v1.0

| Parámetro | Decisión | Regla Obligatoria |
|---|---|---|
| **Redondeo de efectivo** | `none` | **NO redondear** a múltiplos de \$0.50 ni \$1.00. Conservar importe exacto a 2 decimales (sin columna `rounding_adjustment_amount`). |
| **Pago de compras** | `immediate` | Toda compra confirmada queda pagada (`PAID`) en el mismo flujo mediante `CASH` o `SPEI_TRANSFER`. **Prohibido** crédito o pagos pendientes. |
| **Inventario insuficiente** | `warning` | Mostrar advertencia con existencia actual, cantidad solicitada y saldo resultante; **permitir continuar** y aceptar existencias negativas. |
| **Respaldo** | `manual` | El usuario inicia, exporta y restaura el respaldo manualmente desde Configuración (cero respaldos automáticos o en la nube). |

### Límites Explícitos Fuera del MVP
- **NO incluir**: Login/usuarios/roles, multiempresa/sucursales, múltiples cajas o turnos, terminales POS, integración Bluetooth/serial con básculas o impresoras, backend/API/sincronización nube, códigos QR en manifiestos ni compras a crédito.

---

## 2. Reglas Críticas de Arquitectura 100% Offline y Precisión de Datos

1. **Cero Dependencia de Red**:
   - **PROHIBIDO** utilizar `Image.network`, `NetworkImage`, `http`, `dio`, Supabase, Firebase o llamadas a APIs externas en tiempo de ejecución.
   - **PROHIBIDO** cargar fuentes tipográficas por red en tiempo de ejecución (`GoogleFonts` con `allowRuntimeFetching = true`). Toda fuente o ícono debe ser local (`assets/` o vectores nativos).
2. **Persistencia Local y Precisión Entera (Cero Punto Flotante en BD)**:
   - Base de datos local **SQLite** administrada con **Drift** (`lib/database/app_database.dart`), con `PRAGMA foreign_keys = ON`.
   - **Dinero**: Almacenar siempre en **centavos** como `INTEGER` (`*_cents`). `MXN = cents / 100`. Prohibido usar `double` como fuente de verdad monetaria.
   - **Peso**: Almacenar siempre en **gramos** como `INTEGER` (`*_grams`). `kg = grams / 1000`.
   - **Porcentajes**: Almacenar en **puntos base** como `INTEGER` (`1% = 100` basis points, `*_basis_points`) o escala entera consistente.
   - **Identificadores y Folios**: Llaves primarias `TEXT` (UUID) en `snake_case` + folios legibles transaccionales (`CMP-YYYYMMDD-####`, `ENT-YYYYMMDD-####`, `CAJ-YYYYMMDD-####`, `LST-####`).
   - **Fechas**: ISO-8601 en texto (`TEXT`) y presentación en hora local.
3. **Auditoría e Inmutabilidad Transaccional**:
   - **PROHIBIDO el borrado físico** de compras confirmadas (`PAID`), movimientos de caja, movimientos de inventario o cortes confirmados. Usar estados (`DRAFT`, `PAID`, `CANCELLED` / `CONFIRMED`) y movimientos inversos de reversión (`CANCELLATION_IN`, `CANCELLATION_OUT`).
   - **Transacción Atómica de Compra**: Confirmar compra debe guardar en **una sola transacción Drift**: (1) Ticket `PAID` y sus detalles, (2) Egreso `OUTFLOW` en caja única, y (3) Entradas `PURCHASE_IN` en inventario. Si algo falla, se revierte todo.
4. **Formateo Seguro sin Dependencia de Locales Remotos**:
   - **PROHIBIDO** usar `DateFormat(..., 'es_MX')` o `NumberFormat(..., 'es_MX')` sin inicialización síncrona garantizada. Utiliza siempre los formateadores nativos puros en `lib/core/utils/date_formatter.dart` y `lib/core/utils/number_formatter.dart`.

---

## 3. Reglas de Dominio y Negocio (MVP v1.0)

1. **Catálogos y Listas de Precios**:
   - Catálogos de Clasificaciones (`material_classifications`), Materiales (`materials`), Vendedores (`sellers`) y Compradores (`buyers`) con borrado lógico (`is_active`).
   - Listas de precios (`price_lists` y `price_list_items`) con soporte de clonación e integridad transaccional para garantizar **una sola lista activa predeterminada** (`is_default = 1`).
   - Fotografía histórica: El detalle del ticket copia el precio aplicado y la merma del momento; cambios futuros en listas o catálogos no alteran tickets pasados.
2. **Fórmulas Invariantes de Pesaje, Tara y Merma**:
   - $\text{peso\_con\_tara} = \text{peso\_bruto} - \text{tara}$
   - Merma porcentual (`PERCENT`): $\text{merma\_kg} = \frac{\text{peso\_con\_tara} \times \text{merma\_pct}}{100}$
   - Merma fija (`FIXED`): $\text{merma\_kg} = \text{merma\_kg\_capturada}$
   - $\text{peso\_neto} = \text{peso\_con\_tara} - \text{merma\_kg}$
   - $\text{importe\_detalle} = \text{peso\_neto} \times \text{precio\_por\_kg}$ (a 2 decimales exactos, redondeo comercial `none`)
   - $\text{total\_compra} = \sum \text{importe\_detalle}$
3. **Validaciones Estrictas**:
   - Peso bruto, tara, merma y precio $\ge 0$ (en compras confirmadas, peso bruto $> 0$ y precio $> 0$).
   - $\text{tara} \le \text{peso\_bruto}$ y $\text{merma} \le \text{peso\_con\_tara}$ ($\text{peso\_neto} \ge 0$).
   - Movimientos monetarios de caja siempre con importe $> 0$ (`amount_cents > 0`).
4. **Caja Única y Cortes**:
   - Una sola caja lógica (`cash_register`): $\text{saldo\_esperado} = \text{saldo\_inicial} + \text{ingresos} - \text{egresos}$ y $\text{diferencia} = \text{efectivo\_contado} - \text{saldo\_esperado}$. Corte manual diario (sin cierre automático a medianoche).
5. **Inventario y Cortes de Entrega a Fundición**:
   - $\text{existencia} = \text{entradas} - \text{salidas} + \text{ajustes\_netos}$.
   - Cortes de entrega (`delivery_cutoffs`) con paquetes (`SACK` costal, `BALE` atado/paca, `DRUM` tambor, `CUBE` cubo) limpios (`0%` merma), destino como texto libre, manifiesto PDF/imprimible **sin QR**, y descuento transaccional `DELIVERY_OUT` con advertencia no bloqueante si deja existencia negativa.

---

## 4. Reglas de Diseño UI/UX — Google Stitch Project `6865743278819428915`

El lenguaje visual sigue el sistema **"Kinetic Amber"** del proyecto `6865743278819428915`: autoridad cálida, contraste táctil para lectura en exteriores y jerarquía limpia.

- **Paleta Oficial (`AppColors`)**: Primary Amber `#F4B23E`, Amber Light `#FEF1D8` / `#FEF3C7`, Amber Deep `#D69121` / `#7F5600`, Navy Hero `#1D2B4F`, Deep Navy Ink `#141E38`, Cream Background `#FBF9F5`, Warm Input `#FFFBF3` (borde `#FDE68A`), Pure Card `#FFFFFF` (borde `#EFE9DC`), Muted Text `#6E7787`, Éxito `#059669`, Alerta/Merma/Saldo Negativo `#D97706` / `#BA1A1A`.
- **Geometría**: Tarjetas principales `BorderRadius.circular(24.0)` con sombra suave `Color(0x0F1D2B4F)`; Campos cálidos `BorderRadius.circular(16.0)`; Botones CTA `#1D2B4F` de ancho completo con acento `#F4B23E`.
- **Barra de Navegación Inferior Flotante Obligatoria (`FloatingAmberBottomNav`)**:
  - **NUNCA** usar una barra pegada a los bordes laterales o inferiores de la pantalla. En **todas las pantallas principales** que incluyan navegación inferior debe usarse la **cápsula flotante redondeada en las 4 esquinas** (`BorderRadius.circular(30.0)`), separada de los bordes con `padding: EdgeInsets.fromLTRB(18, 0, 18, 12)` dentro de `SafeArea(top: false)`, fondo `#F4B23E`, borde `#FCD34D` y resplandor cálido.
  - **Estructura fija de 5 elementos**: `Inicio` (`home`), `Admin` (`dashboard` mosaico de 4 bloques asimétricos: relleno cuando activo, contorno cuando inactivo), **FAB Central Elevado `+`** (`54x54`, `top: -14`, círculo `#141E38` con borde `2.5px solid #F4B23E` e ícono `+` en `#F4B23E`), `Precios` (`sell`) y `Balance` (`account_balance_wallet`).
  - **Estado Activo**: Ícono relleno en `#141E38`, etiqueta en negrita (`w800`) y **punto circular sólido `#141E38` (`5.5x5.5`)** justo debajo del texto. Estado inactivo con ícono de contorno (`outlined`), peso `w600` y sin punto inferior.
  - Toda pantalla con scroll debe usar `Scaffold(extendBody: true)` y `padding` inferior mínimo de `120px` para que el contenido fluya detrás de la cápsula flotante sin quedar oculto.
- **Responsividad Anti-Overflow**: Usar `Expanded`/`Flexible`, `TextOverflow.ellipsis` y `FittedBox` en filas horizontales (`Row`) para soportar escalado de fuente del sistema sin `RenderFlex overflowed`.

---

## 5. Estructura Modular y Customizations
- **Especificación Técnica MVP**: `docs/mvp-v1-spec.md`
- **Rules detalladas**: `.agents/rules/`
- **Skills especializados**: `.agents/skills/`
- **Workflows operativos**: `.agents/workflows/`
- Cuando realices cambios en UI, activa el skill `stitch-ui-ux-sync`.
- Cuando modifiques base de datos, tablas, migraciones o respaldos, activa el skill `offline-drift-persistence`.
- Cuando modifiques cálculos o lógica de compra, merma, listas de precios, inventario, entregas o caja, activa el skill `metal-purchase-domain`.
- Antes de dar por terminada una tarea visual o funcional, ejecuta la validación del skill `flutter-ux-verification`.

---

## 6. Control de Versiones en Git y GitHub (Gestión Exclusivamente Manual)
- **PROHIBIDO** ejecutar automáticamente `git commit` o `git push` al terminar tareas, skills o workflows.
- Todo control de versiones y publicación de cambios a GitHub (`https://github.com/darvulia/GitMatApp.git`) es realizado de forma **estrictamente manual** por el usuario.
- El agente únicamente puede informar de los archivos modificados o sugerir comandos si el usuario lo solicita explícitamente. Consultar regla `.agents/rules/04-git-version-control.md`.
