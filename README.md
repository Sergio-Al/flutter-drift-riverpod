# carrito_provider_sqlite

# 🛒 Carrito de Compras - E-commerce App

Una aplicación móvil de comercio electrónico desarrollada con Flutter, que implementa un sistema de carrito de compras con persistencia de datos usando Drift (SQLite) y gestión de estado con Riverpod.

## 📱 Características

- ✅ **Gestión de Productos**: Agregar, editar y eliminar productos
- ✅ **Carrito de Compras**: Añadir/quitar productos del carrito
- ✅ **Filtros**: Ver todos los productos, en carrito o por comprar
- ✅ **Persistencia Local**: Base de datos SQLite con Drift
- ✅ **Checkout**: Proceso completo de finalización de compra
- ✅ **Pago con PayPal**: Integración simulada con InAppWebView
- ✅ **UI Moderna**: Diseño Material Design 3

## 🏗️ Arquitectura

El proyecto sigue una arquitectura limpia con separación de capas:

```
lib/
├── applicarion/          # Lógica de aplicación y estado
│   ├── manager_state.dart
│   ├── provider_consultas.dart
│   └── container_state.dart
├── data/                 # Capa de datos
│   └── consultas.dart
├── db/                   # Base de datos
│   ├── app_database.dart
│   └── app_database.g.dart
├── models/               # Modelos de datos
│   └── modelo_item.dart
├── presentation/         # Capa de presentación
│   ├── pages/
│   │   ├── home_page.dart
│   │   ├── checkout_page.dart
│   │   └── paypal_payment_page.dart
│   └── dialogos/
│       └── carga_datos.dart
└── main.dart
```

## 🛠️ Tecnologías Utilizadas

- **Flutter**: Framework de desarrollo móvil
- **Drift**: ORM para SQLite (persistencia local)
- **Riverpod**: Gestión de estado reactiva
- **InAppWebView**: Integración de WebView para pagos
- **Material Design 3**: Diseño moderno de UI

## 📦 Dependencias Principales

```yaml
dependencies:
  flutter_riverpod: ^2.6.1      # Gestión de estado
  drift: ^2.29.0                # Base de datos
  drift_flutter: ^0.2.7         # Implementación nativa de Drift
  path_provider: ^2.1.5         # Acceso al sistema de archivos
  flutter_inappwebview: ^6.1.5  # WebView para pagos

dev_dependencies:
  drift_dev: ^2.29.0            # Generador de código para Drift
  build_runner: ^2.9.0          # Herramienta de generación
```

## 🚀 Instalación y Ejecución

### Requisitos Previos

- Flutter SDK (>=3.8.1)
- Dart SDK
- Android Studio / Xcode (para emuladores)

### Pasos de Instalación

1. **Clonar el repositorio**
   ```bash
   git clone <url-del-repositorio>
   cd carrito_provider_sqlite
   ```

2. **Instalar dependencias**
   ```bash
   flutter pub get
   ```

3. **Generar código de Drift**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Ejecutar la aplicación**
   ```bash
   flutter run
   ```

## 🗄️ Base de Datos

La aplicación usa **Drift** como ORM sobre SQLite para persistencia local.

### Tabla: Productos

| Campo  | Tipo    | Descripción                    |
|--------|---------|--------------------------------|
| id     | INTEGER | Identificador único (PK)       |
| name   | TEXT    | Nombre del producto            |
| inCart | INTEGER | Estado del carrito (0 o 1)     |

### Operaciones Disponibles

- `getAllItems()` - Obtener todos los productos
- `getFilteredItems(bool inCart)` - Filtrar por estado
- `insertItem(String name)` - Insertar nuevo producto
- `updateItemName(int id, String name)` - Actualizar nombre
- `toggleInCart(int id)` - Cambiar estado del carrito
- `deleteItem(int id)` - Eliminar producto
- `watchAllItems()` - Stream reactivo de todos los productos

## 🎨 Pantallas Principales

### 1. **Página Principal (HomePage)**
- Grid de productos con diseño de tarjetas
- Filtros: Completa / En el carrito / Por comprar
- Badge con contador del carrito
- Botón flotante para agregar productos

### 2. **Diálogo de Producto (CargaDatos)**
- Agregar nuevos productos
- Editar productos existentes
- Eliminar productos con confirmación

### 3. **Página de Checkout (CheckoutPage)**
- Resumen del pedido
- Formulario de información de envío
- Selección de método de envío
- Selección de método de pago
- Cálculo de totales (subtotal + envío + IVA)

### 4. **Pago PayPal (PayPalPaymentPage)**
- WebView con interfaz simulada de PayPal
- Comunicación JavaScript ↔ Flutter
- Procesamiento de pago simulado
- Notificaciones de éxito/error

## 🔄 Flujo de Datos

```
Usuario → UI (Presentation)
         ↓
    Riverpod Providers
         ↓
    Manager State (Application)
         ↓
    Database Repository (Data)
         ↓
    Drift Database (DB)
         ↓
    SQLite Local Storage
```

## 🧪 Características de Pago

### Integración PayPal

La aplicación incluye una integración **simulada** de PayPal usando InAppWebView:

1. Usuario selecciona PayPal en checkout
2. Se abre una página web simulada dentro de la app
3. Usuario completa el formulario de pago
4. JavaScript envía mensaje a Flutter con resultado
5. App muestra confirmación con ID de transacción

**Comunicación Web ↔ Flutter:**
```dart
// JavaScript a Flutter
window.flutter_inappwebview.callHandler('paymentSuccess', data);

// Flutter recibe el mensaje
controller.addJavaScriptHandler(
  handlerName: 'paymentSuccess',
  callback: (args) => _handlePaymentSuccess(args[0]),
);
```

## 📝 Comandos Útiles

```bash
# Limpiar proyecto
flutter clean

# Instalar dependencias
flutter pub get

# Generar código (Drift)
flutter pub run build_runner build --delete-conflicting-outputs

# Ver dependencias desactualizadas
flutter pub outdated

# Analizar código
flutter analyze

# Ejecutar en modo debug
flutter run

# Ejecutar en modo release
flutter run --release
```

## 🐛 Solución de Problemas

### Error: "Trying to create a platform view of unregistered type"

**Solución:**
```bash
flutter clean
flutter pub get
flutter run
```

### Error: "MissingPluginException"

**Solución:**
1. Detener la app
2. Ejecutar `flutter clean`
3. Volver a ejecutar `flutter run`

### Error en generación de código Drift

**Solución:**
```bash
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs
```

## 📄 Licencia

Este proyecto es parte de un proyecto con fines demostrativos.

## 👨‍💻 Autor

Sergio - Maestría Módulo 8

---

**Nota**: Esta es una aplicación de demostración con funcionalidad de pago simulada. No procesa pagos reales.
- State Management: Riverpod
- Local Database: SQLite (using Drift)
- UI: Flutter
- Language: Dart

## migrations
To run the migrations for Drift, use the following command:
```
dart run build_runner build 
```


