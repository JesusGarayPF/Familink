# Pruebas pendientes a mano

Lo que queda por probar a mano en el móvil y en el PC. Las pruebas
automáticas (`flutter test`) ya cubren la lógica de lo marcado con 🤖;
esto es para comprobar que se ve y se usa bien.

Orden: arriba lo más nuevo. Lo ya probado está resumido al final, y lo que
cambió en versiones posteriores (y por tanto ya no hay que probar como se
describía) está en «Ya no aplica».

## 0.2.12 (11 de diciembre)

- [ ] Familink sale una sola vez en apps recientes (el botón del cuadrado). Prueba a abrirla desde el icono, luego tocando un aviso de mensaje, otro aviso de un plan y el aviso fijo de «Familink está pendiente de la familia»: sigue habiendo una sola tarjeta.
- [ ] Tocar un aviso con la app ya abierta lleva a ese chat o plan, igual que antes.
- [ ] Tras actualizar desde la propia app y pulsar «Abrir» en el instalador, queda una sola tarjeta de Familink.
- [ ] Abre la cámara desde «Publicar», sal al escritorio y vuelve tocando el icono de Familink: la cámara sigue abierta y la foto se añade.
- [ ] Inicio con dos cosas pequeñas a la vez (por ejemplo, un cumpleaños y una fecha señalada en los próximos 3 días): salen las dos, una encima de otra, y debajo las publicaciones. Antes, Inicio se quedaba en gris por debajo de las historias. 🤖
- [ ] Árbol → «Añadir hijo o hija» (y padre, hermano, pareja): debajo de «Persona nueva», «O busca a alguien del árbol». Escribir «jose» encuentra a «José»; vale el apellido o el apodo, en cualquier orden. Con el teclado abierto la lista no queda tapada. 🤖
- [ ] Unir fichas: el buscador también encuentra sin acentos.
- [ ] Publicar → «¿Quién sale?»: con muchas personas en el árbol sale un buscador; sin escribir nada se ven solo quienes tienen cuenta (y los ya marcados).
- [ ] «¿Descartar los cambios?» al salir sin guardar, con atrás o con la flecha, en: editar o añadir persona, plan (también si solo cambias la fecha, la hora o los invitados), fecha señalada, cápsula, grupo de chat, pegatina, respuesta a una pregunta. Sin cambios sale directamente; «Seguir» te deja donde estabas. 🤖
- [ ] Lo mismo en las ventanas pequeñas al tocar fuera o dar atrás: renombrar la familia o una lista, editar un elemento de lista, datos privados de una ficha, reacciones, amigo invisible, persona nueva del árbol, sugerir un dato, nota del plan. 🤖

Arreglos de lo que encontraste al probar la 0.2.11:
- [ ] Chat de la familia y grupos: tus mensajes pasan a dos ticks cuando han llegado a todos los que tienen la app y a azules cuando todos los han visto. Ya no esperan a las fichas sin cuenta ni a las personas del árbol (por eso se quedaban en uno). Solo en un grupo, sin nadie más, sigue habiendo un tick: no hay a quién llegar. 🤖
- [ ] Mantener pulsado un mensaje → «Reenviar a otra conversación»: queda elegido y arriba sale «1 mensaje elegido». Toca otros mensajes para añadirlos o quitarlos; atrás o la ✕ deja de elegir. «Reenviar» → elegir conversaciones: llegan todos, en el orden en que se escribieron. 🤖
- [ ] «Crear el grupo», «Guardar» en los ajustes de avisos y cualquier botón al final de una pantalla quedan por encima de la barra de botones de Android y se pulsan bien. Con el teclado abierto, nada queda tapado ni con un hueco raro encima del teclado. La barra de abajo de la app sigue en su sitio.
- [ ] Pegatinas: arrastra el texto con un dedo (aunque el gesto empiece algo vertical): se mueve el texto, no la pantalla. Lo mismo al mover la foto dentro del marco y al pellizcar. Fuera de la vista previa, la pantalla se desplaza como siempre.
- [ ] Árbol: líneas de cada persona a sus padres: tú con tus padres (y tus hermanos con ellos), los tíos con los abuelos, los primos con sus padres y los hijos contigo y con tu pareja. Los títulos («PADRES», «HIJOS») tapan la línea en vez de quedar tachados. 🤖
- [ ] «Es la misma persona que…» con dos fichas sin cuenta: queda la que está en la lista de la familia; y si queda la del árbol, pasa a estar en la familia. La persona que ya uniste y desapareció de la lista: mantenla pulsada en el árbol → «También en la familia de la app». 🤖
- [ ] Aviso de un plan → «Voy» / «Quizá» / «No voy» con la app cerrada: el aviso se quita y, al abrir la app, el plan tiene tu respuesta (y los demás la ven al sincronizar).

