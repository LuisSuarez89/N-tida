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

## Despliegue automático en GitHub Pages

El workflow de GitHub Actions publica la aplicación en [https://luisSuarez89.github.io/N-tida/](https://luisSuarez89.github.io/N-tida/) después de cada push a la rama `main`. Antes de desplegar, instala Flutter estable 3.41.5, obtiene las dependencias, ejecuta `flutter analyze` y `flutter test`, y compila en modo release con la ruta base `/N-tida/`. Si falla una comprobación o la compilación, no se publica el artefacto.

También puedes iniciar un despliegue manual desde **Actions** → **Deploy Flutter Web to GitHub Pages** → **Run workflow**, seleccionando la rama `main`.

Para el primer despliegue, el propietario debe habilitar Pages en GitHub:

1. Ir a **Settings** del repositorio.
2. Entrar en **Pages**.
3. En **Build and deployment**, seleccionar **Source: GitHub Actions**.
4. Guardar los cambios.

El resultado y los logs de cada ejecución se consultan en la pestaña **Actions** del repositorio. El despliegue publicado también aparece en **Settings** → **Pages** → **Visit site**.

## Probar el flujo

1. En el acceso puedes usar `hola@nitida.co` / `aseo2026` o cualquier correo y contraseña válidos.
2. También puedes crear una cuenta de demostración desde **Regístrate**.
3. En **Mi perfil**, agrega tantos inmuebles como necesites. Después, en **Solicitar servicio**, selecciona uno de la lista y completa la programación; la disponibilidad y el valor quedan pendientes de confirmación manual.
4. En **Mis servicios**, consulta el detalle, solicita una nueva fecha u horario o pide la cancelación. Los servicios no se eliminan directamente.
5. Las solicitudes e inmuebles se guardan en el almacenamiento local del navegador/dispositivo; los inmuebles se asocian al correo de la cuenta. El perfil de demostración dura hasta cerrar sesión.

## Estructura

- `lib/core`: nombre de marca y tema Material 3.
- `lib/models`: perfil, inmueble y solicitud de servicio.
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
