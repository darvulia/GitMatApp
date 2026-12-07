# Regla 01: Arquitectura 100% Offline-First, Precisión Entera y Respaldo Manual

MatApp opera en un único dispositivo móvil dentro de patios de compra de metales e instalaciones industriales sin dependencia de conectividad. La aplicación debe funcionar al **100% sin conexión** en todo momento, sin backend, sin API, sin sincronización en la nube y sin login en el MVP v1.0.

## 1. Restricciones de Red y Alcance Offline del MVP
- **Cero Peticiones HTTP o Servicios Nube en Runtime**: Prohibido agregar o utilizar paquetes como `http`, `dio`, `graphql`, `supabase_*` o `firebase_*`.
- **Fuera del Alcance del MVP**: No introducir autenticación/usuarios/roles, multiempresa, sucursales, múltiples cajas/turnos, terminales POS, integración física con básculas o impresoras, notificaciones externas ni códigos QR.
- **Imágenes, Vectores y Tipografía Locales**:
  - Prohibido usar `Image.network`, `NetworkImage` o `GoogleFonts` con descarga en tiempo de ejecución.
  - Usa exclusivamente `Icon`, `CustomPainter`, `SvgPicture.asset` o fuentes locales declaradas en `pubspec.yaml` bajo `assets/`.

## 2. Persistencia Local con Drift (SQLite) y Precisión Entera
- **Fuente Única de Verdad**: `AppDatabase` (`lib/database/app_database.dart`) sobre SQLite local con claves foráneas habilitadas (`PRAGMA foreign_keys = ON`).
- **Almacenamiento sin Errores de Punto Flotante**:
  - **Dinero**: Almacenar exclusivamente en **centavos** (`INTEGER`, columnas `*_cents`). Conversión UI: `MXN = cents / 100`. Prohibido usar `double` como fuente de verdad monetaria.
  - **Pesos**: Almacenar exclusivamente en **gramos** (`INTEGER`, columnas `*_grams`). Conversión UI: `kg = grams / 1000`.
  - **Porcentajes de merma**: Almacenar en **puntos base** (`INTEGER`, `1% = 100` puntos base, `*_basis_points`) o escala entera consistente.
  - **Fechas**: Texto ISO-8601 (`TEXT`) en UTC o con offset explícito; presentar en hora local en UI.
  - **Llaves y Folios**: Identificadores primarios `TEXT` (UUID) y folios legibles únicos generados transaccionalmente (`CMP-YYYYMMDD-####`, `ENT-YYYYMMDD-####`, `CAJ-YYYYMMDD-####`, `LST-####`).
- **Transacciones Atómicas**:
  - Confirmar una compra (`PAID`) debe insertar en **una única transacción Drift**: el ticket y sus detalles, el egreso (`OUTFLOW`) en caja y las entradas (`PURCHASE_IN`) en inventario. Si una operación falla, toda la transacción se revierte.
  - Confirmar un corte de entrega (`CONFIRMED`) debe guardar el corte, sus paquetes y las salidas (`DELIVERY_OUT`) en una única transacción.
- **Inmutabilidad y Auditoría Local (Cero Borrado Físico)**:
  - **Prohibido borrar físicamente** compras confirmadas, movimientos de caja, movimientos de inventario o cortes confirmados.
  - Los catálogos (`material_classifications`, `materials`, `sellers`, `buyers`, `price_lists`) usan borrado lógico (`is_active = 0`).
  - La cancelación de una compra (`CANCELLED`) debe generar movimientos inversos en caja e inventario (`CANCELLATION_OUT` / `INFLOW`) conservando la trazabilidad histórica.

## 3. Estrategia de Respaldo y Restauración Manual (`manual`)
- **Control 100% Manual**: El usuario inicia el respaldo desde `Configuración > Respaldo` y elige la ubicación del archivo local. Prohibido programar tareas automáticas en segundo plano o subir archivos a la nube.
- **Trazabilidad del Último Respaldo**: Registrar y mostrar fecha, hora, ubicación y estado (`backup_history` opcional con `SUCCESS` / `FAILED`) como recordatorio informativo.
- **Restauración Segura**:
  1. Validar integridad del archivo SQLite, estructura y compatibilidad de `schemaVersion` antes de reemplazar.
  2. Recomendar crear un respaldo actual y exigir confirmación explícita del usuario.
  3. Cerrar conexiones activas, reemplazar de forma atómica y reabrir repositorios; si ocurre cualquier error, restaurar y conservar intacta la base anterior.

## 4. Formateo de Fechas, Pesos y Moneda sin Excepciones de Locale
- **Prevención de `LocaleDataException`**:
  - Prohibido usar `DateFormat(pattern, 'es_MX')` o `NumberFormat` dependientes de inicialización asíncrona no garantizada.
  - Utiliza `DateFormatter` (`lib/core/utils/date_formatter.dart`) y `NumberFormatter` (`lib/core/utils/number_formatter.dart`) con formateo puro en Dart a partir de centavos (`int`) y gramos (`int`), conservando siempre **2 decimales exactos** en importes monetarios (regla de redondeo `none`).