- [ ] «Avisos al instante» viene encendido de serie (si nunca lo tocaste en Ajustes, ya lo está; si lo apagaste, se respeta). El aviso fijo «Familink conectado» sale plegado al final de la lista, sin icono arriba ni sonido. Mantenerlo pulsado → desactivar «Familink conectado»: desaparece y los mensajes siguen llegando en un minuto.

## Pendiente de probar

### 0.2.11 (11 de diciembre)

- [ ] Un aviso de plan antiguo con los botones Voy / No voy: al pulsarlos no cambia nada. 🤖 (cuando funcionen los botones del aviso)
- [ ] Pegatinas: «Colocar como al principio» devuelve el texto abajo y recto; la pegatina guardada se ve igual que la vista previa. 🤖
- [ ] Eventos → tocar un día: salen sus cosas en fichas pequeñas; un día en votación dice «Es una de las fechas que se están votando».
- [ ] Fecha señalada «Solo para algunas personas»: los demás no la ven en ningún sitio. 🤖
- [ ] Fecha señalada: ese día avisa por la mañana; en Inicio sale en pequeño los 3 días antes. El icono «Otra» (marcapáginas) se parece al de guardar: decidir si se cambia.
- [ ] Responder una pregunta con una foto (con texto o sin él). En Inicio sale «📷 Una foto»; tocarla la abre grande. Bajo la pregunta de la semana, «Preguntas de semanas anteriores».
- [ ] Publicación con varias fotos: «Preparando 3 de 8 fotos…» con barra. Si alguna falla, «Reintentar».
- [ ] Escribir una publicación, cerrar la app y volver: «Hemos recuperado lo que estabas escribiendo». Al salir a medias pregunta: Descartar / Guardar para luego / Seguir.
- [ ] Sin conexión con el PC, publicar: si falla, «No se ha podido publicar. No se ha perdido nada» con «Reintentar».
- [ ] Publicar → «Añadir un vídeo (hasta 1 minuto)»: uno de más de un minuto no se deja. Publicado, sale con el botón de reproducir; en otro móvil se descarga al tocarlo y se ve entero.
- [ ] Recuerdos → Fotos: cada año con su cabecera, que se queda arriba mientras bajas; dentro, los meses de diciembre a enero y al final «Sin mes»; las de fecha desconocida, en «Sin fecha».
- [ ] Recuerdos: arriba «Todas», «Años 2020», «Años 90»… y «Sin fecha (N)»: cada botón muestra solo esa década.
- [ ] Recuerdos: los vídeos llevan el botón de reproducir y las fotos de una publicación con varias, el icono de varias fotos.
- [ ] Recuerdos: una cápsula cerrada para ti sale en el mes en que se selló, con candado y «Se abre el …»; tocarla la abre (sin enseñar el contenido).
- [ ] Álbum → icono de QR: enseña el código. En otro móvil, Recuerdos → icono de escanear → apuntar: se abre el álbum. Con un QR de otra familia dice «Ese álbum es de otra familia».
- [ ] Barra de abajo: con la letra grande «Recuerdos» se encoge un poco y no pisa a «Crear».
- [ ] Bajar mucho en Inicio (o en Recuerdos, Eventos, Familia) y tocar otra vez su pestaña: vuelve arriba.
- [ ] Android → Ajustes → «Bloquear con huella»: al encenderlo pide la huella. Cerrar Familink y abrirla: «Familink está bloqueada» y pide la huella o el PIN. Salir menos de 3 minutos (por ejemplo, a elegir fotos) no la bloquea.
- [ ] En un Android 8 o anterior con el bloqueo encendido: la app no se cierra al pedir la huella.

