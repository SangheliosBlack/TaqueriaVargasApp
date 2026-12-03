# Instrucciones de arquitectura para GitHub Copilot

## Alcance

Estas reglas aplican a toda nueva feature Flutter/Dart dentro de este repositorio. Las features existentes pueden conservar compatibilidad temporal, pero cualquier código nuevo debe seguir estas convenciones.

## Arquitectura obligatoria por feature

Organiza cada feature por capas:

```text
lib/features/<feature>/
├── application/
│   ├── providers/
│   └── use_cases/
├── data/
│   ├── data_sources/
│   ├── dtos/
│   ├── mappers/
│   └── repositories/
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── states/
└── presentation/
    ├── controllers/
    ├── screens/
    └── widgets/
```

Usa archivos barrel (`data.dart`, `domain.dart`, `application.dart`, `presentation.dart`) cuando la feature ya utilice ese patrón.

## Dirección de dependencias

Respeta esta dirección:

```text
presentation → application → domain
data → domain
```

- `domain` no debe importar DTOs, Dio, Riverpod, widgets, rutas ni clientes HTTP.
- `domain` debe contener entidades y contratos abstractos.
- `data` contiene implementaciones HTTP/locales, DTOs y mappers.
- `application` contiene casos de uso y composición de dependencias.
- `presentation` consume controllers/providers y entidades, nunca data sources ni DTOs.

## Contrato de resultados: `Either`

Todo método nuevo que pueda fallar debe devolver un `Result<T>` y nunca exponer excepciones HTTP hacia las capas superiores:

```dart
typedef Result<T> = Either<Failure, T>;
```

Usa `Left<Failure>` para errores y `Right<T>` para resultados exitosos.

Ejemplos:

```dart
Future<Result<OrderEntity>> createOrder({
  required CreateOrderRequestEntity request,
});

Future<Result<List<ProductEntity>>> fetchProducts();
```

Si `Result` o `Failure` todavía no existen en una zona compartida, créalos en `lib/core` antes de implementar la feature y reutilízalos en todas las capas.

Define fallos tipados, por ejemplo:

```dart
sealed class Failure {
  final String message;

  const Failure(this.message);
}

class DataFailure extends Failure {
  const DataFailure(super.message);
}

class DomainFailure extends Failure {
  const DomainFailure(super.message);
}

class UnknownFailure extends Failure {
  const UnknownFailure(super.message);
}
```

No uses `DataState`, `DioException` o DTOs en contratos nuevos de dominio. Mantén compatibilidad con código legado únicamente cuando una migración completa no sea parte de la tarea.

## Data sources

Un data source debe:

- Ejecutar llamadas HTTP, almacenamiento local o Remote Config.
- Convertir respuestas externas a DTOs.
- Validar tipos y estructura de la respuesta.
- Convertir errores conocidos a `Left(DataFailure(...))`.
- Convertir errores inesperados a `Left(UnknownFailure(...))`.
- Nunca devolver datos crudos de la API.
- Nunca lanzar un error que el repositorio o controller deba interpretar como flujo normal.

Ejemplo:

```dart
Future<Result<OrderDto>> createOrder({
  required CreateOrderRequestEntity request,
}) async {
  try {
    final response = await httpClient.post(
      path: '/sale/open',
      data: request.toJson(),
    );

    if (response.statusCode != 201) {
      return Left(
        DataFailure(
          response.statusMessage ?? 'No fue posible crear la orden',
        ),
      );
    }

    return Right(OrderDto.fromJson(response.data));
  } on DioException catch (error) {
    return Left(
      DataFailure(error.message ?? 'Error de comunicación'),
    );
  } catch (error) {
    return Left(UnknownFailure(error.toString()));
  }
}
```

## Repositories

El repositorio es el límite entre infraestructura y dominio:

```text
DataSource → DTO
Repository → Entity
```

El contrato del repositorio debe devolver entidades de dominio:

```dart
abstract interface class OrdersRepository {
  Future<Result<OrderEntity>> createOrder({
    required CreateOrderRequestEntity request,
  });
}
```

