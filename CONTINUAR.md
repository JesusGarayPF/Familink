Sigo con «Familia», una red social familiar privada pensada como archivo familiar vivo. El plan y el estado están en este Claude Doc (léelo primero): https://claude.ai/artifact/2KJJSYUMCfRd5WR1jtnmNK — sobre todo las secciones «Estado del desarrollo», «Tareas pendientes» y «Fases siguientes y decisiones».

Proyecto: C:\Users\Jesús Garay\Desktop\RedSocialFamiliar (app Flutter en app/). Lee también DESARROLLO.md (entorno y cómo compilar) y PRUEBAS.md (pruebas a mano pendientes y resultados).

Datos clave del entorno:
- Flutter 3.50.1 / Dart 3.14, Riverpod 3, Drift (esquema v9, migraciones en lib/data/database.dart), sincronización propia local-first (disparadores sync2_*, HLC, gana el más reciente) cifrada con AES-GCM; la versión de escritorio (Windows) es el nodo/servidor en el puerto 47800.
- La ruta tiene tilde: se compila desde la unidad virtual R: (subst R: a la carpeta del proyecto). Flutter en C:\dev\flutter, SDK de Android en C:\dev\android-sdk, AVD «Familia» (y «Familia2», vacío, para restaurar copias) en C:\dev\avd.
- El sandbox bloquea el loopback: Gradle, adb y el CLI de Android se lanzan en la terminal del usuario (run_in_terminal). Scripts en C:\dev: compilar-familia.cmd, compilar-escritorio.cmd, captura.ps1 (captura del emulador en C:\dev\captura.png; para tocar, usa «adb shell input tap X Y» antes).
- No toques código Dart mientras compila. No edites archivos de código con Get-Content/Set-Content de PowerShell: estropea los acentos; usa python con utf-8 o la herramienta Edit.
- Pruebas: `flutter test` en app/ (19 pruebas, todas pasan). Lanzador gráfico: herramientas/lanzador.ps1 («Lanzador Familia.lnk»).

Preferencias del usuario: todo en español; mucho «eye candy» pero pensado para mayores (nada automático que frustre, letra grande, botones claros); sin terminales para él; prefiere que avance y acumule en PRUEBAS.md lo que tiene que probar a mano.

Lo próximo: espera mis resultados de PRUEBAS.md (sección «Novedades del 4 de diciembre») y corrige lo que falle; después, sigue con las «Tareas pendientes» del documento empezando por la decisión de dónde alojar el relevo y la página de descarga del QR. Al terminar cada bloque, actualiza el documento del plan y PRUEBAS.md.