### 0.2.10 y 0.2.9 (10 y 11 de diciembre)

- [ ] «Comentar» abre la hoja de comentarios con el teclado listo; sin texto, el botón es el micrófono.
- [ ] Responder un plan desde «Pendiente de tu respuesta»: sale «Respuesta enviada» con «Deshacer», que lo deja sin responder.
- [ ] Cambiar la fecha de un plan: cada uno conserva su respuesta y a los invitados les llega «ha cambiado el plan».
- [ ] Un plan que empezó a las 23:30 sigue en «Próximamente» pasada la medianoche (hasta una hora después de empezar). 🤖

### 0.2.8 y 0.2.6 (10 de diciembre)

- [ ] Publicación: arriba a la derecha el botón de descargar (sin menú ⋮); en el visor de fotos también se puede descargar la foto que se ve. En el móvil va a la galería, álbum «Familink»; en el PC, a Descargas\Familink. Si el original aún no ha llegado, avisa de que se guarda en tamaño reducido.
- [ ] Los botones de nuevo álbum, voz, cápsula y plan quedan por encima de la barra de abajo; el final de las listas no queda tapado.
- [ ] Etiquetas: a quien etiquetas le llega «te ha etiquetado en una publicación»; al abrirla ve «Añadir a mi muro» (y «Quitar de mi muro» lo deshace). No sale en su muro ni en sus historias hasta que lo añade.
- [ ] Comentarios de voz (micrófono junto a «Enviar») y reaccionar a un comentario con la carita.
- [ ] Pregunta de la semana → ⋮ → «Preguntas por semana»: 1, 2 o 3, sin repetir; las propuestas por la familia salen antes que las genéricas; «Sacar otra pregunta ahora» añade una más.
- [ ] Una cápsula abierta solo sale en el muro de las personas a las que iba dirigida. 🤖
- [ ] Familia → «¿Dónde estamos?»: compartir la ubicación (pide permiso), salir en el mapa y en la lista; desde otro móvil, su cara a la distancia que toca y «Ver en el mapa»; al apagarlo desapareces. En el PC solo se ve.
- [ ] PC: Ajustes → «No dejar que el PC se suspenda» encendido de serie; con la pantalla bloqueada sigue sincronizando.
- [ ] Plan con la fecha por votar: quien lo organiza toca «Elegir esta fecha» y el plan queda con esa fecha y con Voy / Quizá / No voy.

### 0.2.0 a 0.2.7 (8 y 9 de diciembre)

