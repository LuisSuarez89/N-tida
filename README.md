# nítida

Prototipo multiplataforma en Flutter para solicitar y gestionar servicios de aseo a domicilio. La aplicación funciona sin backend: permite iniciar sesión o registrarse en modo demostración, crear solicitudes, consultar servicios y enviar solicitudes de reprogramación o cancelación.

## Requisitos

- Flutter estable (el proyecto se preparó con Flutter 3.41.5 y Dart 3.11.3).
- Chrome para ejecutar y probar la versión web.

## Ejecutar en navegador

```bash
flutter pub get
flutter run -d chrome
```

## Compilar la versión web

```bash
flutter build web --release
```

Los archivos compilados quedan en `build/web`.

## Probar el flujo

1. En el acceso puedes usar `hola@nitida.co` / `aseo2026` o cualquier correo y contraseña válidos.
2. También puedes crear una cuenta de demostración desde **Regístrate**.
3. En **Solicitar servicio**, completa los datos del inmueble y la programación; la disponibilidad y el valor quedan pendientes de confirmación manual.
4. En **Mis servicios**, consulta el detalle, solicita una nueva fecha u horario o pide la cancelación. Los servicios no se eliminan directamente.
5. Las solicitudes se guardan en el almacenamiento local del navegador/dispositivo. El perfil de demostración dura hasta cerrar sesión.

## Estructura

- `lib/core`: nombre de marca y tema Material 3.
- `lib/models`: perfil y solicitud de servicio.
- `lib/data/app_controller.dart`: estado local y persistencia, preparado para sustituirlo por un repositorio conectado a backend.
- `lib/features/auth`: acceso, registro y recuperación simulada.
- `lib/features/customer`: inicio, navegación adaptativa y perfil.
- `lib/features/booking`: formulario y confirmación de solicitud.
- `lib/features/services`: listado, detalle, reprogramación y cancelación.

Android e iOS se pueden preparar con las plataformas generadas por Flutter; las pantallas y el estado compartido no dependen de la web.

## Validar

```bash
flutter analyze
flutter test
```
