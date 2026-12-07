# Regla 02: Sistema de Diseño UI/UX — Google Stitch Project `6865743278819428915`

Toda pantalla, diálogo, tarjeta, formulario o componente de **MatApp** debe seguir fielmente el diseño y la experiencia de usuario del proyecto de Google Stitch **`6865743278819428915`** (*Design System: `Kinetic Amber`*).

---

## 1. Tokens de Color (`AppColors`)

| Token | Hex | Color Flutter | Uso Principal |
|---|---|---|---|
| `brandYellow` / `primaryAmber` | `#F4B23E` | `Color(0xFFF4B23E)` | Cápsula inferior flotante, CTA nueva compra, bordes de avatar, indicadores primarios |
| `brandYellowLight` | `#FEF1D8` | `Color(0xFFFEF1D8)` | Fondos suaves de chips y contenedores (`amber-100`: `Color(0xFFFEF3C7)`) |
| `brandYellowDeep` | `#D69121` | `Color(0xFFD69121)` | Íconos sobre fondos ámbar claros, badges y enlaces de acción |
| `brandDark` / `navyHero` | `#1D2B4F` | `Color(0xFF1D2B4F)` | Tarjeta de Caja Única, tarjeta de Lote de Salida y botones CTA |
| `brandDarkSurface` / `navyInk` | `#141E38` | `Color(0xFF141E38)` | Títulos, texto primario, FAB central `+` e íconos activos en la barra inferior |
| `scaffoldBackground` / `cream` | `#FBF9F5` | `Color(0xFFFBF9F5)` | Fondo base de `Scaffold` y `TopBar` (cálido, legible bajo luz solar) |
| `surfaceWarm` | `#FFFBF3` | `Color(0xFFFFFBF3)` | Fondo de inputs de formulario y sub-tarjetas de metadatos |
| `surfacePure` / `creamCard` | `#FFFFFF` | `Color(0xFFFFFFFF)` | Superficie de tarjetas elevadas (`OrderCard`, `FormCard`, `SummaryCard`) |
| `brandMuted` | `#6E7787` | `Color(0xFF6E7787)` | Micro-etiquetas (`UPPERCASE`), subtítulos y timestamps |
| `borderWarm` | `#EFE9DC` | `Color(0xFFEFE9DC)` | Borde exterior de tarjetas blancas y divisor de cabecera (`1px`) |
| `borderAmberInput` | `#FDE68A` | `Color(0xFFFDE68A)` | Borde de campos de entrada cálidos (`1px`) |
| `borderNavAmber` | `#FCD34D` | `Color(0xFFFCD34D)` | Borde sutil de la cápsula de navegación inferior flotante |

---

## 2. Sombras y Elevación Físicas (`AppShadows`)

Evita sombras grises genéricas de Material (`elevation: 4`). Utiliza exclusivamente:

1. **Sombra de Tarjeta Clara (`soft`)**: `BoxShadow(color: Color(0x0F1D2B4F), blurRadius: 20, offset: Offset(0, 4), spreadRadius: -2)`
2. **Sombra de Tarjeta Marina (`cardDark`)**: `BoxShadow(color: Color(0x59141E38), blurRadius: 30, offset: Offset(0, 12), spreadRadius: -8)`
3. **Resplandor de Cápsula Flotante (`nav`)**: `BoxShadow(color: Color(0x47F4B23E), blurRadius: 24, offset: Offset(0, 4), spreadRadius: 1)`

---

## 3. Barra de Navegación Inferior Flotante Estándar (`FloatingAmberBottomNav`)

Esta regla es **estrictamente obligatoria** para **todas las pantallas principales** que se generen o actualicen en la aplicación:

1. **Geometría de Cápsula Flotante (Prohibido anclar a los bordes)**:
   - **NUNCA** renderizar una barra pegada al borde inferior ni de lado a lado con esquinas inferiores rectas.
   - Debe ser una **cápsula flotante redondeada en las 4 esquinas** (`BorderRadius.circular(30)`), con margen exterior `EdgeInsets.fromLTRB(18, 0, 18, 12)` dentro de `SafeArea(top: false)`, fondo `#F4B23E`, borde `1px solid #FCD34D` y resplandor cálido alrededor, permitiendo ver el contenido de las tarjetas fluir por detrás (`Scaffold(extendBody: true)`).