- [ ] Ajustes → Aspecto: «Colorido» y «Automático» (sigue al móvil) cambian la app al momento y se recuerdan al reabrir.
- [ ] Ajustes → Tamaño de letra: Normal · Grande · Muy grande cambia toda la app al momento, solo en ese dispositivo.
- [ ] Chat → clip: «Hacer una foto» (móvil) y «Mandar un documento» (PDF, Word…, hasta 25 MB): llega con icono, nombre y tamaño y se abre con el lector del dispositivo.
- [ ] Chat: mantener pulsado un mensaje → reacciones de la familia arriba; tocar una la pone, la misma la quita (en el móvil y en el PC; antes con tu cuenta «jesus2.0» no salían).
- [ ] Chat: notas de voz grabadas desde el PC; responder a una nota de voz y reaccionar a ella.
- [ ] Dos PC por el relevo: con los dos abiertos, una foto que tu hermana manda desde el móvil llega a tu PC en segundos; tras suspender un PC, en menos de un minuto vuelve a recibir lo de los demás.
- [ ] PC: «Instalar ahora» en el aviso de versión nueva descarga el instalador, cierra Familink, la actualiza y la vuelve a abrir con todo igual.
- [ ] Con datos móviles y muchas fotos pendientes, Inicio pregunta «Faltan N fotos… Bajarlas ahora / Esperar al wifi»; Ajustes → «Bajar fotos con datos móviles» lo evita.
- [ ] Ajustes → «Usar Familink en otro dispositivo»: tu enlace personal; al abrirlo en el ordenador ofrece el instalador y entra sin pedir otra invitación.
- [ ] PC: Configuración → Aplicaciones → «Familink» → «Desinstalar» quita la app y los accesos; los datos de la familia (en Documentos) se quedan.
- [ ] Árbol: añadir padre o madre a alguien con hermanos pregunta «¿X también es padre o madre de…?» y los enlaza.
- [ ] Planes: «¿A quién invitas?» (toda la familia o algunas personas; solo los invitados reciben avisos); cancelar y volver a activar un plan; compartir un plan por WhatsApp.
- [ ] Publicación → «Compartir»: abre WhatsApp con el texto y el enlace (sin las fotos).
- [ ] Enlace para toda la familia (solo admins): vale 7 días; quien entra ve «¿Ya estás en el árbol? Búscate y tócate»; a los admins les llega el aviso de que ha entrado; caducado dice «Este enlace caducó el …».
- [ ] Al entrar por primera vez: bienvenida «¡Hola, X! Ya estás en …» y, antes de pedir permiso de avisos, «¿Te avisamos?».
- [ ] Listas dentro de un plan («Listas del plan» → «Añadir una lista») y «Amigo invisible» desde un plan; Eventos → «Listas» enseña todas.
- [ ] Recordatorios de planes: Ajustes → Avisos → «Probar un recordatorio dentro de 1 minuto» (en el móvil con la app cerrada y en el PC con la app abierta).
- [ ] Foto de perfil: al tocarla en tu ficha pasa por la pantalla de recorte.
- [ ] Quitar a alguien de la familia (⋮ en su ficha): en su dispositivo sale «Ya no estás en la familia».

### De antes (4 y 5 de diciembre)

- [ ] Árbol → mantener pulsada a alguien → «Crear su cuenta en la app»: aparece en Familia y sale su invitación.
- [ ] Árbol → mantener pulsado → «Quitar este parentesco».
- [ ] Borrar un elemento de una lista: el «Deshacer» flota sobre la barra, tiene X y se confirma solo a los 5 s.
- [ ] Recuerdos → Voces: grabar una historia hablada y escucharla en el otro dispositivo.
- [ ] Amigo invisible: persona sin cuenta, como admin o tutor, «Ver a quién le toca».
- [ ] Tarea tuya, no prueba: las personas de prueba antiguas con cuenta («Bebe bobo», «Scarlet», «Mandoble»…): mantenlas pulsadas en el árbol y apaga «También en la familia de la app» si no deben estar.

## Ya probado ✅

**11 de diciembre:**
- Actualizaciones: la app ofrece la versión nueva al abrir (así desde la 0.2.6, salvo la vez de las tablas).
- Planes terminados sin Voy / No voy ni lápiz.
- Pegatinas: zoom con la barra y pellizcando, letras (Gruesa, Normal, Máquina) y color del texto, agrandar, achicar y girar el texto.
- Chat: menú ⋮ de la familia para quien no es admin; silenciar y quitar el silencio; fondo de la conversación (colores e imagen); reenviar un mensaje a otro grupo; reproductor de notas de voz y textos de crear grupo en oscuro.
- Eventos: vista del mes con su leyenda; añadir fecha señalada y la cuenta de años; «¿Descartar?» en planes y fechas señaladas; cumpleaños de quien no tiene cuenta solo si se enciende.
- Sugerencias y fichas: sugerir fecha de una foto y datos de una ficha (aceptar, descartar, retirar), «¿Algo no está bien?», «Perfil creado por…», género y «Cómo le llamáis».
- Publicaciones: ya no salen las etiquetas de quién aparece; contadores de reacciones y comentarios con su hoja; ajustes de reacciones y pegatinas de la familia; publicar un recuerdo de otro año.
- Árbol: Nombre y Apellidos por separado; editar fichas desde el árbol; aparecen abuelos, tíos, primos… (las líneas, no: ver fallos).
- Campana: avisos de cápsulas, álbumes, listas, respuestas, reacciones y cumpleaños, con su insignia, y al tocar lleva a su sitio. Barra: la pastilla de la pestaña activa va solo detrás del icono.
- Recuerdos y preguntas a pantalla completa con flechas siempre visibles.
- «Soy yo» con aprobación del admin; «Soy yo» del admin en su propia ficha; unir automáticamente al importar; «Es la misma persona que…» (con el fallo de la lista de la familia); reimportar no duplica.
- Inicio según los wireframes de Figma, entero (destacados, bienvenida, «HA CAMBIADO», «Ver más», reaccionar, guardar, notificaciones agrupadas, barra Inicio · Recuerdos · Crear · Eventos · Familia).
- Vídeos en el chat; mandar un contacto; menciones con @; ya no hay botones negro sobre negro ni blanco sobre blanco.
- Avisos más rápidos y todo más rápido en general.
- Importar el árbol de Gramps (personas, datos, historia en el árbol, sin duplicar al reimportar).