La implementación debe usar `fold` para propagar errores y mapear DTOs:

```dart
final result = await remoteDataSource.createOrder(request: request);

return result.fold(
  (failure) => Left(failure),
  (dto) => Right(OrderMapper.toEntity(dto: dto)),
);
```

Nunca expongas DTOs desde `domain` ni desde la API pública del repositorio.

## Mappers y DTOs

- Los DTOs representan JSON o contratos externos.
- Las entidades representan el modelo de negocio.
- La conversión debe estar en mappers o métodos `toEntity` claramente ubicados en `data`.
- No construyas entidades directamente desde widgets.
- No uses `Map<String, dynamic>` como modelo que atraviese toda la aplicación.

## Use cases

Cada acción de negocio debe tener un caso de uso con una sola responsabilidad:

```dart
class CreateOrderUseCase {
  final OrdersRepository repository;

  const CreateOrderUseCase(this.repository);

  Future<Result<OrderEntity>> call({
    required CreateOrderRequestEntity request,
  }) {
    return repository.createOrder(request: request);
  }
}
```

Usa nombres consistentes: `Create...UseCase`, `Fetch...UseCase`, `Get...UseCase`, `Update...UseCase`, `Delete...UseCase`. No introduzcas nombres con errores como `Crease...`.

## Estado y Riverpod

Usa un controller o notifier por feature y un estado inmutable:

```dart
@Riverpod(keepAlive: true)
class OrdersController extends _$OrdersController {
  @override
  OrdersState build() => const OrdersState();
}
```

El controller debe:

- Coordinar casos de uso.
- Exponer loading, datos y error a la UI.
- Consumir `Result` mediante `fold`.
- Limpiar errores al iniciar una nueva operación.
- Evitar que la UI conozca repositorios o clientes HTTP.
- Evitar construir DTOs.

Ejemplo:

```dart
final result = await useCase(request: request);

result.fold(
  (failure) {
    state = state.copyWith(
      isLoading: false,
      errorMessage: failure.message,
    );
  },
  (entity) {
    state = state.copyWith(
      isLoading: false,
      entity: entity,
      errorMessage: '',
    );
  },
);
```

Para operaciones concurrentes que puedan devolver respuestas obsoletas, utiliza un identificador de solicitud o cancela la petición anterior antes de actualizar el estado.

## Presentación

- Las pantallas y widgets deben consumir controllers/providers.
- No llames APIs directamente desde widgets.
- No muestres mensajes usando variables fuera de alcance.
- Los mensajes de éxito y error deben derivarse del resultado de la operación o del estado.
- No muestres un mensaje de creación desde un botón que solamente edita.
- Verifica `context.mounted` después de un `await` antes de usar `BuildContext`.

## Inyección de dependencias

Registra las implementaciones con Riverpod:

```dart
final ordersRepositoryProvider = Provider<OrdersRepository>((ref) {
  return OrdersRepositoryImpl(
    remoteDataSource: ref.read(ordersRemoteDataSourceProvider),
  );
});
```

La capa de composición puede conocer implementaciones concretas; el dominio no.

## Autenticación, sesión y navegación

Los flujos de login, restauración de sesión, logout y redirección deben seguir un único estado global de autenticación, equivalente al patrón de `TresgaApp`.

### Estado de autenticación

Mantén un estado explícito con estos estados mínimos:

```dart
enum AuthenticationStatus {
  checking,
  authenticated,
  notAuthenticated,
}
```

Al iniciar la aplicación, el estado debe ser `checking`. El servicio de autenticación debe:

- Leer el token desde el almacenamiento local.
- Cambiar a `authenticated` únicamente cuando exista un token válido.
- Cambiar a `notAuthenticated` cuando no exista token o la sesión haya expirado.
- Guardar el token después de un login exitoso.
- Eliminar el token durante logout.
- Notificar cada cambio de estado.

La persistencia debe estar encapsulada en un servicio de autenticación, no en widgets ni en rutas:

