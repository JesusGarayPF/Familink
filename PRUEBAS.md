# Pruebas pendientes a mano

Lo que hay que probar a mano en el emulador y en el PC. Las pruebas
automáticas (`flutter test`) ya cubren la lógica de cada punto marcado
con 🤖; esto es para comprobar que se ve y se usa bien.

Para empezar: abre el **Lanzador Familia**, marca «Recompilar» y pulsa
«Las dos a la vez».

## Novedades del 4 de diciembre (a partir de tu ronda de pruebas)

Antes de nada: **cierra el emulador del todo** (la X de su ventana) y vuelve
a abrirlo desde el lanzador. La pantalla ahora es la de un Redmi Note 13 Pro
(1220×2712, más ancha en proporción de puntos) y eso solo se aplica al encender.

### Avisos
- [ ] Probar el aviso desde Familia → Avisos: ahora **asoma por arriba** de la pantalla (antes solo quedaba el icono). Puede que Android pida otra vez permiso: canal nuevo.
- [ ] Desde el PC crea un plan → en el móvil llega «Jesús ha propuesto un plan: …» (unos 20 s). 🤖
- [ ] Desde el PC apúntate a un plan creado en el móvil → en el móvil llega «X va a ir a …». 🤖
- [ ] Cambia la hora de un plan en el PC → en el móvil llega «ha cambiado el plan». 🤖
- [ ] En Familia → Avisos aparecen tres interruptores nuevos: «Planes nuevos y respuestas», «Mensajes del chat», «Cada publicación nueva» (este, apagado al principio).
- [ ] PC: Windows **sí recibe** los avisos (hay uno guardado de hoy a las 8:13), pero no se muestran: mira si está activado «No molestar» (Win+N, la campana de abajo a la derecha). Si lo quitas y pulsas «Probar» deberías verlo.

### Campana de novedades (Inicio, arriba a la derecha)
- [ ] Tras la actividad anterior, la campana tiene un número. Al abrirla, lista lo nuevo resaltado; tocar una línea lleva al plan o a la publicación.
- [ ] Al volver, el número desaparece. En el PC sirve para ver lo que el aviso de Windows no enseña.

### Planes
- [ ] Abre un plan tuyo → lápiz arriba → cambiar título, hora y «Detalles» → se guarda y los detalles se ven en el plan.
- [ ] En el plan, «Recordármelo»: marcar «Una semana antes» / «Quince minutos antes», quitar los de siempre, «Volver a los de siempre». Solo afecta a este dispositivo.
- [ ] Crea un plan para dentro de 20 min con «Quince minutos antes» → llega el aviso.

### Chat (Inicio, icono de bocadillos junto a la campana)
- [ ] Abre el chat: sale «Toda la familia» 🏡. Escribe desde el móvil y responde desde el PC: los mensajes llegan (≈20 s) y el número de sin leer aparece en el icono.
- [ ] Mantener pulsado un mensaje → Responder (se ve la cita), Copiar, Borrar para todos (solo los tuyos).
- [ ] Enviar una foto: se ve en la burbuja, se amplía al tocarla y **no** aparece en Recuerdos.
- [ ] «Nuevo grupo» → nombre, icono, personas. Alguien que no está en el grupo no lo ve. Desde el grupo: ⋮ → cambiar personas, salir, borrar.
- [ ] Con el chat abierto no llegan avisos de esa conversación; con él cerrado, sí.

### Arreglos de lo que encontraste
- [ ] Borrar un elemento de una lista: el aviso «Deshacer» flota por encima de la barra inferior, tiene una X para confirmar ya, se confirma solo a los 5 s y desaparece al cambiar de pestaña.
- [ ] Letra del móvil al máximo: Inicio («Próximamente» ya no se desborda), Voces vacío (se puede desplazar), calendario (los números caben). La letra crece hasta 1,6× como mucho para no romper las pantallas.
- [ ] Árbol: nuevo hueco «+ Hermano o hermana» a la izquierda de ti. Si ya tienes padres en el árbol, el hermano queda como hijo de ellos; si no, como hermano directo. 🤖
- [ ] Amigo invisible con 3 personas: al añadir una pareja excluida avisa de que así no se puede sortear y no la guarda. Con número impar no hay problema: el sorteo hace una cadena (A→B→C→A), no parejas. 🤖