**10 de diciembre:** el interruptor de administrador está en la ficha; la 0.2.7 arregló el cierre al abrir en el móvil; añadir el árbol genealógico importado funciona.

**9 de diciembre (por uso con tu hermana):** invitar con enlace, página de descarga y «Copiar mi invitación»; unirse desde fuera de casa por el relevo (arreglo de la 0.2.4); instalador de PC; pantalla de espera y entrar antes de que bajen todas las fotos; chat casi instantáneo en el PC y, desde la 0.2.5, también en el móvil fuera de casa; la app del móvil se actualiza sola.

**4 de diciembre (noche):** avisos por persona y de otra persona (con jesus y jesus 2.0); borrar mensajes; copiar invitaciones (página y app) y QR; APK instalado en el móvil real (Play Protect); el segundo emulador arranca; relevo conectado sin configurar nada.

**4 de diciembre (tarde):** los avisos asoman en pantalla; plan creado en el PC aparece en el móvil; apuntarse desde el PC a un plan del móvil; cambiar la hora; los tres interruptores de avisos; avisos en el PC; editar los campos del plan; chat de la familia con cita; grupo con mensaje, foto y cita; nombre Familink en todas partes.

**4 de diciembre (mañana):** permisos y avisos en Android, comentar desde el PC, exportar y comprobar copias, listas (añadir, marcar, responsable, nota, borrar), deseos, cápsulas, calendario (navegar, crear, borrar), PC redimensionando, reacciones personalizadas y resumen, doble toque, historias del carrusel, voy/no voy, pregunta de la semana (aparece y responder), amigo invisible (sorteo y tarjeta), grabar voz, añadir hermanos en el árbol (tras el arreglo).

## Ya no aplica

Cambió en versiones posteriores; lo que lo sustituye está arriba o ya probado.

- Inicio en dos filas, destacados con ✕, «Próximamente» en Inicio y el Inicio de la 0.2.7: los sustituye el Inicio de los wireframes (probado).
- Rediseño del 8 de diciembre (verde salvia, logotipo «Fa», barra blanca con «Calendario»): lo sustituye el diseño de Figma.
- Calendario con el día en un círculo negro: lo sustituye la vista del mes de la 0.2.11 (probada).
- «Avisos al instante» encendido de serie (0.2.8) y apagado de serie (0.2.10): pendiente de la decisión de arriba.
- Tarjeta de versión nueva con «Descargar» en el navegador (0.2.0): la sustituye la actualización dentro de la app (probada).
- Foto del chat de la familia solo para admins: ahora la cambia cualquiera (probado).
- «Próximamente»: un plan desaparece una hora después de empezar: lo cubre «plan terminado» (probado).
- Instalar la 0.2.7 a mano en todos los dispositivos: hecho.
- Cápsula del 5 de diciembre, segundo móvil para restaurar y centrar ventanas del emulador: eran del emulador, ya no se usa.
- Aviso de que alguien con un solo nombre se duplicaba al importar: lo resuelve «Soy yo» y «Es la misma persona que…» (probados).
