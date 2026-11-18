# Skala

Aplicación móvil Flutter para la gestión de materiales en obras de construcción. Permite consultar obras asignadas, revisar remisiones de entrega y registrar la recepción de materiales mediante listado o escaneo de códigos.

## Funcionalidades

- **Autenticación** — inicio de sesión con persistencia local de la sesión.
- **Menú principal** — acceso al módulo de obras y cierre de sesión.
- **Listado de obras** — consulta de proyectos con búsqueda y filtrado por fecha.
- **Submenú por obra** — acciones contextuales según la obra seleccionada:
  - **Recibe** — listado de remisiones, filtrado y confirmación de materiales recibidos.
  - **Instalar** — módulo previsto para registrar instalaciones (en desarrollo).
- **Escáner** — lectura de códigos de barras/QR para localizar una remisión.
- **Info estructura** — detalle básico de la remisión encontrada.

## Requisitos

- [Flutter SDK](https://docs.flutter.dev/get-started/install) compatible con Dart `^3.10.7`
- Dispositivo o emulador con cámara (para el módulo de escaneo)

## Instalación

```bash
git clone <url-del-repositorio>
cd skala
flutter pub get
```

## Ejecución

```bash
# Listar dispositivos disponibles
flutter devices

# Ejecutar en el dispositivo seleccionado
flutter run
```

Para una plataforma concreta:

```bash
flutter run -d android
flutter run -d ios
```

## Estructura del proyecto

El código sigue una arquitectura por capas con dependencias hacia el dominio:

```text
lib/
  main.dart              # Punto de entrada
  app/                   # Bootstrap y enrutamiento (GoRouter)
  core/                  # Utilidades transversales (logger, errores, extensiones)
  domian/                # Entidades y contratos de repositorios
    entities/
    repositories/
  aplication/            # Casos de uso
    auth/
    obras/
    remisiones/
  data/                  # Fuentes de datos e implementaciones de repositorios
    auth/
    obras/
  presentation/          # UI: páginas, controllers, widgets y utilidades de presentación
    page/
    controller/
    widgets/
    theme/
    utils/
```

## Navegación

| Ruta | Pantalla |
|------|----------|
| `/login` | Inicio de sesión |
| `/menu` | Menú principal |
| `/listado_obras` | Listado de obras |
| `/submennu_obra` | Submenú de una obra |
| `/listado_remision` | Remisiones de una obra |
| `/scaner` | Escáner de códigos |
| `/info_estructura` | Detalle de remisión |

Las rutas privadas redirigen a `/login` si no hay sesión guardada.

## Dependencias principales

| Paquete | Uso |
|---------|-----|
| `go_router` | Navegación declarativa |
| `mobile_scanner` | Escaneo de códigos de barras y QR |
| `shared_preferences` | Persistencia de sesión local |
| `intl` | Formato de fechas en español |

## Estado actual

- Los datos de autenticación, obras y remisiones se sirven desde **fuentes mock** en `data/`.
- La interfaz está en **español** y usa **Material 3**.
- El módulo **Instalar** aún no tiene flujo implementado.

## Pruebas y análisis

```bash
flutter test
flutter analyze
```

## Licencia

Proyecto privado (`publish_to: 'none'`).
