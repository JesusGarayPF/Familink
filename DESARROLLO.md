# Desarrollo

App Flutter en `app/`, Android primero.

## Herramientas instaladas

| Qué | Dónde |
| --- | --- |
| Flutter 3.50.1 (Dart 3.14) | `C:\dev\flutter` |
| Android SDK (platform-tools, Android 36, build-tools 36) | `C:\dev\android-sdk` |
| JDK 21 (el de Android Studio) | `C:\Program Files\Android\Android Studio1\jbr` |

## La ruta con tilde

Las herramientas de Dart y Android fallan con rutas que tienen caracteres
no ASCII (la «ú» de `Jesús`). Por eso se compila desde una unidad virtual
`R:` que apunta a esta carpeta. Hay que crearla una vez por sesión de Windows:

```powershell
subst R: "%USERPROFILE%\Desktop\RedSocialFamiliar"
```

## Lanzador

Doble clic en `Lanzador Familia.lnk` (raíz del proyecto): abre la app en el
emulador, la versión de escritorio (nodo/servidor) o las dos. Con la casilla
«Recompilar» incluye los últimos cambios del código. El script está en
`herramientas/lanzador.ps1` (`-Prueba` comprueba rutas sin abrir nada).

## Compilar y ejecutar

```powershell
cd R:\app
$env:JAVA_HOME = "C:\Program Files\Android\Android Studio1\jbr"
C:\dev\flutter\bin\flutter.bat build apk --debug
```

El APK queda en `app\build\app\outputs\flutter-apk\app-debug.apk`.

Con un móvil conectado por USB (depuración USB activada) o un emulador:

```powershell
C:\dev\flutter\bin\flutter.bat run
```

Tras cambiar las tablas de `lib/data/database.dart`, regenera el código:

```powershell
C:\dev\flutter\bin\flutter.bat pub run build_runner build --delete-conflicting-outputs
```

## Estructura

| Carpeta | Contenido |
| --- | --- |
| `lib/data/database.dart` | Modelo de datos (Drift/SQLite), igual que en el documento de alcance |
| `lib/data/repository.dart` | Todas las lecturas y escrituras |
| `lib/data/file_store.dart` | Originales sin recomprimir, miniaturas, fecha EXIF y hash |
| `lib/sync/` | Sincronización, cifrado, servidor del PC (`node_server.dart`) y conexión con el relevo (`relay_link.dart`) |
| `../relevo/` | El relevo compartido: un Cloudflare Worker (JavaScript) |
| `lib/ui/` | Pantallas: Inicio, Recuerdos, Calendario, Familia |

## Relevo (conexión desde fuera de casa)

Un único relevo para todas las familias, en el plan gratuito de Cloudflare
(Workers + Durable Objects, 100 000 peticiones al día). Está en `relevo/`.

- El PC de cada familia abre desde casa un WebSocket a
  `<relevo>/n/<id del PC>/conectar` y lo mantiene (ping cada 30 s,
  reconexión sola). No hay que abrir puertos.
- Los móviles añaden `<relevo>/n/<id del PC>` a las direcciones de ese PC
  (la publica el propio PC en la tabla `nodes`). Prueban antes las de casa
  con un `GET /hola` de 3 s y, si no responden, usan el relevo.
- Todo va cifrado con la clave de la familia; el relevo no la conoce ni
  guarda nada. La primera conexión de un PC deja la huella de su
  contraseña (HMAC de la clave de la familia con el id del PC) y desde
  entonces nadie más puede ocupar su hueco.
- `<relevo>/unirse#FAMILIA1-…` es la página a la que lleva el QR si el móvil
  no tiene la app. El código va tras `#`: nunca sale del móvil.
- Mensajes troceados en 256 KiB; formato en `relevo/src/protocolo.js` y
  `app/lib/sync/relay_protocol.dart` (las dos pruebas comparten un vector).

Publicado en `https://familia-relevo.jesus-garay-f.workers.dev` (cuenta de
Cloudflare de Jesús), que es `defaultRelayUrl` en `lib/sync/sync_store.dart`.
Para volver a publicarlo tras un cambio: doble clic en `relevo\publicar.cmd`.
Se puede cambiar a mano en el PC: Familia → Dispositivos y servidores →
Conexión desde fuera de casa → lápiz.

El APK y el instalador de PC para la página de descarga se suben a las
Releases de https://github.com/JesusGarayPF/Familink con los nombres
`familink.apk` y `familink-instalador.exe`, en una publicación llamada
«Familink X.Y.Z» (la app saca de ahí la versión). `/descargar/movil` y
`/descargar/pc` del relevo llevan al archivo de la publicación más nueva que
lo tenga (`GITHUB_REPO` en `relevo/wrangler.toml`).

Pruebas del relevo: `node --test prueba/protocolo.test.mjs` en `relevo/`.

## Instalador de PC

`instalador\crear-instalador.cmd` compila la versión de escritorio
(`--release`) y crea `Para subiramilink-instalador.exe` con IExpress (viene
con Windows). El .exe se descomprime y ejecuta `instalador\instalar.ps1`:
copia la app a `%LOCALAPPDATA%\Programs\Familink` (sin administrador), lleva
las DLL de Visual C++ junto a la app, crea accesos directos, la registra en
Aplicaciones (con `desinstalar.ps1`) y la abre. Los datos están en Documentos,
así que instalar encima o desinstalar no los toca. No está firmado: Windows
avisa la primera vez («Más información» → «Ejecutar de todas formas»).

## Versión para descargar (APK firmado)

`C:\dev\compilar-publicacion.cmd` compila la versión de publicación y la deja en
`Para subir\familink.apk`. Se firma con la llave propia `app/android/familia.jks`
(contraseña en `app/android/key.properties`). **Guarda copia de esos dos
archivos fuera del PC**: sin ellos, las actualizaciones obligarían a
desinstalar la app. El APK de pruebas (`--debug`) se firma con otra llave, así
que en un mismo móvil no se puede pasar de uno a otro sin desinstalar.
