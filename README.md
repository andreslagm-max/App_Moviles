# Gestor de Tareas

Aplicación móvil en Flutter para consultar, buscar, filtrar y guardar tareas favoritas obtenidas de la API pública JSONPlaceholder, con detalle del usuario asignado y creación de tareas locales.

---

## 1. Datos del autor

| Campo | Detalle |
| ----- | ----- |
| Autor | `<Nombre Apellido>` |
| Usuario de GitHub | `@andreslagm-max` |
| Asignatura | Programación para Dispositivos Móviles (Programación IV) — Universidad Ecotec |
| Docente | Gregorio Cruz |
| Colaboradores | `@<compañero_B>`, `@<compañero_C>` |

## 2. Capturas

> Guarda las imágenes en `docs/capturas/` con estos nombres para que se muestren aquí.

| Inicio | Detalle | Favoritos | Nueva tarea |
| ----- | ----- | ----- | ----- |
| ![Inicio](docs/capturas/home.png) | ![Detalle](docs/capturas/detalle.png) | ![Favoritos](docs/capturas/favoritos.png) | ![Nueva tarea](docs/capturas/nueva_tarea.png) |

| Cargando | Error con reintento |
| ----- | ----- |
| ![Cargando](docs/capturas/cargando.png) | ![Error](docs/capturas/error.png) |

## 3. Funcionalidades implementadas

- **Lista de tareas** (`GET /todos`) con `ListView.builder` y tarjetas reutilizables (`TaskCard`) que muestran el nombre del usuario asignado (`GET /users`); si los nombres no cargan, se muestra `Usuario #id`.
- **Buscador** por título y **filtro** Todas / Pendientes / Completadas.
- **Detalle de tarea** con los datos del usuario asignado (`GET /users/{id}`), recibiendo la tarea por argumento del `Navigator`.
- **Favoritos**: marcar/desmarcar desde la lista o el detalle; pantalla propia de favoritos.
- **Crear tarea** con `Form` y validaciones: título obligatorio (mínimo 5 y máximo 100 caracteres) y usuario asignado obligatorio, elegido por nombre de una lista desplegable cargada con `GET /users` (con estado de carga y botón **Reintentar** si falla).
- **Estados de carga y error**: `CircularProgressIndicator`, mensaje de error y botón **Reintentar** (en la lista, el detalle y el formulario de nueva tarea).
- **Persistencia local** con `shared_preferences`: favoritos, último filtro elegido y tareas creadas se mantienen al cerrar y abrir la app.
- **Estado compartido con Provider** entre las cuatro pantallas.

### Estructura del proyecto

```
lib/
├── main.dart                  # MultiProvider + MaterialApp
├── models/                    # Task, User, TaskFilter
├── services/                  # ApiService (http), StorageService (shared_preferences)
├── providers/                 # TaskProvider (ChangeNotifier)
├── screens/                   # Home, TaskDetail, Favorites, CreateTask
└── widgets/                   # TaskCard, FilterBar, UserInfoCard, Loading/Error/EmptyView
test/                          # Pruebas de modelos, ApiService, TaskProvider, TaskCard y formulario
```

## 4. Tecnologías y paquetes