### Segundo móvil para restaurar (lanzador)
- [ ] Botón «Segundo móvil vacío…»: crea otro emulador (solo la primera vez; tarda), instala la app y copia tus copias `Familia*.zip` a su carpeta Descargas.
- [ ] En ese móvil: «Restaurar desde una copia» → Descargas → el .zip → elegir persona → entra con todo. El primer móvil no se toca.
- [ ] «Centrar las ventanas de los emuladores» con los dos abiertos: quedan uno al lado del otro.

### Relevo: conexión desde fuera de casa (nuevo)
Ya está publicado en `https://familia-relevo.jesus-garay-f.workers.dev` y la app lo trae puesto.
Recompila las dos (lanzador, «Recompilar»).
- [ ] PC: Familia → Dispositivos y servidores → «Conexión desde fuera de casa» sale «Conectado al relevo» (verde) en unos segundos, sin configurar nada.
- [ ] Móvil: espera una sincronización en la wifi de casa (así aprende la dirección nueva). Luego quita la wifi y usa datos: crea algo en el móvil → llega al PC en ≈20 s, y al revés.
- [ ] Con datos, en Dispositivos del móvil: la dirección de casa sale en naranja y la del relevo en verde. Que no tarde mucho más que en casa.
- [ ] Cierra la app del PC → el móvil (con datos) dice «El PC de la familia está apagado». Ábrela → vuelve a sincronizar solo.
- [ ] Invitar desde el PC: el QR, escaneado con la **cámara** de un móvil sin la app, abre la página «Te han invitado a Familia» con el nombre de la familia. «Copiar mi invitación» → en la app, «Tengo un código» → pegar → entra.
- [ ] El mismo QR escaneado **desde la app** funciona igual que antes.
- [ ] Cuando el APK esté en GitHub y hayas vuelto a publicar el relevo: la página tiene el botón «Descargar Familia» y descarga `familink.apk`.
- [ ] En un móvil real (no el emulador): instalar ese APK, entrar con la invitación, y comprobar que llegan los avisos y los recordatorios de un plan (la versión de publicación se optimiza distinto que la de pruebas).

### Nombre: Familink
- [ ] Recompila las dos con el lanzador: el icono del móvil, la ventana del PC y los avisos de Windows dicen «Familink». La pestaña «Familia» de abajo sigue igual (es la de la familia, no el nombre de la app).
- [ ] Tus datos siguen ahí (la carpeta del PC no cambia de nombre).
- [ ] Sube `Para subir\familink.apk` como nueva versión `v0.1.1` en GitHub y vuelve a publicar el relevo: la página dice «Te han invitado a Familink» y «Descargar Familink».

## Sigue pendiente de antes
- [ ] Cápsula de mañana → hoy debe aparecer en Inicio «Se ha abierto una cápsula…» y haber llegado el aviso a las 9:00.
- [ ] Historias de voz: escucharlas (en el emulador el audio puede no salir; mejor en el PC).

## Ya probado (4 de diciembre) ✅
Permisos y avisos en Android, comentar desde el PC, exportar y comprobar copias, listas
(añadir, marcar, responsable, nota, borrar), deseos, cápsulas, calendario (navegar,
crear, borrar), PC redimensionando, reacciones personalizadas y resumen, doble toque,
historias del carrusel, voy/no voy, pregunta de la semana, amigo invisible, grabar voz.

## Detalle de pruebas anteriores (por si quieres repasar)

