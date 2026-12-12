# Gestor de Tareas

Aplicación móvil hecha con **Flutter** que descarga una lista de tareas desde internet, permite buscarlas, filtrarlas, ver quién es el responsable de cada una, marcarlas como favoritas y crear tareas nuevas. Todo lo que el usuario marca o crea se guarda en el teléfono, así que sigue ahí al cerrar y volver a abrir la app.

Este README está escrito como una **guía paso a paso**: explica qué hace la app, cómo está construida por dentro y cómo ejecutarla desde cero, pensando en alguien que nunca ha visto el proyecto.

> **¿Por dónde empiezo?**
> - Si solo quieres **ver la app funcionando**, revisa las [capturas](#2-capturas) y luego sigue la guía de [cómo clonar y ejecutar](#5-cómo-clonar-y-ejecutar).
> - Si quieres **entender el código**, lee la sección [3. Funcionalidades implementadas](#3-funcionalidades-implementadas): empieza con los conceptos básicos y termina recorriendo cada archivo.

## Índice

1. [Datos del autor](#1-datos-del-autor)
2. [Capturas](#2-capturas)
3. [Funcionalidades implementadas](#3-funcionalidades-implementadas)
4. [Tecnologías y paquetes](#4-tecnologías-y-paquetes)
5. [Cómo clonar y ejecutar](#5-cómo-clonar-y-ejecutar)
6. [Investigación: gestión de estado con Provider](#6-investigación-gestión-de-estado-con-provider)
7. [Colaboración](#7-colaboración)
8. [Uso de IA](#8-uso-de-ia)
9. [Enlaces](#9-enlaces)

---

## 1. Datos del autor

| Campo | Detalle |
| ----- | ----- |
| Autor | Luis Andrés García Mendoza |
| Usuario de GitHub | `@andreslagm-max` |
| Asignatura | Programación para Dispositivos Móviles (Programación IV) — Universidad Ecotec |
| Docente | Gregorio Cruz |
| Colaboradores | Jonathan Marmolejo (`@jmarmolejoecotec`); segundo colaborador por definir |

---

## 2. Capturas

Las capturas se tomaron en un **emulador de Android** (Pixel 8 con Android 16) con la versión *release* de la app.

> **Sobre los datos que ves:** las tareas en español (por ejemplo, *"Llamar a Andrea Zambrano para confirmar el pedido"*) se crearon con el formulario de la propia app. Las tareas con títulos en latín (*"delectus aut autem"*) y los nombres de los responsables (*Leanne Graham*, *Ervin Howell*…) vienen de **JSONPlaceholder**, una API pública de datos de ejemplo que no se puede modificar. Por eso conviven datos en español y datos de ejemplo.

<table>
  <tr>
    <td width="300"><img src="docs/capturas/home.png" width="280" alt="Pantalla de inicio con la lista de tareas"></td>
    <td>
      <b>1. Inicio: la lista de tareas</b>
      <ul>
        <li>Arriba está el título <b>Mis tareas</b>, el botón <b>actualizar</b> (flecha circular) y un corazón que abre la pantalla de <b>Favoritos</b>.</li>
        <li>La tarjeta <b>Resumen de tareas</b> muestra el total (206: las 200 de la API más las 6 creadas en la app), las completadas, las pendientes, el porcentaje de avance y una barra de progreso.</li>
        <li>El <b>buscador</b> filtra las tareas por título mientras escribes. Cuando hay texto, aparece una <b>X</b> para borrarlo.</li>
        <li><b>Filtrar por usuario</b> muestra solo las tareas de un responsable (ver captura 8).</li>
        <li>Los botones <b>Todas / Pendientes / Completadas</b> filtran por estado. La app recuerda el último filtro de estado elegido; el filtro por usuario no se guarda al cerrar la app.</li>
        <li>Cada <b>tarjeta</b> muestra el título, el nombre del responsable y el estado: círculo naranja = pendiente, check verde = completada.</li>
        <li>El <b>corazón</b> de cada tarjeta la marca o desmarca como favorita (en rojo = favorita).</li>
        <li>Deslizar la lista hacia abajo la <b>recarga</b> (<i>pull-to-refresh</i>).</li>
        <li>Las tareas creadas por el usuario aparecen primero. El botón <b>Nueva tarea</b> abre el formulario.</li>
      </ul>
    </td>
  </tr>
  <tr>
    <td><img src="docs/capturas/detalle.png" width="280" alt="Detalle de una tarea con los datos del usuario asignado"></td>
    <td>
      <b>2. Detalle de una tarea</b>
      <ul>
        <li>Se abre al tocar una tarjeta. Muestra el título completo y su estado.</li>
        <li>En <b>Usuario asignado</b> aparecen los datos del responsable, que la app descarga en ese momento desde <code>GET /users/{id}</code>: nombre, usuario, correo, teléfono, sitio web, ciudad y empresa.</li>
        <li>El corazón de arriba a la derecha también marca la tarea como favorita.</li>
        <li>El número largo del título (<i>Tarea #1797110748297</i>) es el identificador de las tareas creadas en la app: se usa la hora exacta en milisegundos para que nunca se repita.</li>
      </ul>
    </td>
  </tr>
  <tr>
    <td><img src="docs/capturas/favoritos.png" width="280" alt="Pantalla de favoritos"></td>
    <td>
      <b>3. Favoritos</b>
      <ul>
        <li>Muestra solo las tareas marcadas con el corazón.</li>
        <li>Si quitas el corazón aquí, la tarea desaparece de esta lista y también se actualiza en la pantalla de inicio.</li>
        <li>Los favoritos se guardan en el teléfono: siguen ahí al cerrar la app.</li>
      </ul>
    </td>
  </tr>
  <tr>
    <td><img src="docs/capturas/nueva_tarea.png" width="280" alt="Formulario de nueva tarea con errores de validación"></td>
    <td>
      <b>4. Nueva tarea: validaciones</b>
      <ul>
        <li>El formulario pide un <b>título</b> (entre 5 y 100 caracteres) y un <b>usuario asignado</b>.</li>
        <li>Si tocas <b>Guardar tarea</b> sin completar los campos, aparecen los mensajes de error en rojo y la tarea no se guarda.</li>
      </ul>
    </td>
  </tr>
  <tr>
    <td><img src="docs/capturas/selector_usuario.png" width="280" alt="Lista desplegable para elegir el usuario asignado"></td>
    <td>
      <b>5. Nueva tarea: elegir el responsable</b>
      <ul>
        <li>El responsable se elige <b>por nombre</b> en una lista desplegable.</li>
        <li>La lista se descarga de <code>GET /users</code> (los 10 usuarios de JSONPlaceholder). Por dentro, la app guarda el número de ese usuario (su <code>id</code>).</li>
      </ul>
    </td>
  </tr>
  <tr>
    <td><img src="docs/capturas/cargando.png" width="280" alt="Pantalla de carga"></td>
    <td>
      <b>6. Cargando</b>
      <ul>
        <li>Mientras la app espera la respuesta de internet, muestra un indicador que gira y el texto <i>Cargando tareas...</i>.</li>
        <li>El botón de actualizar se ve gris (desactivado) y el resumen y el filtro por usuario se ocultan hasta que llegan los datos.</li>
      </ul>
    </td>
  </tr>
  <tr>
    <td><img src="docs/capturas/error.png" width="280" alt="Pantalla de error sin conexión con botón Reintentar"></td>
    <td>
      <b>7. Error con reintento</b>
      <ul>
        <li>Captura tomada en <b>modo avión</b> (se ve el avión arriba a la derecha).</li>
        <li>Si no hay conexión, la app no se cierra ni se queda en blanco: explica el problema y ofrece el botón <b>Reintentar</b> para volver a pedir los datos.</li>
        <li>El resumen cuenta solo 6 tareas: las creadas en la app, que están guardadas en el teléfono. Las 200 de la API no se pudieron descargar.</li>
      </ul>
    </td>
  </tr>
  <tr>
    <td><img src="docs/capturas/filtro_usuario.png" width="280" alt="Lista filtrada por el usuario Ervin Howell"></td>
    <td>
      <b>8. Filtrar por usuario</b>
      <ul>
        <li>Al elegir <b>Ervin Howell</b> en <b>Filtrar por usuario</b>, la lista muestra solo sus tareas: la creada en la app (<i>Enviar reporte de ventas de Guayaquil</i>) y las suyas de la API.</li>
        <li>Se combina con el buscador y con los filtros de estado. El resumen sigue mostrando el total general.</li>
        <li>Para volver a ver todo, se elige <b>Todos los usuarios</b>.</li>
      </ul>
    </td>
  </tr>
</table>

### Prueba de persistencia

La app guarda los favoritos en el teléfono. Esta secuencia lo demuestra:

| 1. Marcar un favorito | 2. Cerrar la app | 3. Volver a abrirla |
| ----- | ----- | ----- |
| <img src="docs/capturas/persistencia_1_marcar.png" width="220" alt="Se marca como favorita la tarea de la bodega de Quito"> | <img src="docs/capturas/persistencia_2_cerrada.png" width="220" alt="La app cerrada, en la pantalla de inicio de Android"> | <img src="docs/capturas/persistencia_3_reabierta.png" width="220" alt="Al reabrir la app, el favorito sigue marcado"> |
| Se marca como favorita *Revisar inventario de la bodega de Quito* (corazón rojo). | Se cierra la app por completo; se ve la pantalla de inicio de Android. | Al abrirla de nuevo, el corazón sigue en rojo: el favorito se guardó con `shared_preferences`. |

---

## 3. Funcionalidades implementadas

### 3.1 Resumen de funcionalidades

| Funcionalidad | Qué puede hacer el usuario | Dónde está el código |
| ----- | ----- | ----- |
| Lista de tareas | Ver las 200 tareas que entrega la API (`GET /todos`) más las que creó | `lib/screens/home_screen.dart` |
| Nombre del responsable | Ver en cada tarjeta quién es el responsable (`GET /users`) | `lib/widgets/task_card.dart` |
| Buscador | Escribir parte de un título para encontrar tareas y borrarlo con la **X** | `lib/providers/task_provider.dart` (`setQuery`) |
| Filtros | Ver todas, solo pendientes o solo completadas | `lib/widgets/filter_bar.dart` |
| Filtro por usuario | Ver solo las tareas de un responsable *(PR #3)* | `lib/widgets/user_filter_dropdown.dart` |
| Resumen de progreso | Ver el total, las completadas, las pendientes y el porcentaje de avance *(PR #3)* | `lib/widgets/task_summary_card.dart` |
| Recargar la lista | Deslizar la lista hacia abajo o tocar el botón de actualizar *(PR #3)* | `lib/screens/home_screen.dart` |
| Detalle | Ver la tarea completa y los datos de su responsable (`GET /users/{id}`) | `lib/screens/task_detail_screen.dart` |
| Favoritos | Marcar tareas con un corazón y verlas en su propia pantalla | `lib/screens/favorites_screen.dart` |
| Crear tarea | Llenar un formulario validado y elegir al responsable por nombre | `lib/screens/create_task_screen.dart` |
| Carga y error | Ver un indicador mientras carga y un botón **Reintentar** si falla (en la lista, el detalle y el formulario) | `lib/widgets/loading_view.dart`, `lib/widgets/error_view.dart` |
| Memoria del teléfono | Conservar favoritos, filtro y tareas creadas al cerrar la app | `lib/services/storage_service.dart` |
| Estado compartido | Que todas las pantallas se actualicen a la vez | `lib/providers/task_provider.dart` |
| Errores por tipo *(PR #4)* | Por dentro, `ApiService` distingue "sin internet", "tiempo agotado" y "respuesta inválida". Por ahora la pantalla sigue mostrando un mensaje general (ver la revisión del PR #4 en la [sección 7](#7-colaboración)). | `lib/services/api_service.dart` |
| Accesibilidad *(PR #4)* | Los lectores de pantalla (como TalkBack) anuncian cada tarjeta, los filtros y los datos del usuario con etiquetas descriptivas | `task_card.dart`, `filter_bar.dart`, `user_info_card.dart` |

### 3.2 Conceptos básicos para entender el código

Si es tu primera vez con Flutter, estos conceptos te ayudarán a leer el resto del documento:

| Concepto | Explicación sencilla | Ejemplo en este proyecto |
| ----- | ----- | ----- |
| **Flutter** | Herramienta de Google para crear apps de Android, iOS y web con un solo código. | Todo el proyecto. |
| **Dart** | El lenguaje de programación que usa Flutter. | Todos los archivos `.dart`. |
| **Widget** | Cada pieza visible de la pantalla: un texto, un botón, una tarjeta o una pantalla completa. Los widgets se arman unos dentro de otros, como bloques de LEGO. | `TaskCard` es un widget que muestra una tarea. |
| **StatelessWidget** | Widget que solo muestra lo que recibe; no guarda datos propios. | `TaskCard`, `FilterBar`. |
| **StatefulWidget** | Widget que guarda datos que cambian mientras está en pantalla. | `CreateTaskScreen` recuerda qué usuario elegiste. |
| **API REST** | Un servicio en internet al que la app le pide datos mediante direcciones web. | `https://jsonplaceholder.typicode.com/todos` |
| **Petición GET** | Pedirle datos a una API (como escribir una dirección en el navegador). | `GET /todos` devuelve la lista de tareas. |
| **JSON** | Formato de texto en el que la API envía los datos. | `{"id": 1, "title": "delectus aut autem", "completed": false}` |
| **Modelo** | Clase de Dart que representa un dato con sus campos, para no trabajar con texto suelto. | `Task` (tarea) y `User` (usuario). |
| **Future / async / await** | Forma de esperar algo que tarda (como una respuesta de internet) sin congelar la app. | `await _api.fetchTasks()` |
| **Estado** | Los datos que la app tiene en memoria en un momento dado y que definen lo que se ve. | La lista de tareas, los favoritos y el filtro activo. |
| **Provider** | Paquete que guarda el estado en un solo lugar y avisa a las pantallas cuando cambia. Es el tema de investigación ([sección 6](#6-investigación-gestión-de-estado-con-provider)). | `TaskProvider` |
| **shared_preferences** | Pequeña memoria del teléfono para guardar datos simples que sobreviven al cierre de la app. | Favoritos y tareas creadas. |

### 3.3 Estructura del proyecto, archivo por archivo

El código está separado en **capas**. Cada carpeta tiene una responsabilidad, así es más fácil encontrar las cosas y hacer cambios sin romper otras partes:

```
lib/
├── main.dart                         # Punto de entrada: crea Provider y arranca la app
├── models/                           # La "forma" de los datos
│   ├── task.dart                     #   Una tarea: id, userId, título, completada
│   ├── user.dart                     #   Un usuario: nombre, correo, teléfono, ciudad...
│   └── task_filter.dart              #   Los 3 filtros: Todas, Pendientes, Completadas
├── services/                         # Hablan con el "exterior"
│   ├── api_service.dart              #   Pide datos a JSONPlaceholder por internet
│   └── storage_service.dart          #   Guarda y lee datos en la memoria del teléfono
├── providers/                        # El "cerebro" de la app
│   └── task_provider.dart            #   Guarda el estado y avisa a las pantallas
├── screens/                          # Las pantallas completas
│   ├── home_screen.dart              #   Inicio: resumen, buscador, filtros y lista
│   ├── task_detail_screen.dart       #   Detalle de una tarea y su usuario
│   ├── favorites_screen.dart         #   Lista de favoritos
│   └── create_task_screen.dart       #   Formulario de nueva tarea
└── widgets/                          # Piezas reutilizables de pantalla
    ├── task_card.dart                #   Tarjeta de una tarea
    ├── task_summary_card.dart        #   Resumen con barra de progreso (PR #3)
    ├── user_filter_dropdown.dart     #   Lista para filtrar por usuario (PR #3)
    ├── filter_bar.dart               #   Botones de filtro
    ├── user_info_card.dart           #   Tarjeta con los datos del usuario
    ├── loading_view.dart             #   Indicador de "Cargando..."
    ├── error_view.dart               #   Mensaje de error con botón Reintentar
    └── empty_view.dart               #   Mensaje cuando una lista está vacía
test/                                 # Pruebas automáticas (ver sección 5, paso 8)
docs/capturas/                        # Imágenes de este README
android/                              # Configuración del proyecto Android
pubspec.yaml                          # Nombre de la app y paquetes que usa
```

Este diagrama muestra cómo se conectan las capas. Las flechas indican "quién usa a quién":

```mermaid
flowchart TD
    UI["Pantallas (screens/)<br/>Inicio, Detalle, Favoritos, Nueva tarea"]
    W["Widgets reutilizables (widgets/)<br/>TaskCard, FilterBar, UserInfoCard..."]
    P["TaskProvider (providers/)<br/>estado compartido"]
    API["ApiService (services/)<br/>peticiones por internet"]
    ST["StorageService (services/)<br/>memoria del teléfono"]
    M["Modelos (models/)<br/>Task, User, TaskFilter"]
    JP[("JSONPlaceholder<br/>en internet")]
    SP[("shared_preferences<br/>en el teléfono")]
    UI --> W
    UI -- "lee y modifica el estado" --> P
    UI -. "solo Detalle y Nueva tarea" .-> API
    P --> API
    P --> ST
    API -- "GET /todos, /users" --> JP
    ST --> SP
    API -. "convierte el JSON en" .-> M
```

**La regla de oro:** el estado compartido (la lista, los favoritos y los filtros) vive solo en `TaskProvider`, y solo él usa la memoria del teléfono. Hay dos excepciones a propósito: `TaskDetailScreen` y `CreateTaskScreen` piden directamente a `ApiService` datos que solo necesitan ellas (los datos de un usuario y la lista de usuarios del formulario), con `context.read<ApiService>()`. Aun así, ninguna pantalla arma peticiones HTTP por su cuenta: si mañana cambia la API, solo hay que tocar `api_service.dart`.

### 3.4 Cómo viajan los datos: de la API a la pantalla

Este es el recorrido completo desde que el usuario abre la app hasta que ve la lista:

```mermaid
sequenceDiagram
    participant U as Usuario
    participant M as main.dart
    participant P as TaskProvider
    participant S as StorageService
    participant A as ApiService
    participant J as JSONPlaceholder
    participant H as HomeScreen
    U->>M: Abre la app
    M->>P: Crea TaskProvider y llama a init()
    P->>S: Lee favoritos, tareas creadas y filtro guardado
    P->>H: notifyListeners() con isLoading = true
    H-->>U: Muestra "Cargando tareas..."
    P->>A: fetchTasks() y fetchUsers()
    A->>J: GET /todos y GET /users
    J-->>A: Responde con JSON
    A-->>P: Devuelve listas de Task y User
    P->>H: notifyListeners() con isLoading = false
    H-->>U: Muestra la lista con una TaskCard por tarea
```

Ahora, el mismo recorrido explicado paso a paso con el código real:

**Paso 1: la app arranca y crea el estado** (`lib/main.dart`)

`MultiProvider` crea un `ApiService` y un `TaskProvider` y los coloca "arriba" de todas las pantallas. Así cualquier pantalla puede usarlos. El `..init()` ordena empezar a cargar datos en cuanto se crea el provider.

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

**Paso 2: se lee lo guardado en el teléfono** (`lib/providers/task_provider.dart`)

Antes de ir a internet, se recuperan los favoritos, las tareas creadas por el usuario y el último filtro. Así la lista aparece ya filtrada y con los corazones correctos.

```dart
Future<void> init() async {
  _favoriteIds = await _storage.loadFavorites();
  _localTasks = await _storage.loadLocalTasks();
  // ... también se lee el filtro guardado ...
  await loadTasks();
}
```

**Paso 3: se piden las tareas a internet** (`lib/services/api_service.dart`)

`fetchTasks` pide `GET /todos` a través de `_getJson`, una función privada que comparten todas las peticiones. `_getJson` espera como máximo 10 segundos, revisa que la API responda con el código `200` (que significa "todo bien") y convierte el texto JSON en datos de Dart. Si algo falla, lanza un `ApiException` con un mensaje según el tipo de error: sin internet, tiempo agotado o respuesta inválida. Esta mejora llegó con el [PR #4](#pr-4-calidad-manejo-de-errores-y-accesibilidad).

```dart
Future<List<Task>> fetchTasks() async {
  final data = await _getJson(
    Uri.parse('$_baseUrl/todos'),
    resourceName: 'las tareas',
  );

  if (data is! List<dynamic>) {
    throw const ApiException('Formato inesperado al cargar las tareas');
  }

  return data
      .map((item) => Task.fromJson(item as Map<String, dynamic>))
      .toList();
}
```

**Paso 4: el JSON se convierte en objetos `Task`** (`lib/models/task.dart`)

La API responde con texto JSON como este:

```json
{ "userId": 1, "id": 1, "title": "delectus aut autem", "completed": false }
```

`Task.fromJson` toma cada campo y crea un objeto de Dart. Desde ese momento el código trabaja con `task.title` o `task.completed` en lugar de texto suelto:

```dart
factory Task.fromJson(Map<String, dynamic> json) {
  return Task(
    id: json['id'] as int,
    userId: json['userId'] as int,
    title: json['title'] as String? ?? '',
    completed: json['completed'] as bool? ?? false,
  );
}
```

**Paso 5: el provider guarda el resultado y avisa** (`lib/providers/task_provider.dart`)

Mientras carga, `isLoading` vale `true` y la pantalla muestra el indicador. Si algo falla, se guarda un mensaje en `errorMessage`. Al terminar, `notifyListeners()` avisa a todas las pantallas que hay datos nuevos. Los nombres de los usuarios se piden **al mismo tiempo** que las tareas para ahorrar tiempo.

```dart
Future<void> loadTasks() async {
  _isLoading = true;
  _errorMessage = null;
  notifyListeners();

  // Los nombres se piden en paralelo con las tareas.
  final namesFuture = _loadUserNames();

  try {
    _apiTasks = await _api.fetchTasks();
  } catch (e) {
    debugPrint('Error al cargar tareas: $e');
    _errorMessage =
        'No se pudieron cargar las tareas. Revisa tu conexión e inténtalo de nuevo.';
  }

  await namesFuture;
  _isLoading = false;
  notifyListeners();
}
```

**Paso 6: la pantalla decide qué mostrar** (`lib/screens/home_screen.dart`)

`context.watch<TaskProvider>()` hace que la pantalla se vuelva a dibujar cada vez que el provider llama a `notifyListeners()`. Según el estado, muestra una de cuatro cosas:

```dart
if (provider.isLoading) {
  return const LoadingView(message: 'Cargando tareas...');   // 1. cargando
}
if (provider.errorMessage != null) {
  return ErrorView(message: provider.errorMessage!,          // 2. error
      onRetry: provider.loadTasks);
}
final tasks = provider.visibleTasks;
if (tasks.isEmpty) {
  return const EmptyView(...);                               // 3. sin resultados
}
return RefreshIndicator(                                     // 4. la lista
  onRefresh: provider.loadTasks,
  child: ListView.builder(...),
);
```

`ListView.builder` solo construye las tarjetas que caben en la pantalla, así la app funciona rápido aunque haya cientos de tareas. El `RefreshIndicator` (agregado en el [PR #3](#pr-3-funcional-filtro-por-usuario-resumen-de-progreso-y-pull-to-refresh)) vuelve a llamar a `loadTasks` cuando el usuario desliza la lista hacia abajo.

**Paso 7: cada tarea se dibuja con una `TaskCard`** (`lib/widgets/task_card.dart`)

La tarjeta muestra el nombre del responsable. Si los nombres todavía no llegaron (o falló esa petición), muestra `Usuario #id` como respaldo:

```dart
final statusLabel = task.completed ? 'Completada' : 'Pendiente';
final assignedLabel = userName ?? 'Usuario #${task.userId}';
// ...
subtitle: Text('$assignedLabel · $statusLabel'),
```

El operador `??` significa "si lo de la izquierda es `null`, usa lo de la derecha".

### 3.5 Cómo funciona cada funcionalidad por dentro

#### Buscar y filtrar

Cuando escribes en el buscador, se llama a `setQuery`. Cuando tocas un filtro de estado, se llama a `setFilter`, que además lo guarda en el teléfono. Cuando eliges un responsable, se llama a `setSelectedUser`. La lista visible se calcula aplicando las tres condiciones al mismo tiempo; una tarea solo aparece si cumple todas:

```dart
List<Task> get visibleTasks {
  final text = _query.toLowerCase();
  return allTasks
      .where((task) => _matchesFilter(task))                                       // 1. estado
      .where((task) => _selectedUserId == null || task.userId == _selectedUserId) // 2. usuario
      .where((task) => task.title.toLowerCase().contains(text))                    // 3. búsqueda
      .toList();
}
```

- `toLowerCase()` convierte todo a minúsculas para que "Quito" y "quito" se encuentren igual.
- `_selectedUserId == null` significa "no se eligió a nadie": en ese caso pasan las tareas de todos los usuarios.

#### Ver el resumen y recargar la lista

`TaskProvider` calcula los números del resumen a partir de todas las tareas: `totalTasksCount`, `completedTasksCount`, `pendingTasksCount` y `completionProgress` (completadas ÷ total). El widget `TaskSummaryCard` solo los dibuja. Recargar, ya sea deslizando la lista o con el botón de actualizar, vuelve a llamar a `loadTasks`. Los detalles están en el [PR #3](#pr-3-funcional-filtro-por-usuario-resumen-de-progreso-y-pull-to-refresh).

#### Ver el detalle de una tarea

Al tocar una tarjeta, `Navigator.push` abre `TaskDetailScreen` y le **pasa la tarea por el constructor** (`TaskDetailScreen(task: task)`). La pantalla de detalle pide los datos del responsable con `GET /users/{id}` y usa un `FutureBuilder`, que muestra un widget distinto según el momento: cargando, error o datos listos.

#### Marcar favoritos

`toggleFavorite` agrega o quita el `id` de la tarea del conjunto de favoritos, avisa a las pantallas y lo guarda en el teléfono. Este fragmento se explica en detalle en la [sección 6](#6-investigación-gestión-de-estado-con-provider).

#### Crear una tarea nueva

1. El formulario (`Form`) valida los campos con funciones llamadas `validator`. Si una devuelve un texto, ese texto se muestra como error en rojo:
   ```dart
   String? _validateTitle(String? value) {
     final text = value?.trim() ?? '';
     if (text.isEmpty) return 'El título es obligatorio';
     if (text.length < 5) return 'El título debe tener al menos 5 caracteres';
     if (text.length > 100) return 'El título no puede superar 100 caracteres';
     return null; // null significa "sin errores"
   }
   ```
2. La lista de responsables se descarga con `fetchUsers()` (`GET /users`) y se muestra en un `DropdownButtonFormField`. El usuario ve nombres, pero el formulario guarda el `id`.
3. Al tocar **Guardar tarea**, si todo es válido, se llama a `addTask` del provider. La tarea recibe como `id` la hora actual en milisegundos, para que nunca se repita.
4. La tarea **no se envía a la API**, porque JSONPlaceholder no guarda cambios. Se guarda en el teléfono con `shared_preferences` y aparece primera en la lista.

#### Guardar datos en el teléfono

`StorageService` usa `shared_preferences`, que funciona como un pequeño diccionario guardado en el teléfono:

| Clave | Qué guarda | Formato |
| ----- | ----- | ----- |
| `favorite_ids` | Los `id` de las tareas favoritas | Lista de textos, por ejemplo `["1", "4"]` |
| `task_filter` | El último filtro elegido | Texto: `all`, `pending` o `completed` |
| `local_tasks` | Las tareas creadas en el formulario | Texto JSON con la lista de tareas |

---

## 4. Tecnologías y paquetes

Los paquetes son librerías hechas por otras personas que se agregan en `pubspec.yaml` y se descargan con `flutter pub get`.

| Tecnología / paquete | Para qué se usa en este proyecto |
| ----- | ----- |
| Dart 3 / Flutter (Material 3) | Lenguaje y framework con los que está hecha la app. |
| [`material_ui`](https://pub.dev/packages/material_ui) | Widgets con el diseño Material de Google (botones, tarjetas, formularios). Reemplaza a `flutter/material.dart` desde Flutter 3.47. |
| [`http`](https://pub.dev/packages/http) | Hacer las peticiones `GET` a la API. |
| [`provider`](https://pub.dev/packages/provider) | Compartir el estado entre pantallas (tema de investigación). |
| [`shared_preferences`](https://pub.dev/packages/shared_preferences) | Guardar favoritos, filtro y tareas creadas en el teléfono. |
| [`flutter_lints`](https://pub.dev/packages/flutter_lints) | Revisar el código y avisar de malas prácticas (`flutter analyze`). |
| [JSONPlaceholder](https://jsonplaceholder.typicode.com/) | API REST gratuita y sin registro con datos de ejemplo. |

Endpoints de JSONPlaceholder que usa la app:

| Petición | Qué devuelve | Dónde se usa |
| ----- | ----- | ----- |
| `GET /todos` | Las 200 tareas de ejemplo | Lista de inicio |
| `GET /users` | Los 10 usuarios de ejemplo | Nombres en las tarjetas, filtro por usuario y lista del formulario |
| `GET /users/{id}` | Un usuario con todos sus datos | Pantalla de detalle |

---

## 5. Cómo clonar y ejecutar

Esta guía parte de cero. Si ya tienes Flutter y un emulador funcionando, salta al [paso 5](#paso-5-clonar-el-repositorio).

> Versiones con las que se probó el proyecto: **Flutter 3.50.1 y 3.50.3** (Dart 3.14) y un emulador **Pixel 8 con Android 16 (API 36)**. El APK v1.0.0 y las capturas se generaron con Flutter 3.50.1.

### Paso 1: instalar Flutter

Sigue la guía oficial para tu sistema operativo: https://docs.flutter.dev/get-started/install

En macOS con [Homebrew](https://brew.sh/) basta con:

```bash
brew install --cask flutter
```

Comprueba que quedó instalado:

```bash
flutter --version
```

### Paso 2: instalar Android Studio y el SDK de Android

Flutter necesita el **SDK de Android** (las herramientas de Google para compilar apps Android) y un **emulador** (un teléfono virtual).

1. Descarga e instala [Android Studio](https://developer.android.com/studio).
2. Ábrelo y sigue el asistente inicial. Descargará el SDK de Android automáticamente.
3. En Android Studio ve a **Settings → Languages & Frameworks → Android SDK → SDK Tools** y marca **Android SDK Command-line Tools**. Flutter las necesita.
4. Acepta las licencias de Android desde la terminal (responde `y` a cada una después de leerlas):
   ```bash
   flutter doctor --android-licenses
   ```

### Paso 3: revisar que todo esté listo

```bash
flutter doctor
```

Este comando revisa tu instalación. Necesitas ver un check verde (✓) en **Flutter** y en **Android toolchain**. Si algo sale con ✗, el mismo comando explica qué falta.

### Paso 4: crear y abrir un emulador

1. En Android Studio abre **Device Manager** y toca **Create Virtual Device**.
2. Elige un teléfono (por ejemplo **Pixel 8**) y una versión de Android reciente (por ejemplo **API 36**). Descarga la imagen si te lo pide.
3. Presiona ▶ para encenderlo.

También puedes abrirlo desde la terminal:

```bash
flutter emulators                     # muestra los emuladores disponibles
flutter emulators --launch <nombre>   # enciende uno, por ejemplo Pixel_8_API_36
```

> **¿Teléfono real?** Activa las *Opciones de desarrollador* y la *Depuración USB* en tu Android, conéctalo por cable y acepta el aviso que aparece en el teléfono.

### Paso 5: clonar el repositorio

"Clonar" es descargar una copia del proyecto con todo su historial:

```bash
git clone https://github.com/andreslagm-max/App_Moviles.git
cd App_Moviles
```

### Paso 6: descargar los paquetes

Lee `pubspec.yaml` y descarga los paquetes de la [sección 4](#4-tecnologías-y-paquetes):

```bash
flutter pub get
```

### Paso 7: ejecutar la app

Con el emulador encendido, revisa que Flutter lo detecte y ejecuta la app:

```bash
flutter devices   # debe aparecer el emulador, por ejemplo "emulator-5554"
flutter run
```

La **primera vez** tarda varios minutos porque descarga Gradle (la herramienta que compila Android). Las siguientes son mucho más rápidas.

Mientras `flutter run` está activo, puedes usar estas teclas en la terminal:

| Tecla | Qué hace |
| ----- | ----- |
| `r` | **Hot reload**: aplica tus cambios de código en un segundo, sin perder lo que hay en pantalla. |
| `R` | **Hot restart**: reinicia la app desde cero con tus cambios. |
| `q` | Cierra la app y termina el comando. |

### Paso 8: revisar la calidad y correr las pruebas

```bash
flutter analyze   # revisa el código; lo esperado es "No issues found!"
flutter test      # corre las pruebas; lo esperado es "All tests passed!"
```

Las **pruebas automáticas** son pequeños programas que usan la app y comprueban que el resultado sea el esperado. Así, si un cambio rompe algo, se nota en segundos. El proyecto tiene 15 pruebas:

| Archivo | Pruebas | Qué comprueba |
| ----- | ----- | ----- |
| `test/models_test.dart` | 2 | Que `Task` y `User` conviertan bien el JSON, incluidos los datos anidados de dirección y empresa. |
| `test/api_service_test.dart` | 5 | Que `fetchUsers` lea la lista de usuarios y lance un error controlado si la API no responde `200`; y que los errores de sin conexión, tiempo agotado y JSON inválido se conviertan en mensajes claros (PR #4). |
| `test/task_provider_test.dart` | 4 | Que se carguen las tareas y los nombres, que la lista funcione aunque falle la petición de usuarios, el filtro por usuario y el cálculo del resumen (PR #3). |
| `test/widget_test.dart` | 2 | Que la tarjeta muestre el título, el nombre del responsable y avise al tocar el corazón. |
| `test/create_task_screen_test.dart` | 2 | Que el formulario exija elegir un responsable y guarde la tarea con el `id` correcto. |

Las pruebas **no usan internet**: con `MockClient` (del paquete `http`) se simulan las respuestas de la API. Así son rápidas y no fallan por problemas de conexión.

### Paso 9: generar el APK

El **APK** es el archivo instalable de una app Android:

```bash
flutter build apk --release
```

Queda en `build/app/outputs/flutter-apk/app-release.apk`. Para instalarlo en el emulador o en un teléfono conectado:

```bash
flutter install
```

Para publicarlo en GitHub: en el repositorio ve a **Releases → Draft a new release**, crea una etiqueta (por ejemplo `v1.0.0`), adjunta el archivo `app-release.apk` y presiona **Publish release**.

La versión actual ya está publicada: [Gestor de Tareas v1.0.0](https://github.com/andreslagm-max/App_Moviles/releases/tag/v1.0.0). Para instalarla en un teléfono Android, descarga el `.apk` desde el teléfono y ábrelo; Android pedirá permiso para instalar apps de origen desconocido.

### Problemas comunes

| Problema | Solución |
| ----- | ----- |
| `No connected devices` | Enciende el emulador (paso 4) o conecta el teléfono, y vuelve a ejecutar `flutter devices`. |
| `Android license status unknown` | Ejecuta `flutter doctor --android-licenses` y acepta las licencias. |
| La app muestra *"No se pudieron cargar las tareas"* | El emulador o el teléfono no tiene internet. Revisa la conexión (o el modo avión) y toca **Reintentar**. |
| La primera compilación tarda mucho | Es normal: Gradle descarga sus dependencias una sola vez. |

---

## 6. Investigación: gestión de estado con Provider

### Qué problema resuelve

Varias pantallas necesitan los **mismos datos**: la lista de tareas, cuáles son favoritas y el filtro activo. Sin un gestor de estado habría que pasar esos datos de pantalla en pantalla por los constructores y llamar a `setState` en cada una para que se actualicen. Con cuatro pantallas eso ya se vuelve difícil de mantener.

**Una analogía:** Provider funciona como una **pizarra compartida** en una oficina. Los datos se escriben una sola vez en la pizarra (`TaskProvider`). Cualquier persona (pantalla) puede leerla, y cuando alguien la cambia, avisa a todos para que miren el nuevo valor (`notifyListeners()`). Por ejemplo, si marcas un favorito en el detalle, la lista de inicio y la pantalla de favoritos se actualizan solas.

### Instalación y configuración

1. **Agregar la dependencia** en `pubspec.yaml` y ejecutar `flutter pub get`:
   ```yaml
   dependencies:
     provider: ^6.1.2
   ```
2. **Crear la clase del estado**, que extiende `ChangeNotifier` y llama a `notifyListeners()` cada vez que cambia algo (`lib/providers/task_provider.dart`).
3. **Registrarla en la raíz de la app** con `MultiProvider` (`lib/main.dart`), como se mostró en el [paso 1 de la sección 3.4](#34-cómo-viajan-los-datos-de-la-api-a-la-pantalla).
4. **Usarla desde las pantallas** de una de estas tres formas:

| Forma | Qué hace | Cuándo usarla | Ejemplo en el proyecto |
| ----- | ----- | ----- | ----- |
| `context.watch<TaskProvider>()` | Lee el estado **y se suscribe**: la pantalla se redibuja con cada cambio. | Dentro de `build`, para mostrar datos. | `HomeScreen`, `TaskDetailScreen` |
| `Consumer<TaskProvider>` | Igual que `watch`, pero solo redibuja la parte envuelta. | Cuando solo una parte de la pantalla depende del estado. | `FavoritesScreen` |
| `context.read<TaskProvider>()` | Lee el estado **sin suscribirse**. | Dentro de botones y acciones (`onPressed`). | Botón **Guardar tarea** de `CreateTaskScreen` |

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

Línea por línea:

1. Si la tarea ya era favorita, se quita del conjunto `_favoriteIds`. Si no, se agrega.
2. `notifyListeners()` avisa a todos los widgets que usan `watch` o `Consumer`. Flutter los vuelve a dibujar y el corazón cambia de color en todas las pantallas a la vez.
3. `saveFavorites` guarda el conjunto en el teléfono con `shared_preferences`, para que los favoritos sigan ahí al reabrir la app.

Primero se avisa y después se guarda: así el usuario ve el cambio al instante, sin esperar a que termine la escritura en memoria.

### Dificultades encontradas

- **`watch` vs `read`**: usar `context.watch` dentro de un callback (`onPressed`) provoca un error. Dentro de callbacks y de `initState` hay que usar `context.read`.
- **Uso de `context` después de un `await`**: en el formulario, el `ScaffoldMessenger` y el `Navigator` se obtienen **antes** del `await`, porque al terminar la espera la pantalla podría ya no existir. Así se evita la advertencia `use_build_context_synchronously`.
- **Carga inicial**: los favoritos y el filtro guardados se leen **antes** de llamar a la API, para que la lista aparezca ya filtrada y con los corazones correctos.

### Fuentes consultadas

1. Rousselet, R. (2024). *provider* (Versión 6.1.2) [Paquete de software]. pub.dev. https://pub.dev/packages/provider
2. Flutter. (s.f.). *Simple app state management*. Flutter Documentation. https://docs.flutter.dev/data-and-backend/state-mgmt/simple
3. Flutter. (s.f.). *List of state management approaches*. Flutter Documentation. https://docs.flutter.dev/data-and-backend/state-mgmt/options
4. Flutter. (s.f.). *Store key-value data on disk*. Flutter Documentation. https://docs.flutter.dev/cookbook/persistence/key-value

---

## 7. Colaboración

En un proyecto colaborativo, otras personas proponen mejoras al código sin tocar directamente la rama principal (`main`). Cada propuesta empieza con un **issue** (la descripción del problema o la idea), se programa en una **rama** propia y llega como un **pull request (PR)**: una solicitud para unir esos cambios a `main` después de revisarlos.

### Colaboradores del repositorio

| Colaborador | Permiso | Invitación |
| ----- | ----- | ----- |
| Jonathan Marmolejo (`@jmarmolejoecotec`) | Escritura (*write*): puede crear ramas y abrir PR | Aceptada |
| Segundo colaborador (por definir) | — | Todavía no se ha enviado la invitación |

### Issues y pull requests recibidos

| PR | Tipo | Autor | Issue | Estado |
| ----- | ----- | ----- | ----- | ----- |
| [#3 — feat: agregar filtro por usuario, tarjeta de resumen y pull-to-refresh](https://github.com/andreslagm-max/App_Moviles/pull/3) | Funcional | `@jmarmolejoecotec` | [#1](https://github.com/andreslagm-max/App_Moviles/issues/1) (cerrado) | ✅ Merged el 12/12/2026 |
| [#4 — fix: mejorar manejo de errores en ApiService y accesibilidad de widgets](https://github.com/andreslagm-max/App_Moviles/pull/4) | Calidad | `@jmarmolejoecotec` | [#2](https://github.com/andreslagm-max/App_Moviles/issues/2) (cerrado) | ✅ Merged el 12/12/2026 |

> Los dos PR se revisaron, se aprobaron y se integraron a `main` (*merge*) el 12 de diciembre de 2026. Al hacerlo, la línea `Closes #n` cerró automáticamente los issues #1 y #2. Sus funciones ya aparecen en las capturas de la [sección 2](#2-capturas) y en la [sección 3](#3-funcionalidades-implementadas).

### PR #3 (funcional): filtro por usuario, resumen de progreso y pull-to-refresh

- **Issue que resuelve:** [#1](https://github.com/andreslagm-max/App_Moviles/issues/1) — *Agregar filtro por usuario, pull-to-refresh y tarjeta de resumen de progreso*. En la pantalla de inicio no se podía filtrar por responsable, ver el avance general ni recargar la lista con un gesto.
- **Rama:** `feature/jmarmolejoecotec-filtro-usuario-resumen-refresh`
- **Tamaño:** 4 commits, 5 archivos, 312 líneas agregadas y 18 eliminadas.

**Qué cambia para el usuario:**

1. **Filtro por usuario:** una lista desplegable *"Filtrar por usuario"* con la opción *"Todos los usuarios"* y los 10 responsables ordenados alfabéticamente. Se combina con el buscador y con los filtros de estado.
2. **Tarjeta de resumen:** arriba de la lista aparece *"Resumen de tareas"* con el total, las completadas, las pendientes, el porcentaje completado y una barra de progreso.
3. **Pull-to-refresh:** deslizar la lista hacia abajo vuelve a descargar las tareas. También hay un botón de **actualizar** en la barra superior.
4. **Limpiar la búsqueda:** cuando hay texto en el buscador aparece una **X** para borrarlo de un toque.

**Cambios por archivo:**

| Archivo | Qué se hizo |
| ----- | ----- |
| `lib/providers/task_provider.dart` | Nuevo estado `_selectedUserId` con su método `setSelectedUser`, la lista `availableUsers` y los contadores `totalTasksCount`, `completedTasksCount`, `pendingTasksCount` y `completionProgress`. `visibleTasks` ahora también filtra por usuario. |
| `lib/screens/home_screen.dart` | Pasa de `StatelessWidget` a `StatefulWidget` para poder borrar el texto del buscador con un `TextEditingController`. Envuelve la lista en un `RefreshIndicator` y agrega el botón de actualizar, el de limpiar y los dos widgets nuevos. |
| `lib/widgets/task_summary_card.dart` (nuevo) | Tarjeta de resumen con `LinearProgressIndicator`. |
| `lib/widgets/user_filter_dropdown.dart` (nuevo) | Lista desplegable para elegir el usuario. |
| `test/task_provider_test.dart` | 2 pruebas nuevas: el filtro por usuario y el cálculo de las estadísticas. |

**Fragmento clave:** el filtro por usuario es una condición más dentro de `visibleTasks`. Si no hay usuario elegido (`null`), pasan todas las tareas; si hay uno, solo pasan las suyas:

```dart
.where((task) => _selectedUserId == null || task.userId == _selectedUserId)
```

Y el porcentaje de avance divide las completadas entre el total, cuidando no dividir entre cero:

```dart
double get completionProgress =>
    totalTasksCount == 0 ? 0.0 : completedTasksCount / totalTasksCount;
```

**Commits:**

| Commit | Mensaje |
| ----- | ----- |
| `0d21bf4` | feat(provider): agregar filtro por usuario y estadisticas de progreso en TaskProvider |
| `d28d55e` | feat(widgets): crear widgets TaskSummaryCard y UserFilterDropdown |
| `76db10d` | feat(home): integrar pull-to-refresh, filtro por usuario y resumen en HomeScreen |
| `e13a668` | test: agregar pruebas unitarias para filtro por usuario y estadisticas de progreso |

**Revisión:** el PR recibió una [revisión aprobada con 3 comentarios](https://github.com/andreslagm-max/App_Moviles/pull/3#pullrequestreview-6315731172) sobre líneas concretas del código:

1. Al deslizar para recargar, `loadTasks()` reemplaza la lista por la pantalla de carga y se ven dos indicadores seguidos. Se sugiere un método `refresh()` que no cambie `isLoading`.
2. El usuario elegido en el filtro se pierde al cerrar la app. Se sugiere guardarlo en `StorageService`, igual que el filtro de estado.
3. El resumen cuenta todas las tareas aunque haya filtros activos. Se sugiere calcularlo sobre `visibleTasks` o aclarar en el título que es un resumen general.

### PR #4 (calidad): manejo de errores y accesibilidad

- **Issue que resuelve:** [#2](https://github.com/andreslagm-max/App_Moviles/issues/2) — *Mejorar manejo de errores en ApiService y accesibilidad de componentes*.
- **Rama:** `fix/jmarmolejoecotec-errores-accesibilidad`
- **Tamaño:** 3 commits, 5 archivos, 190 líneas agregadas y 61 eliminadas.

**Qué mejora:**

1. **Errores más claros:** antes, `ApiService` repetía el mismo código en sus tres métodos y solo distinguía "la API no respondió 200". Ahora todas las peticiones pasan por una sola función privada, `_getJson`, que convierte los errores técnicos en mensajes comprensibles:

   | Error técnico | Qué significa | Mensaje nuevo |
   | ----- | ----- | ----- |
   | `SocketException` | No hay internet | *"Sin conexión a internet al cargar las tareas. Verifica tu red."* |
   | `TimeoutException` | La API tardó más de 10 segundos | *"Tiempo de espera agotado al cargar las tareas. Intenta de nuevo."* |
   | `FormatException` | La respuesta no es un JSON válido | *"Respuesta inválida del servidor al cargar las tareas."* |

   Además, revisa que la respuesta tenga la forma esperada: una lista para `/todos` y `/users`, y un objeto para `/users/{id}`.
2. **Accesibilidad:** agrega etiquetas `Semantics` para los lectores de pantalla (como TalkBack en Android), que leen en voz alta lo que hay en pantalla para personas con discapacidad visual. Por ejemplo, una tarjeta se lee como *"Tarea Enviar reporte de ventas de Guayaquil, asignada a Ervin Howell, estado Pendiente"*, y cada dato del detalle se anuncia con su nombre (*"Correo electrónico: …"*). Los filtros tienen descripciones como *"Mostrar tareas: pendientes"*.

**Cambios por archivo:**

| Archivo | Qué se hizo |
| ----- | ----- |
| `lib/services/api_service.dart` | Nueva función `_getJson` con el manejo de `SocketException`, `TimeoutException` y `FormatException`; los tres métodos la usan. |
| `lib/widgets/task_card.dart` | Etiqueta `Semantics` con el título, el responsable y el estado; el ícono de estado se anuncia como "Completada" o "Pendiente". |
| `lib/widgets/filter_bar.dart` | Etiqueta para el grupo de filtros y descripción en cada botón. |
| `lib/widgets/user_info_card.dart` | Cada dato del usuario se anuncia con su nombre (correo, teléfono, sitio web, ciudad, empresa). |
| `test/api_service_test.dart` | 3 pruebas nuevas: sin conexión, tiempo agotado y JSON inválido. |

**Fragmento clave:** un solo bloque `try` con varios `on`, uno por cada tipo de error. Así se evita repetir código y cada error recibe su propio mensaje:

```dart
try {
  final response = await _client.get(uri).timeout(_timeout);
  // ... revisa el código de estado y devuelve el JSON ...
} on SocketException {
  throw ApiException('Sin conexión a internet al cargar $resourceName. Verifica tu red.');
} on TimeoutException {
  throw ApiException('Tiempo de espera agotado al cargar $resourceName. Intenta de nuevo.');
} on FormatException {
  throw ApiException('Respuesta inválida del servidor al cargar $resourceName.');
}
```

**Commits:**

| Commit | Mensaje |
| ----- | ----- |
| `0dac33e` | fix(api): mejorar manejo de errores de red, timeout y JSON en ApiService |
| `81a698b` | refactor(accesibilidad): agregar Semantics y etiquetas descriptivas en widgets de tareas |
| `c06d844` | test: agregar pruebas de errores de red, timeout y formato JSON en ApiService |

**Revisión:** el PR recibió una [revisión aprobada con 2 comentarios](https://github.com/andreslagm-max/App_Moviles/pull/4#pullrequestreview-6315731453) sobre líneas concretas del código:

1. Los mensajes nuevos de `ApiService` todavía no llegan a la pantalla, porque `TaskProvider` muestra siempre su mensaje fijo. Se sugiere mostrar `e.message` cuando el error sea un `ApiException`.
2. En `TaskCard`, la etiqueta de `Semantics` se suma al texto del título y del subtítulo, y TalkBack podría leer la tarjeta dos veces. Se sugiere envolver esos textos en `ExcludeSemantics`.

### Verificación de los PR

Antes del merge (12 de diciembre de 2026) se descargó cada rama y se ejecutaron las mismas revisiones de la [sección 5, paso 8](#paso-8-revisar-la-calidad-y-correr-las-pruebas):

| Revisión | PR #3 | PR #4 | Los dos juntos |
| ----- | ----- | ----- | ----- |
| `flutter analyze` | *No issues found!* | *No issues found!* | *No issues found!* |
| `flutter test` | 12 de 12 pruebas pasan | 13 de 13 pruebas pasan | 15 de 15 pruebas pasan |
| Conflictos con `main` | Ninguno | Ninguno | Ninguno (cambian archivos distintos) |

Después del merge, la rama `main` también pasa `flutter analyze` sin problemas y las 15 pruebas.

### Requisitos de la rúbrica para cada PR

| Requisito | PR #3 | PR #4 |
| ----- | ----- | ----- |
| Issue con descripción | ✅ #1 | ✅ #2 |
| Rama `feature/<usuario>-<mejora>` o `fix/<usuario>-<mejora>` | ✅ | ✅ |
| 3 o más commits | ✅ 4 commits | ✅ 3 commits |
| Descripción y `Closes #<n>` en el PR | ✅ | ✅ |
| Capturas de antes y después en el PR | ⏳ La tabla está creada, faltan las imágenes | ⏳ Pendiente |
| 2 o más comentarios de revisión con sugerencias concretas | ✅ 3 comentarios | ✅ 2 comentarios |
| Merge a `main` | ✅ 12/12/2026 | ✅ 12/12/2026 |

### Aportes enviados a otros repositorios

Además de recibir PR, aporté al repositorio [CriptoTracker](https://github.com/jmarmolejoecotec/CriptoTracker) de Jonathan Marmolejo, una app de Flutter para seguir criptomonedas con la API de CoinGecko. Tengo permiso de escritura como colaborador.

| PR | Tipo | Issue | Rama | Commits | Estado |
| ----- | ----- | ----- | ----- | ----- | ----- |
| [#3 — feat: agregar menú para ordenar el listado del mercado](https://github.com/jmarmolejoecotec/CriptoTracker/pull/3) | Funcional | [#1](https://github.com/jmarmolejoecotec/CriptoTracker/issues/1) | `feature/andreslagm-max-ordenar-mercado` | 4 | Abierto, pendiente de revisión y merge |
| [#4 — fix: manejar ClientException en ServicioCoinGecko y agregar pruebas de los servicios](https://github.com/jmarmolejoecotec/CriptoTracker/pull/4) | Calidad | [#2](https://github.com/jmarmolejoecotec/CriptoTracker/issues/2) | `fix/andreslagm-max-errores-pruebas-servicios` | 3 | Abierto, pendiente de revisión y merge |

- **PR #3 (funcional):** agrega un menú **Ordenar** en la pantalla del mercado con 6 criterios: ranking, mayor y menor precio, mayor subida y mayor caída en 24 h, y nombre. El orden se combina con la búsqueda y con los filtros existentes. Pasa de 5 a 12 pruebas.
- **PR #4 (calidad):** corrige un error que mostraba en pantalla el texto técnico de `http.ClientException`, con la URL completa de la petición, y agrega pruebas para los dos servicios, que no tenían ninguna. Pasa de 5 a 15 pruebas.

Los dos PR incluyen descripción, tabla de archivos cambiados y la línea `Closes #n`. Las capturas de antes y después ya están tomadas; falta agregar las imágenes a la descripción de cada PR. Cambian archivos distintos, así que pueden integrarse en cualquier orden.

### Cómo proponer una mejora (paso a paso)

Este es el flujo que siguió `@jmarmolejoecotec` en el PR #3, y que sirve de guía para cualquier colaborador:

1. **Abrir un issue** en GitHub describiendo la mejora o el error. Ejemplo real: [#1](https://github.com/andreslagm-max/App_Moviles/issues/1).
2. **Crear una rama** con el formato `feature/<usuario>-<mejora>` (o `fix/<usuario>-<mejora>` si corrige un error):
   ```bash
   git checkout -b feature/jmarmolejoecotec-filtro-usuario-resumen-refresh
   ```
3. **Hacer commits pequeños** con el formato *Conventional Commits* (`tipo: descripción`), un commit por cada parte del trabajo:
   ```bash
   git add lib/providers/task_provider.dart
   git commit -m "feat(provider): agregar filtro por usuario y estadisticas de progreso en TaskProvider"
   ```
   Tipos más usados: `feat` (funcionalidad nueva), `fix` (corrección), `docs` (documentación), `test` (pruebas) y `refactor` (mejora interna sin cambiar el comportamiento). Lo que va entre paréntesis, como `(provider)`, indica qué parte del código se tocó.
4. **Subir la rama** a GitHub:
   ```bash
   git push -u origin feature/jmarmolejoecotec-filtro-usuario-resumen-refresh
   ```
5. **Abrir el pull request** con una descripción, capturas de antes y después y la línea `Closes #1`, que cierra el issue automáticamente al hacer el merge.
6. **Revisión:** el autor deja comentarios con sugerencias concretas, el colaborador las corrige con nuevos commits en la misma rama y, cuando todo está bien, el autor hace **merge** a `main`.

### Ideas de mejora abiertas para los compañeros

- Aplicar las sugerencias de la revisión de los PR #3 y #4: recargar sin ocultar la lista, guardar el filtro por usuario, mostrar en pantalla los mensajes de `ApiException` y evitar la doble lectura de TalkBack.
- Marcar tareas como completadas localmente.
- Compartir una tarea con otras apps.
- Modo sin conexión con la última lista descargada.
- Más pruebas del `TaskProvider` (búsqueda y favoritos).
- Un título más legible en el detalle de las tareas creadas en la app (hoy muestra el `id` largo).

*Pull-to-refresh* y las mejoras de accesibilidad con `Semantics` ya se integraron con los PR #3 y #4.

---

## 8. Uso de IA

Esta sección declara cómo se usó inteligencia artificial en el proyecto. Coincide con la declaración firmada que se entrega en el informe PDF.

### Herramienta

**Claude Code** (Anthropic), un asistente de programación con IA que puede leer y escribir código, ejecutar comandos y probar la app.

### Para qué se usó

1. **Versión inicial del proyecto:** modelos, servicios, `TaskProvider`, pantallas, widgets, pruebas automáticas y el primer borrador del README.
2. **Mejoras posteriores**, cada una con sus pruebas:
   - Elegir al responsable por nombre en el formulario de nueva tarea.
   - Mostrar el nombre del responsable en las tarjetas de la lista.
3. **Entorno de trabajo:** instalación de Flutter, del SDK de Android y del emulador; ejecución de la app y generación del APK.
4. **Datos de demostración y capturas:** creación de las tareas en español desde el formulario de la app en el emulador y toma de las capturas de este README.
5. **Documentación:** redacción de este README como guía paso a paso, incluida la descripción y la verificación (`flutter analyze` y `flutter test`) de los PR recibidos.
6. **Colaboración en este repositorio:** redacción de las revisiones (comentarios con sugerencias) de los PR #3 y #4, su merge, la publicación del APK en GitHub Releases y la regla de protección de `main`.
7. **Aportes a otro repositorio:** los 2 issues y los 2 PR enviados a [CriptoTracker](https://github.com/jmarmolejoecotec/CriptoTracker), con su código, sus pruebas y sus capturas (ver la [sección 7](#7-colaboración)).

### Prompts principales

Instrucciones a la IA:

#### Registro de Prompts Técnicos (Prompt Engineering Log)

##### 1. Arquitectura inicial e integración con API REST
> **Prompt:** "Actúa como un desarrollador Senior Frontend/Mobile. Inicializa la estructura base de la aplicación consumiendo los endpoints `/todos` y `/users` de la API REST de JSONPlaceholder. Implementa una capa de servicios desacoplada para las peticiones HTTP y maneja los estados de carga (*loading*) y error. Mantén exclusivamente JSONPlaceholder como fuente de datos para cumplir con los requerimientos del proyecto."

##### 2. Mapeo relacional y renderizado de componentes
> **Prompt:** "Implementa una función de mapeo relacional para cruzar el `userId` de cada registro con el endpoint `/users` de JSONPlaceholder. Actualiza el componente de tarjeta (*Card*) para renderizar dinámicamente el nombre completo (`name`) del usuario responsable en lugar de mostrar únicamente su ID numérico."

##### 3. Búsqueda, filtrado dinámico y gestión de favoritos
> **Prompt:** "Agrega una barra de búsqueda en tiempo real y un sistema de filtrado por estado (todas, pendientes y completadas) sobre la lista principal sin realizar peticiones redundantes a la API. Implementa además una vista de detalle por ítem y un estado persistente (usando almacenamiento local) para gestionar elementos marcados como favoritos."

##### 4. Formulario con selección de responsable por nombre
> **Prompt:** "Crea un componente de formulario para registrar nuevos elementos. Sustituye el campo de entrada manual de ID por un selector desplegable (*dropdown/select*) poblado dinámicamente con los nombres de los usuarios obtenidos de JSONPlaceholder, y guarda internamente el `userId` del usuario elegido. Las tareas nuevas se guardan en el almacenamiento local del dispositivo, no se envían a la API."

##### 5. Ejecución y verificación en entorno virtualizado (Android Emulator)
> **Prompt:** "Configura el entorno necesario y ejecuta la aplicación tanto en el navegador web como dentro de un entorno virtualizado (Android Emulator) para verificar que compile y se renderice correctamente, y toma capturas de cada pantalla, incluidos los estados de carga, error y persistencia."


### Gestión técnica y auditoría del desarrollo asistido por IA

- **Definición de requerimientos funcionales:** Establecí los requerimientos y los *prompts* de contexto para implementar el mapeo relacional del responsable por nombre, su renderizado en los componentes de tarjeta, mantener la integración con la API REST de JSONPlaceholder (conforme a los criterios de evaluación) y la captura de evidencia en un entorno virtualizado (Android Emulator). La arquitectura por capas (modelos, servicios, `TaskProvider`, pantallas y widgets) proviene de la versión inicial generada con IA.
- **Revisión funcional:** Revisé el funcionamiento de la app en el navegador y en el emulador móvil: listado, búsqueda, filtrado, vista de detalle, favoritos y formularios. La ejecución de las pruebas automáticas, la verificación de los PR y la toma de capturas las realizó el asistente de IA.
- **Administración de control de acceso:** Configuré los permisos y añadí al colaborador en el repositorio remoto a través de GitHub.
- **Aprobación e integración:** Aprobé cada cambio generado por la IA a partir de su resumen antes de subirlo al repositorio remoto. Algunas acciones las autoricé en bloque: las revisiones y el merge de los PR #3 y #4, la publicación del APK, la protección de `main` y los aportes a CriptoTracker.
- **Flujo de trabajo *Human-in-the-Loop*:** La generación del código fuente fue delegada al asistente de IA mediante instrucciones iterativas. Mi rol se centró en decidir qué construir, definir criterios de aceptación, revisar el resultado y aprobar los cambios.

### Trazabilidad de commits asistidos por IA

**El 100 % de mis commits** en este repositorio, desde el *commit* inicial (`c26861b`), fue desarrollado mediante generación asistida por IA bajo mi supervisión y publicado desde mi cuenta de GitHub. Los 7 commits de los PR #3 y #4 son de Jonathan Marmolejo (`@jmarmolejoecotec`) y no forman parte de esta declaración. Mis commits pueden revisarse con:

```bash
git log --oneline --author="andreslagm-max"
```

### Declaración

> Declaro que la información de esta sección es verdadera y coincide con la declaración firmada del informe PDF.
>
> **Autor:** Luis Andrés García Mendoza · **Usuario de GitHub:** `@andreslagm-max` · **Fecha:** 12 de diciembre de 2026

---

## 9. Enlaces

- Repositorio: https://github.com/andreslagm-max/App_Moviles
- APK: [Gestor de Tareas v1.0.0 en GitHub Releases](https://github.com/andreslagm-max/App_Moviles/releases/tag/v1.0.0)
- Video demo (2–3 min): opcional. La rúbrica pide el APK **o** un video, y el APK ya está publicado.