| Tecnología / paquete | Uso |
| ----- | ----- |
| Dart 3 / Flutter (Material 3) | Lenguaje y framework |
| [`material_ui`](https://pub.dev/packages/material_ui) | Widgets de Material Design (reemplaza a `flutter/material.dart` desde Flutter 3.47) |
| [`http`](https://pub.dev/packages/http) | Peticiones a la API REST |
| [`provider`](https://pub.dev/packages/provider) | Gestión de estado (tema de investigación) |
| [`shared_preferences`](https://pub.dev/packages/shared_preferences) | Persistencia local |
| [`flutter_lints`](https://pub.dev/packages/flutter_lints) | Análisis estático |
| [JSONPlaceholder](https://jsonplaceholder.typicode.com/) | API REST gratuita sin API key |

## 5. Cómo clonar y ejecutar

Requisitos: Flutter SDK estable y un emulador o dispositivo Android.

```bash
git clone https://github.com/andreslagm-max/App_Moviles.git
cd App_Moviles
flutter pub get
flutter run
```

Comprobar calidad y pruebas:

```bash
flutter analyze
flutter test
```

Generar el APK:

```bash
flutter build apk --release
```

El APK queda en `build/app/outputs/flutter-apk/app-release.apk`.

## 6. Investigación: gestión de estado con Provider

### Qué problema resuelve

Varias pantallas necesitan los mismos datos: la lista de tareas, qué tareas son favoritas y el filtro activo. Sin un gestor de estado habría que pasar esos datos y callbacks por constructor de pantalla en pantalla y llamar `setState` en cascada para que todo se actualice. Provider coloca el estado **una sola vez** arriba del árbol de widgets y cualquier pantalla puede leerlo y reaccionar a sus cambios. Por ejemplo, si se marca un favorito en el detalle, la lista de inicio y la pantalla de favoritos se actualizan solas.

### Instalación y configuración

1. Dependencia en `pubspec.yaml`:
   ```yaml
   dependencies:
     provider: ^6.1.2
   ```
2. Una clase que extiende `ChangeNotifier` y llama `notifyListeners()` cuando cambia algo (`lib/providers/task_provider.dart`).
3. Registro en la raíz de la app con `MultiProvider` (`lib/main.dart`):
   ```dart
   MultiProvider(
     providers: [
       Provider<ApiService>(create: (_) => ApiService()),
       ChangeNotifierProvider<TaskProvider>(
         create: (context) =>
             TaskProvider(context.read<ApiService>(), StorageService())..init(),
       ),
     ],
     child: const TaskApp(),
   )
   ```
4. Consumo en las pantallas:
   - `context.watch<TaskProvider>()`: se redibuja cuando el estado cambia (`HomeScreen`, `TaskDetailScreen`).
   - `Consumer<TaskProvider>`: redibuja solo la parte envuelta (`FavoritesScreen`).
   - `context.read<TaskProvider>()`: ejecuta una acción sin suscribirse (botón Guardar de `CreateTaskScreen`).

### Fragmento clave

```dart
Future<void> toggleFavorite(int taskId) async {
  if (_favoriteIds.contains(taskId)) {
    _favoriteIds.remove(taskId);
  } else {
    _favoriteIds.add(taskId);
  }
  notifyListeners();                          // 1. avisa a las pantallas
  await _storage.saveFavorites(_favoriteIds); // 2. persiste en el dispositivo
}
```

`notifyListeners()` hace que todos los widgets que usan `watch` o `Consumer` se reconstruyan con el nuevo valor, y luego se guarda el cambio con `shared_preferences` para que persista al reabrir la app.

### Dificultades encontradas

- **`watch` vs `read`**: usar `context.watch` dentro de un callback (`onPressed`) provoca un error; dentro de callbacks y `initState` hay que usar `context.read`.
- **Uso de `context` después de un `await`**: en el formulario, el `ScaffoldMessenger` y el `Navigator` se obtienen antes del `await` para evitar la advertencia `use_build_context_synchronously`.
- **Carga inicial**: los favoritos y el filtro guardados se leen antes de llamar a la API para que la lista aparezca ya filtrada.

### Fuentes consultadas

1. Rousselet, R. (2024). *provider* (Versión 6.1.2) [Paquete de software]. pub.dev. https://pub.dev/packages/provider
2. Flutter. (s.f.). *Simple app state management*. Flutter Documentation. https://docs.flutter.dev/data-and-backend/state-mgmt/simple
3. Flutter. (s.f.). *List of state management approaches*. Flutter Documentation. https://docs.flutter.dev/data-and-backend/state-mgmt/options
4. Flutter. (s.f.). *Store key-value data on disk*. Flutter Documentation. https://docs.flutter.dev/cookbook/persistence/key-value

## 7. Colaboración

| PR | Tipo | Autor | Issue | Estado |
| ----- | ----- | ----- | ----- | ----- |
| `#<n>` — `<título>` | Funcional | `@<compañero>` | `#<n>` | Merged |
| `#<n>` — `<título>` | Calidad | `@<compañero>` | `#<n>` | Merged |

Ideas de mejora abiertas para los compañeros: *pull-to-refresh* en la lista, marcar tareas como completadas localmente, compartir una tarea, modo offline con caché de la última respuesta, más pruebas del `TaskProvider`, mejoras de accesibilidad con `Semantics`.

## 8. Uso de IA

> **Completar con honestidad antes de entregar.** Debe coincidir con la declaración firmada del PDF.

- **Herramienta:** Claude Code (Anthropic).
- **Para qué se usó:** generación de la versión inicial del proyecto: modelos, servicios, `TaskProvider`, pantallas, widgets, pruebas y borrador de este README.
- **Prompts principales:** `<copiar aquí los 2–3 prompts reales que usaste>`
- **Qué modifiqué / revisé:** `<describir los cambios, correcciones y pruebas que hiciste tú>`
- **Commits asistidos por IA:** los commits iniciales del proyecto (`c26861b` en adelante, ver `git log`).

## 9. Enlaces

- APK: `<enlace a GitHub Releases>`
- Video demo (2–3 min): `<enlace>`
