<p align="center">
  <img src="https://img.icons8.com/fluency/96/brain.png" alt="Migralia Logo" width="96"/>
</p>

<h1 align="center">Migralia</h1>

<p align="center">
  <strong>Tu compañero inteligente para el seguimiento de migrañas</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.x-blue?logo=flutter" alt="Flutter"/>
  <img src="https://img.shields.io/badge/Dart-3.x-blue?logo=dart" alt="Dart"/>
  <img src="https://img.shields.io/badge/Plataforma-Android%20%7C%20iOS%20%7C%20Web-brightgreen" alt="Platform"/>
  <img src="https://img.shields.io/badge/Licencia-MIT-green" alt="License"/>
</p>

---

## 📋 Descripción

**Migralia** es una aplicación móvil desarrollada con Flutter que te permite llevar un registro completo y visual de tus migrañas. Diseñada para ser **intuitiva y amigable**, te ayuda a identificar patrones, conocer tus desencadenantes más frecuentes y compartir tu historial con tu médico.

## ✨ Características

### Perfil de Usuario
- 👤 **Nombre personalizado** — Saludo personalizado en el dashboard con tu nombre
- 🎉 **Onboarding** — Diálogo de bienvenida al primer inicio para configurar tu perfil
- ⚙️ **Ajustes** — Pantalla de configuración para modificar tu nombre en cualquier momento

### Registro de Migrañas
- 📅 **Fecha** — Selecciona el día exacto con un date picker nativo
- 🎯 **Intensidad** — Clasifica como Suave, Media o Alta con un selector visual animado
- ⏱️ **Duración** — Registra cuántas horas duró (opcional)
- ⚡ **Desencadenantes** — Selecciona entre 13 triggers predefinidos con iconos descriptivos
- 📝 **Notas** — Añade detalles adicionales sobre tu migraña

### Calendario
- 📆 Vista mensual interactiva con **marcadores de color** por intensidad
- 🔍 Toca cualquier día para ver el detalle de las migrañas registradas
- ✏️ Edita o elimina entradas directamente desde el calendario

### Estadísticas
- 📊 **Gráfica de barras** — Migrañas por mes (últimos 6 meses)
- 📈 **Gráfica de líneas** — Tendencia de intensidad promedio
- 🥧 **Gráfica circular** — Distribución por nivel de intensidad
- 📉 **Desencadenantes frecuentes** — Ranking visual de tus triggers más comunes
- 🃏 **Tarjetas resumen** — Migrañas este mes, total, racha sin migraña, intensidad promedio

### Historial
- 📋 Lista cronológica de todas las entradas
- 🔽 **Filtros por intensidad** — Filtra rápidamente por suave, media o alta
- 🗑️ **Swipe para eliminar** con opción de deshacer
- 📤 **Exportar a CSV** — Comparte tu historial con tu médico

### Experiencia
- 🌙 **Tema claro y oscuro** — Se adapta a la configuración del sistema
- 🎨 **Diseño Material 3** — Interfaz moderna con paleta lavanda/violeta
- ✨ **Micro-animaciones** — Transiciones suaves y feedback visual

## 🏗️ Arquitectura

El proyecto sigue una arquitectura limpia y escalable:

```
lib/
├── main.dart                      # Entry point + MaterialApp + tema
├── models/
│   └── migraine_entry.dart        # Modelo de datos
├── database/
│   └── database_helper.dart       # CRUD local + perfil de usuario (SharedPreferences)
├── screens/
│   ├── home_screen.dart           # Dashboard + navegación
│   ├── add_entry_screen.dart      # Formulario de registro/edición
│   ├── calendar_screen.dart       # Vista de calendario
│   ├── statistics_screen.dart     # Gráficas y estadísticas
│   ├── history_screen.dart        # Historial con filtros
│   └── settings_screen.dart       # Ajustes de usuario
├── widgets/
│   ├── intensity_selector.dart    # Selector visual de intensidad
│   ├── trigger_chip_selector.dart # Selector de triggers
│   ├── stat_card.dart             # Tarjeta de estadística
│   ├── entry_card.dart            # Tarjeta de entrada
│   └── name_dialog.dart           # Diálogo reutilizable de nombre de usuario
└── utils/
    ├── constants.dart             # Colores, estilos, constantes
    └── csv_exporter.dart          # Exportación a CSV
```

## 💾 Almacenamiento y Estructura de Datos

Los datos se guardan de forma persistente y local en el dispositivo utilizando el paquete **`shared_preferences`**. Se utilizan dos claves independientes:

### Entradas de migrañas (`migralia_entries`)

Los registros se serializan en formato JSON con la siguiente estructura:

| Campo | Tipo | Descripción | Valores permitidos / Ejemplo |
| :--- | :--- | :--- | :--- |
| `id` | `int` | Identificador único autoincremental | `1`, `2`, `3`... |
| `date` | `String` | Fecha y hora en formato ISO 8601 | `"2026-07-08T20:39:37.000"` |
| `intensity` | `String` | Nivel de dolor | `"low"` *(Suave)*, `"medium"` *(Media)*, `"high"` *(Alta)* |
| `duration_hours` | `double?` | Duración del ataque en horas | `4.5` (Opcional) |
| `triggers` | `String` | Desencadenantes unidos por el caracter `\|` | `"Estrés\|Pantallas"` |
| `notes` | `String` | Comentarios adicionales | `"Dolor punzante lado izquierdo"` |

### Perfil de usuario (`migralia_user_name`)

| Campo | Tipo | Descripción | Ejemplo |
| :--- | :--- | :--- | :--- |
| `migralia_user_name` | `String` | Nombre de usuario mostrado en el saludo del dashboard | `"María"` |

## 🛠️ Stack Tecnológico

| Componente | Paquete | Propósito |
|:---|:---|:---|
| UI Framework | [Flutter](https://flutter.dev) | Framework multiplataforma |
| Persistencia | [shared_preferences](https://pub.dev/packages/shared_preferences) | Almacenamiento local persistente (multiplataforma nativa y web) |
| Calendario | [table_calendar](https://pub.dev/packages/table_calendar) | Vista de calendario interactiva |
| Gráficas | [fl_chart](https://pub.dev/packages/fl_chart) | Barras, líneas, pastel |
| Fechas | [intl](https://pub.dev/packages/intl) | Formateo y localización |
| Compartir | [share_plus](https://pub.dev/packages/share_plus) | Compartir archivos |
| CSV | [csv](https://pub.dev/packages/csv) | Generación de CSV |

## 🚀 Instalación

### Prerrequisitos

- [Flutter SDK](https://flutter.dev/docs/get-started/install) 3.x o superior
- Dart SDK 3.x o superior
- Android Studio / Xcode (para desarrollo móvil)

### Pasos

1. **Clona el repositorio**
   ```bash
   git clone https://github.com/tu-usuario/migralia.git
   cd migralia
   ```

2. **Instala las dependencias**
   ```bash
   flutter pub get
   ```

3. **Ejecuta la aplicación**
   ```bash
   flutter run
   ```

### Build de producción

```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS
flutter build ios --release
```

<p align="center">
  Hecho con 💜 usando Flutter
</p>