```dart
Future<AuthenticationStatus> checkAuthenticationStatus();
Future<void> authenticate(String token);
Future<void> logout();
```

### Respuesta de login

El login debe usar `Result<T>` y devolver un modelo de sesión o usuario, nunca una respuesta HTTP cruda:

```dart
Future<Result<AuthUserEntity>> login({
  required LoginParams params,
});
```

El flujo de éxito debe ser:

```text
LoginUseCase
  → Right(AuthUserEntity/session)
  → guardar token
  → cargar usuario actual
  → actualizar AuthenticationStatus.authenticated
  → GoRouter redirige según rol
```

El flujo de error debe ser:

```text
LoginUseCase
  → Left(Failure)
  → mantener la sesión como no autenticada
  → actualizar error del estado de login
  → permanecer en login
```

No marques al usuario como autenticado antes de guardar el token y cargar los datos mínimos necesarios del usuario.

### Router y refresh de sesión

El `GoRouter` debe:

- Iniciar en `SplashScreen`.
- Usar `refreshListenable` conectado a un `ChangeNotifier` que escuche `AuthenticationStatus`.
- Ejecutar `redirect` de forma centralizada.
- No depender de navegación manual desde cada pantalla para proteger rutas.
- Mostrar una pantalla de fallback y registrar la ruta cuando no exista.

El notifier del router debe escuchar cambios de autenticación y llamar a `notifyListeners()`:

```dart
class AppRouterNotifier extends ChangeNotifier {
  AuthenticationStatus _authenticationStatus =
      AuthenticationStatus.checking;

  AuthenticationStatus get authenticationStatus => _authenticationStatus;

  void updateAuthenticationStatus(AuthenticationStatus status) {
    _authenticationStatus = status;
    notifyListeners();
  }
}
```

El router debe recibirlo así:

```dart
GoRouter(
  initialLocation: SplashScreen.path,
  refreshListenable: appRouterNotifier,
  redirect: (context, state) {
    // Redirecciones centralizadas.
  },
);
```

### Reglas de redirección

Implementa las reglas en este orden:

1. Si el estado es `checking`, solo permite la ruta de splash; cualquier otra ruta debe redirigir a `SplashScreen.path`.
2. Si el estado es `notAuthenticated`, permite únicamente las rutas públicas y login.
3. Si un usuario no autenticado intenta entrar a una ruta protegida, redirige a login conservando la ruta original:

```dart
Uri(
  path: LoginScreen.path,
  queryParameters: {'redirect': state.uri.toString()},
).toString();
```

4. Si el estado es `authenticated` y el usuario entra a login, redirige a la ruta indicada en `redirect`.
5. Si el usuario autenticado entra a `/`, redirige a su pantalla inicial según rol.
6. Si una ruta requiere permisos y el usuario no los tiene, redirige a `ForbiddenScreen.path`.
7. No redirijas por rol hasta que el usuario actual haya sido cargado.

Ejemplo base:

```dart
redirect: (context, state) {
  final status = appRouterNotifier.authenticationStatus;
  final location = state.uri.toString();
  final isLoginRoute = location == LoginScreen.path;
  final isPublicRoute =
      location == SplashScreen.path || location == HiScreen.path;

  if (status == AuthenticationStatus.checking) {
    return isPublicRoute ? null : SplashScreen.path;
  }

  if (status == AuthenticationStatus.notAuthenticated) {
    if (location == SplashScreen.path) {
      return LoginScreen.path;
    }

    if (isPublicRoute || isLoginRoute) {
      return null;
    }

    return Uri(
      path: LoginScreen.path,
      queryParameters: {'redirect': location},
    ).toString();
  }

  if (status == AuthenticationStatus.authenticated) {
    if (location == '/') {
      return homeRouteForCurrentUser();
    }

    if (isLoginRoute) {
      return state.uri.queryParameters['redirect'] ??
          homeRouteForCurrentUser();
    }
  }

  return null;
}
```

### Splash screen