## Reacciones personalizables
- [ ] En una publicación: tocar «Reaccionar» da ❤️; mantener pulsado abre las 6 reacciones en grande; elegir 😂 cambia la tuya.
- [ ] Debajo de la foto aparece el resumen («😂 1»); al tocarlo se ve quién ha reaccionado y con qué.
- [ ] Doble toque en la foto da la reacción principal (la primera de la lista).
- [ ] En las historias: el botón muestra tu emoji; mantener pulsado para elegir.
- [ ] Familia → Reacciones de la familia: añadir una (p. ej. 🥘 «Como la de la abuela»), editar, quitar. Aparece al elegir reacción.
- [ ] Responder a un plan Voy → No voy → Quizá seguido no da error (fallo corregido esta noche). 🤖

## Pregunta de la semana
- [ ] En Inicio, bajo el carrusel, aparece la tarjeta «Pregunta de la semana» con una pregunta del banco.
- [ ] «Responder» → escribir → aparece tu respuesta con tu foto; la tarjeta pasa a «Ver respuestas».
- [ ] Desde el PC se ve la misma pregunta (no otra distinta) y tu respuesta. 🤖
- [ ] «Proponer una pregunta» → queda «(1 en espera)»; el lunes siguiente sale esa en vez de una del banco.
- [ ] Icono de reloj → «Semanas anteriores» (vacío hasta la semana que viene).

## Amigo invisible
- [ ] Listas → Amigo invisible → «Organizar» → nombre y presupuesto → entran todos por defecto; quitar/poner participantes.
- [ ] «Añadir» pareja que no puede tocarse (p. ej. un matrimonio).
- [ ] «Hacer el sorteo» (con 3 o más) → aparece la tarjeta roja «Toca para descubrir…» → al tocar gira y muestra a quién regalas.
- [ ] Si esa persona tiene lista de deseos, sale el botón para verla.
- [ ] Desde el PC (otra persona) ve a quién le toca a ella, no a ti. 🤖
- [ ] Persona sin cuenta (p. ej. Bebe bobo): como admin/tutor, «Ver a quién le toca» para decírselo.
- [ ] Con exclusiones imposibles avisa en vez de fallar. 🤖

## Historias habladas (voces)
- [ ] Recuerdos → pestaña «Voces» → «Grabar una historia».
- [ ] Elegir quién cuenta y una pregunta (o escribir otra) → el botón marrón se activa.
- [ ] Tocar el micrófono → pide permiso de micrófono la primera vez (acéptalo tú) → graba con un círculo rojo que late y el tiempo.
- [ ] Parar → escuchar con la barra → «Repetir» o «Guardar».
- [ ] La historia aparece en Voces con su reproductor; también en el perfil de esa persona (pestaña Ficha → «Sus historias habladas», con botón «Grabar»).
- [ ] En el PC se puede escuchar la historia grabada en el móvil (se descarga sola). 🤖
- [ ] Una copia de seguridad incluye la carpeta voces/ con el audio. 🤖
- [ ] En el emulador el micrófono es el del PC: graba algo y escúchalo.

## Árbol genealógico
- [ ] Familia → Árbol genealógico → apareces en el centro con huecos «+ Padre o madre», «+ Pareja», «+ Hijo o hija».
- [ ] Añadir un padre como «Persona nueva» (fallecido) → aparece arriba, en gris; NO aparece en el carrusel ni en la lista de Familia. 🤖
- [ ] Añadir como hijo a alguien que ya está (p. ej. Bebe bobo) eligiéndolo de la lista.
- [ ] Tocar a una persona → el árbol se centra en ella (sus padres, hermanos, hijos…); botón de diana para volver a ti.
- [ ] Mantener pulsado → «Ver su perfil», «También en la familia de la app», «Quitar este parentesco».
- [ ] Pellizcar / rueda del ratón para acercar y alejar; arrastrar para moverse.
- [ ] Icono de subir archivo (solo admin) → elegir un .ged (el árbol de papá) → «Importado: N personas…». Volver a importarlo no duplica. 🤖
- [ ] Desde el perfil de alguien, icono de árbol arriba → abre el árbol centrado en esa persona.
