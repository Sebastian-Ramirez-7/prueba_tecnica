# Directorio de usuarios

App en Flutter que lista los usuarios de
[JSONPlaceholder](https://jsonplaceholder.typicode.com/users) y muestra el
detalle de cada uno.

## Cómo correrlo

Requiere Flutter 3.47 o más reciente (usa `package:material_ui`).

```bash
flutter pub get
flutter run
flutter test
```

## Qué incluye

- Lista con `ListView.builder` (nombre y email), ordenada y agrupada por letra.
- Carga con skeleton y error con botón **Reintentar**.
- Pantalla de detalle con contacto, empresa y dirección; tocar un dato lo copia.
- Buscador por nombre (sin distinguir mayúsculas) que resalta la coincidencia.
- Pull-to-refresh, también desde el estado de error o de lista vacía.
- Tema claro y oscuro.
- Pruebas: modelo, repositorio (con `MockClient`), filtro y widgets.

## Estructura

```
lib/
  models/user.dart              User y Address con fromJson
  data/user_repository.dart     Llamada HTTP y manejo de errores
  state/users_providers.dart    Providers de Riverpod (lista, búsqueda, filtro)
  ui/                           Pantallas y widgets
test/
```

## Decisiones

### ¿Por qué Riverpod y no Provider (o Bloc)?

- **Los tres estados vienen resueltos.** `AsyncNotifier` expone un
  `AsyncValue` (cargando / error / datos) y la UI hace `.when(...)`. Con
  Provider + `ChangeNotifier` tendría que mantener a mano `isLoading`, `error`
  y `users`, y acordarme de llamar `notifyListeners()` en cada cambio.
- **Estado derivado sin código extra.** La lista filtrada es un provider que
  observa la lista y el texto de búsqueda; si cambia cualquiera de los dos se
  recalcula solo. Con Provider eso sería un `ProxyProvider` o lógica dentro
  del mismo `ChangeNotifier`.
- **No depende del árbol de widgets.** Los providers se declaran fuera de la
  UI, así que no hay `ProviderNotFoundException` por leer en el contexto
  equivocado, y se pueden probar con un `ProviderContainer` sin montar widgets.
- **Inyección en pruebas.** `overrideWithValue` cambia el repositorio real por
  uno falso en una línea, tanto en pruebas unitarias como de widgets.
- **Bloc** también lo resuelve bien, pero para una pantalla con una sola
  petición los eventos y estados explícitos agregan más código del que aporta.

En Riverpod 3 los providers que fallan se reintentan solos; lo desactivé en
el `ProviderScope` para que el reintento dependa del botón.

### ¿Por qué http y no dio?

- **Es una sola petición GET.** `http` es el paquete oficial del equipo de
  Dart, es pequeño y cubre esto sin configuración.
- **Pruebas sin dependencias extra.** `package:http/testing` trae
  `MockClient`, con el que simulo 200, 500, JSON roto, falta de conexión y
  timeout sin usar mockito ni un adaptador.
- **Lo que aporta dio no se usa aquí:** interceptores, refresh de tokens,
  cancelación, reintentos, subida de archivos con progreso. El timeout lo
  resuelve `Future.timeout`.
- **Cambiarlo después es barato.** Toda la red vive en `UserRepository`; si la
  app creciera con autenticación o muchos endpoints, pasaría a dio tocando
  solo esa clase.

### Otras decisiones

**El repositorio recibe el `http.Client`.** Así en las pruebas se inyecta un
`MockClient` y no se hace ninguna llamada real.

**Errores con mensaje para el usuario.** El repositorio convierte timeout, falta
de conexión, status distinto de 200 y JSON inválido en una
`UserRepositoryException` con un texto que la UI puede mostrar tal cual. La
petición tiene un timeout de 10 segundos para que el loader no se quede girando.

**`fromJson` tolerante.** Solo `id` es obligatorio. Si falta `company` u otro
campo de texto, se usa un string vacío y el detalle muestra "No disponible".
Un usuario incompleto no debería tumbar toda la lista.

**Reintentar vs. refrescar.** "Reintentar" regresa al loader porque no hay nada
que mostrar. Pull-to-refresh conserva la lista mientras carga y, si falla,
avisa con un SnackBar sin borrar lo que ya estaba en pantalla.

**Permiso de internet en Android.** Agregado en el `AndroidManifest.xml`
principal; sin él, el build de release no puede hacer la petición.

## Diseño y UX

La idea visual es una libreta de direcciones: fondo tipo papel, nombres en
serif (Fraunces) y texto en Instrument Sans, con un verde profundo como único
acento. Las fuentes van incluidas en `assets/fonts` (licencia OFL) para no
agregar paquetes.

- **Skeleton en lugar de spinner.** Muestra la forma de la lista mientras
  carga, así el cambio a datos no salta.
- **Letras A–Z y orden alfabético.** Es un directorio; ordenar ignora títulos
  como "Mrs." para que Dennis Schulist quede en la D.
- **Búsqueda.** Contador "3 de 10", resaltado de la coincidencia, botón para
  limpiar, el teclado se cierra al hacer scroll y el estado vacío ofrece
  "Limpiar búsqueda".
- **Errores.** Título claro, causa concreta y una sola acción. Si falla un
  pull-to-refresh, la lista se queda y el SnackBar ofrece reintentar.
- **Detalle.** Encabezado tipo tarjeta de contacto con el color del avatar
  (cada usuario conserva el suyo). Como solo se permiten `http` y el gestor
  de estado, en lugar de abrir mail/teléfono cada dato se copia al tocarlo,
  con vibración ligera y confirmación.
- **Accesibilidad.** Encabezados marcados para lectores de pantalla, tooltips
  en los íconos y áreas táctiles de 48 px.

## Con más tiempo

- Caché local para mostrar la última lista sin conexión.
- Búsqueda sin acentos y también por email o empresa.
- Abrir email, teléfono y sitio web con `url_launcher` (hoy se copian).

---

Usé claude como apoyo en tareas repetitivas (casos de prueba y
boilerplate de widgets), para decorar y formalizar la documentacion(Este doc).