La splash es responsable de mostrar carga mientras se ejecuta `checkAuthenticationStatus()`. No debe decidir por sí sola todas las rutas; debe actualizar el estado de autenticación y permitir que `GoRouter.redirect` realice la navegación.

Evita navegar manualmente desde la splash cuando la única razón sea el estado de autenticación. La navegación debe reaccionar al cambio de estado mediante `refreshListenable`.

### Logout

El logout debe:

1. Eliminar el token del almacenamiento.
2. Limpiar usuario y datos privados del estado.
3. Cambiar a `AuthenticationStatus.notAuthenticated`.
4. Permitir que el router redirija a login.

Los widgets pueden invocar una acción de logout del controller o servicio, pero no deben decidir manualmente qué rutas protegidas cerrar ni duplicar las reglas del router.

### Guards y permisos

Los permisos deben resolverse en un único helper del router o guard reutilizable:

```dart
Permission? permissionForPath(String location);
```

No dupliques verificaciones de roles en cada widget. Un widget puede ocultar una acción por UX, pero el router/guard debe ser la autoridad para proteger la ruta.

## Validación y pruebas

Para cada feature nueva, agrega pruebas para:

- Respuesta exitosa del data source.
- Error HTTP convertido a `Left`.
- Error de parsing convertido a `Left`.
- Mapeo DTO → entidad.
- Caso de uso que propaga `Left` y `Right`.
- Controller que actualiza loading, datos y error.
- Validaciones de entrada y respuestas vacías.
- Login exitoso que guarda token y autentica al usuario.
- Login fallido que devuelve `Left(Failure)` y conserva la ruta de login.
- Restauración de sesión con token y sin token.
- Logout que elimina token y cambia a `notAuthenticated`.
- Redirección de rutas protegidas a login con `redirect`.
- Redirección posterior al login a la ruta original.
- Redirección por rol y permisos.
- Estado `checking` que mantiene al usuario en splash.

Después de cambios Dart/Flutter:

1. Ejecuta formateo.
2. Ejecuta análisis estático.
3. Ejecuta las pruebas relacionadas.
4. Si el entorno Flutter está disponible, ejecuta hot reload o hot restart.

No ocultes errores con `catch` amplios sin convertirlos a un `Failure` explícito. No uses `as any`, casts innecesarios, valores de prueba, `Future.delayed` para simular APIs ni secretos en el código.

## Diseño obligatorio de modales

Todo modal nuevo o rediseñado debe seguir el patrón visual del diálogo de detalle de mesa implementado en `lib/features/table_management/presentation/screens/table_management_screen.dart`:

- Usar `Dialog` con fondo blanco, bordes redondeados, elevación sutil y `surfaceTintColor` transparente.
- Incluir un encabezado con icono, título, subtítulo contextual y botón de cierre.
- Mostrar una tarjeta principal de resumen con degradado usando el color primario de la aplicación.
- Organizar la información en secciones con tarjetas informativas, iconos y etiquetas claras.
- Mantener acciones explícitas en la parte inferior, con botones primarios y secundarios diferenciados.
- Garantizar contraste accesible: ningún texto o valor debe usar un color claro sobre fondo blanco.
- Respetar límites de ancho y alto, padding consistente y comportamiento responsive para escritorio, tablet y móvil.

## Estilo de listas desplegables

Las nuevas listas de opciones y selectores deben reutilizar el patrón visual de
la selección de forma de mesa:

- Preferir `DropdownButton2` cuando se necesite controlar la posición del popup.
- Usar campos compactos con bordes redondeados y popup separado debajo del campo.
- Mantener una sombra tenue y desactivar hover, focus y splash cuando no aporten
  información funcional.
- Usar el color principal para la opción seleccionada, con texto blanco y el
  fondo aplicado a toda la fila.
- Mantener las opciones no seleccionadas con fondo neutro, texto oscuro y
  tipografía Poppins.
- Evitar anchos o alturas infinitas; respetar el mínimo interactivo de Flutter
  y validar el selector con `flutter analyze`.
