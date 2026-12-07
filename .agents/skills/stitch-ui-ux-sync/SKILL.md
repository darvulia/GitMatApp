---
name: stitch-ui-ux-sync
description: >-
  Use this skill whenever creating, updating, or styling Flutter screens, widgets, themes,
  or UX interactions across the 13 MVP v1.0 screens of MatApp. Synchronizes and translates
  the UI/UX design from Google Stitch project 6865743278819428915 (Kinetic Amber) into
  responsive, overflow-free, 100% offline Flutter code.
---

# Stitch UI/UX Design & Translation Skill (`6865743278819428915` — MVP v1.0)

Este skill guía la creación y actualización de las **13 pantallas del MVP v1.0** de **MatApp** basándose estrictamente en el lenguaje visual de **Google Stitch Project `6865743278819428915`** (*Screens: `80b201ee89ba4a3981a886baebd77f2e` y `f5b29c8bcf4c4fda852f0ea246a74c32` — Dashboard & Inicio Rediseño / Design System `Kinetic Amber`*).

---

## 1. Cuándo Activar este Skill
- Al diseñar o modificar cualquiera de las 13 pantallas del MVP:
  1. `Inicio / Resumen` (Caja única, CTA Nueva Compra, KPIs, Acopio/Entregas, Materiales, Últimos tickets)
  2. `Catálogos` (Clasificaciones, Materiales, Vendedores, Compradores)
  3. `Materiales` (Alta/edición, clasificación y merma predeterminada)
  4. `Listas de Precios` (Listado, crear, clonar, editar y marcar única predeterminada)
  5. `Nueva Compra` (Vendedor, lista de precios, multi-pesaje con tara y merma `%` o `kg`, importe exacto a 2 decimales sin redondeo y pago inmediato `CASH` / `SPEI_TRANSFER`)
  6. `Detalle de Compra` (Ticket `CMP-...`, estado `PAID`/`CANCELLED`, fotografía histórica y reversión)
  7. `Inventario` (Existencias por material con saldos negativos destacados, historial y ajustes)
  8. `Nueva Entrega` (Destino libre, comprador opcional, paquetes `Costal`/`Paca`/`Tambor`/`Cubo` con `0%` merma y diálogo de advertencia `warning` no bloqueante si deja inventario negativo)
  9. `Cortes de Entrega` (Historial `ENT-...` y vista/exportación de manifiesto imprimible **sin QR**)
  10. `Caja Única` (Saldo inicial, ingresos, gastos con importe `> 0`, saldo esperado)
  11. `Corte de Caja` (Resumen diario `CAJ-...`, captura de efectivo contado y diferencia de arqueo)
  12. `Reportes` (Compras por periodo/vendedor/material, merma, inventario, entregas y caja)
  13. `Configuración y Respaldo` (Estado/fecha del último respaldo, exportar respaldo manual y restaurar con validación)
- Al editar `lib/core/theme/app_colors.dart`, `lib/core/theme/app_theme.dart` o widgets compartidos.

---

## 2. Procedimiento Paso a Paso

### Paso 1: Consultar Referencias Locales o Stitch MCP
1. Revisa los tokens y ejemplos base en:
   - [stitch-6865743278819428915-tokens.md](./references/stitch-6865743278819428915-tokens.md)
   - [kinetic_amber_widgets.dart](./examples/kinetic_amber_widgets.dart)
2. Si el usuario pide sincronizar una pantalla específica desde Google Stitch, consulta el servidor MCP `stitch` (`projects/6865743278819428915`).

### Paso 2: Aplicar Paleta y Geometría "Kinetic Amber"
- **Fondo del Scaffold**: `Color(0xFFFFFDF8)` (`#FFFDF8`)
- **Tarjetas Claras**: `Color(0xFFFFFFFF)`, `BorderRadius.circular(24)`, borde `1px solid Color(0xFFFEF3C7)`, sombra `AppShadows.soft`.
- **Tarjetas Marinas Destacadas (Caja Única / Lote de Entrega)**: Degradado `#1D2B4F` $\rightarrow$ `#172342`, `BorderRadius.circular(24)` o `28`, acentos `#F4B23E`, sombra `AppShadows.cardDark`.
- **Inputs Cálidos (`Warm Inputs`)**: `Color(0xFFFFFBF3)`, `BorderRadius.circular(16)`, borde `1px solid Color(0xFFFDE68A)`, etiqueta superior `UPPERCASE` `10px` (`#7E889B`, `w700`) y valor `#1D2B4F` (`w600`).
- **Badges de Advertencia / Inventario Negativo**:
  - Advertencia no bloqueante (`warning`): Fondo `#FFFBEB`, borde `#FDE68A`, texto/ícono `#D97706`.
  - Existencia negativa o cancelado: Fondo `#FEF2F2`, texto `#BA1A1A`, altamente visible.
- **Barra de Navegación Inferior Flotante (`FloatingAmberBottomNav`)**:
  - **Obligatoria en todas las pantallas principales**: Cápsula flotante redondeada en las **4 esquinas** (`BorderRadius.circular(30)`), nunca pegada a los bordes (`padding: EdgeInsets.fromLTRB(18, 0, 18, 12)` dentro de `SafeArea(top: false)`), fondo `#F4B23E`, borde `#FCD34D` y resplandor ámbar suave alrededor (`Scaffold(extendBody: true)`).
  - **5 ítems exactos**: `Inicio` (`home`), `Admin` (`dashboard` mosaico de 4 bloques asimétricos), botón central elevado `+` (`54x54`, `top: -14`, fondo `#141E38`, borde `2.5px solid #F4B23E`, ícono `+` en `#F4B23E`), `Precios` (`sell`) y `Balance` (`account_balance_wallet`).
  - **Indicador Activo**: Ícono relleno en `#141E38`, texto `w800` y punto circular sólido `#141E38` (`5.5x5.5`) debajo del nombre; pestañas inactivas con ícono de contorno (`outlined`), peso `w600` y sin punto inferior.

### Paso 3: Reglas Anti-Overflow y UX de Patio
1. **Protección contra `RenderFlex overflowed`**:
   - En todo `Row`, envuelve títulos, nombres de vendedores/materiales y subtítulos en `Expanded` o `Flexible` con `maxLines: 1, overflow: TextOverflow.ellipsis`.
   - En tarjetas KPI o columnas estrechas, envuelve cifras monetarias y pesos en `FittedBox(fit: BoxFit.scaleDown)`.
   - Asegura `padding: EdgeInsets.only(bottom: 130)` en listas desplazables que convivan con la barra inferior flotante.
2. **Restricciones Visuales del MVP**:
   - **NO** diseñar pantallas de login, selector de sucursal, selector de turno/múltiples cajas, pagos a crédito, ajustes de redondeo comercial ni códigos QR en manifiestos.

---

## 3. Verificación Obligatoria
1. Confirmar cero recursos de red (`Image.network`, fuentes remotas).
2. Confirmar que todos los importes monetarios provengan de centavos formateados exactamente a 2 decimales (`NumberFormatter`).
3. Ejecutar `C:\dev\flutter\bin\flutter.bat analyze` (`0 issues`) y validar con el skill `flutter-ux-verification`.