2. **Distribución Exacta de los 5 Elementos**:
   - **Tab 1 — `Inicio`**: `Icons.home_rounded` (activo) / `Icons.home_outlined` (inactivo).
   - **Tab 2 — `Admin`**: `Icons.dashboard_rounded` (mosaico de 4 bloques asimétricos relleno cuando activo) / `Icons.dashboard_outlined` (contorno cuando inactivo).
   - **Centro — Botón Flotante `+` (`FAB`)**: Círculo de `54x54` sobresaliendo en la parte superior de la cápsula (`Positioned(top: -14)`), fondo `#141E38`, borde `2.5px solid #F4B23E`, sombra profunda e ícono `+` (`30px`) en `#F4B23E`. Abre siempre el flujo de **Nueva Compra**.
   - **Tab 3 — `Precios`**: `Icons.sell_rounded` (activo) / `Icons.sell_outlined` (inactivo).
   - **Tab 4 — `Balance`**: `Icons.account_balance_wallet_rounded` (activo) / `Icons.account_balance_wallet_outlined` (inactivo).
3. **Indicador de Pestaña Activa vs. Inactiva**:
   - **Pestaña Activa**: Ícono sólido/relleno en `#141E38`, texto en `FontWeight.w800` (`#141E38`) y **punto circular sólido de `5.5x5.5` en `#141E38` debajo de la etiqueta**.
   - **Pestañas Inactivas**: Ícono delineado (`outlined`) en `#141E38` al `72%` de opacidad, texto en `FontWeight.w600` y **sin punto inferior**.
4. **Reutilización Única**: Todas las pantallas principales deben compartir el componente `lib/core/widgets/floating_nav_bar.dart` (`FloatingAmberBottomNav`) sin reimplementar barras distintas por pantalla, dejando `padding` inferior mínimo de `120px` en su `SingleChildScrollView` / `ListView`.

---

## 4. Cobertura Visual de las 13 Pantallas del MVP v1.0

Toda pantalla del MVP debe construirse con los componentes **Kinetic Amber**:

1. **Inicio / Resumen (`Dashboard`)**: Encabezado fijo `#FBF9F5`, tarjeta Navy de **Caja Única**, tarjeta CTA Ámbar de **Nueva Compra**, KPIs del periodo, tarjeta Navy de **Corte de Entrega / Acopio**, desglose por materiales y últimos tickets.
2. **Catálogos y Administración (`Admin` $\rightarrow$ `Clasificaciones`, `Materiales`, `Vendedores`, `Compradores`, `Inventario`, `Entregas`, `Respaldo`)**: Tarjetas blancas `rounded-3xl` con buscador cálido `#FFFBF3` y acceso estructurado a todos los módulos operativos.
3. **Materiales**: Alta/edición vinculada a clasificación, código opcional y merma sugerida (`default_shrinkage_pct`).
4. **Listas de Precios (`Precios`)**: Tarjetas con indicador destacado para la **única lista predeterminada** (`is_default`), clonación de listas y edición de precios por kg.
5. **Nueva Compra (Ticket Multi-Pesaje y Pago Inmediato)**: Vendedor, Lista de Precios, multi-pesaje con tara y merma (`%` o `kg`), cálculo exacto a 2 decimales sin redondeo comercial y pago inmediato (`CASH` / `SPEI_TRANSFER`).
6. **Detalle de Compra**: Ticket `CMP-YYYYMMDD-####`, estado (`PAID` / `CANCELLED`), fotografía histórica y reversión.
7. **Inventario**: Existencias por material destacando saldos negativos permitidos, historial y ajustes.
8. **Nueva Entrega a Fundición**: Destino libre, paquetes (`Costal`, `Atado/Paca`, `Tambor`, `Cubo`) con `0%` merma y diálogo `warning` no bloqueante si deja inventario negativo.
9. **Cortes de Entrega**: Historial `ENT-YYYYMMDD-####` y manifiesto PDF/imprimible limpio **sin código QR**.
10. **Caja Única (`Balance`)**: Saldo inicial, ingresos, gastos categorizados (`> $0.00`) y saldo esperado.
11. **Corte de Caja**: Resumen diario `CAJ-YYYYMMDD-####`, captura de efectivo contado y diferencia de arqueo.
12. **Reportes**: Filtros por periodo, vendedor, material/clasificación, merma, inventario, entregas y caja.
13. **Configuración y Respaldo Manual**: Fecha/hora/ruta del último respaldo exitoso, crear respaldo manual y restaurar con validación.

---

## 5. Directrices UX y Prevención de Overflow en Dispositivos Reales
1. **Legibilidad en Exteriores**: Alto contraste (`#141E38` sobre `#FBF9F5` / `#FFFFFF` / `#F4B23E`). Áreas táctiles mínimas de `44x44` dp.
2. **Diseño Anti-Overflow Obligatorio**:
   - Todo texto variable o título dentro de un `Row` debe estar envuelto en `Expanded` o `Flexible` con `maxLines: 1` y `overflow: TextOverflow.ellipsis`.
   - Los importes monetarios y pesos en tarjetas KPI o columnas deben protegerse con `FittedBox(fit: BoxFit.scaleDown)` para soportar escalado de fuente sin disparar `RenderFlex overflowed`.
