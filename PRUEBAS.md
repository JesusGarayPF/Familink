# Pruebas pendientes a mano

Lo que hay que probar a mano en el emulador y en el PC. Las pruebas
automáticas (`flutter test`) ya cubren la lógica de cada punto marcado
con 🤖; esto es para comprobar que se ve y se usa bien.

Para empezar: abre el **Lanzador Familink**, marca «Recompilar» y pulsa
«Las dos a la vez». Para tu móvil real hace falta un APK nuevo (te lo genero
cuando quieras): los recordatorios y el chat instantáneo cambian también allí.

## Versión 0.2.11 (11 de diciembre): fechas señaladas, sugerencias, línea de tiempo por décadas, vídeo, QR de álbumes y huella 🤖

- [ ] Al abrir la app con la 0.2.10, ofrece la 0.2.11 sola. Ajustes → la versión dice 0.2.11.

Planes, pegatinas y chat
- [ ] Un plan terminado (con hora: una hora después de empezar; de todo el día: al día siguiente): en su ficha ya no salen Voy · Quizá · No voy, sino «Este plan ya ha terminado · Fuiste» (o «No fuiste», «Dijiste "Quizá"»). 🤖
- [ ] En ese plan terminado no están el lápiz de «Cambiar el plan», ni «Cancelar», ni «Añadir una lista», «Amigo invisible» o «Recordármelo». Sí se puede borrar (quien lo creó o un admin). Las listas que ya tenía se siguen viendo. 🤖
- [ ] Un aviso de plan antiguo con los botones Voy / No voy: al pulsarlos no cambia nada. 🤖
- [ ] Pegatinas: escribe un texto, arrástralo con un dedo a otro sitio de la foto; con dos dedos sobre él, agrándalo y gíralo. Arrastrando fuera del texto se sigue moviendo la foto.
- [ ] Pegatinas: debajo del texto, la barra y los botones A− / A+ cambian el tamaño; las flechas giran 15° cada vez; «Colocar como al principio» lo devuelve abajo y recto. La pegatina guardada se ve igual que la vista previa. 🤖
- [ ] Chat de la familia, con alguien que **no** es admin: arriba solo sale ⋮ (ya no el icono del fondo). Dentro: «Cambiar la foto», «Fondo de la conversación» y «Silenciar». Tocar la foto de arriba también deja cambiarla.
- [ ] «Silenciar» → 8 horas, 1 semana o Siempre: sale la campana tachada junto al nombre, en la conversación y en la lista de chats. Mientras, no llegan avisos de sus mensajes, salvo si te mencionan con @. 🤖
- [ ] Silenciado, el menú dice «Quitar el silencio» con «Silenciada hasta mañana a las 2:00» (o «Silenciada siempre»); al pulsarlo vuelven los avisos. Lo mismo en el ⋮ de los grupos. 🤖

Eventos: vista del mes y fechas señaladas
- [ ] Eventos → el mes: un punto los días con plan, una tarta los cumpleaños, el icono de la fecha señalada y un círculo discontinuo los días que se están votando. Debajo, la leyenda.
- [ ] Al tocar un día salen sus cosas en fichas pequeñas; un día en votación dice «Es una de las fechas que se están votando».
- [ ] «Añadir» → «Fecha señalada»: nombre, icono (aniversario, santo, fiesta…), día y mes, año si se sabe y nota. «Solo para algunas personas» deja elegir quién la ve; los demás no la ven en ningún sitio. 🤖
- [ ] Una fecha señalada con año dice cuántos años hace. Ese día avisa por la mañana (Ajustes de avisos → «Cumpleaños y fechas señaladas»). En Inicio sale en pequeño los 3 días antes. 🤖
- [ ] Al salir de un plan o de una fecha señalada a medio escribir, pregunta «¿Descartar?».
- [ ] Cumpleaños de alguien sin cuenta: no sale en el calendario salvo que en su ficha se encienda «Su cumpleaños en el calendario». Quien tiene cuenta sale como siempre. Los fallecidos, no. 🤖

Sugerencias y fichas
- [ ] Foto de otra persona → «Sugerir otra fecha». Quien la subió ve «Hay fechas distintas · 1 sugerida» y la campana se lo avisa; al aceptar, la foto cambia de fecha y quien sugirió recibe el aviso. 🤖
- [ ] Ficha de otra persona → bombilla o «Sugerir un dato» (fecha de nacimiento, cómo le llamáis, nombre, género, nota). Lo decide quien creó la ficha o un admin: «Aceptar» lo aplica; «Descartar» no. Quien sugirió puede «Retirar». 🤖
- [ ] «¿Algo no está bien?» en la ficha o en el árbol: el aviso le llega a quien la creó (o a un admin), que responde «Ya está arreglado» o «No hace falta».
- [ ] En la ficha: «Perfil creado por …». Quien creó una ficha sin cuenta puede editarla, aunque no sea admin, y decide sus «Soy yo».
- [ ] Nueva persona (formulario y árbol): Masculino / Femenino / Prefiero no decirlo, y «Cómo le llamáis».

Preguntas y publicar
- [ ] Responder una pregunta con una foto (con texto o sin él). En Inicio sale «📷 Una foto»; tocarla la abre grande. Bajo la pregunta de la semana, «Preguntas de semanas anteriores».
- [ ] Publicación con varias fotos: «Preparando 3 de 8 fotos…» con barra. Si alguna falla, «Reintentar».
- [ ] Escribir una publicación, cerrar la app y volver: «Hemos recuperado lo que estabas escribiendo». Al salir a medias pregunta: Descartar / Guardar para luego / Seguir.
- [ ] Sin conexión con el PC, publicar: si falla, «No se ha podido publicar. No se ha perdido nada» con «Reintentar».
- [ ] «Añadir un vídeo (hasta 1 minuto)»: uno de más de un minuto no se deja. Publicado, sale con el botón de reproducir; en otro móvil se descarga al tocarlo y se ve entero, con la calidad original.

Recuerdos
- [ ] Fotos: cada año con su cabecera, que se queda arriba mientras bajas por ese año; dentro, los meses de diciembre a enero y al final «Sin mes». Las de fecha desconocida, al final en «Sin fecha».
- [ ] Arriba, «Todas», «Años 2020», «Años 90»… y «Sin fecha (N)»: cada botón muestra solo esa década.
- [ ] Los vídeos llevan el botón de reproducir y las fotos de una publicación con varias, el icono de varias fotos.
- [ ] Una cápsula cerrada para ti sale en el mes en que se selló, con candado y «Se abre el …»; tocarla la abre (sin enseñar el contenido).
- [ ] Álbum → icono de QR: enseña el código. En otro móvil de la familia, Recuerdos → icono de escanear → apuntar: se abre el álbum. Con un QR de otra familia dice «Ese álbum es de otra familia».

Barra y seguridad
- [ ] Barra de abajo: los nombres a 14 px; con la letra grande «Recuerdos» se encoge un poco y no pisa a «Crear».
- [ ] Bajar mucho en Inicio (o en Recuerdos, Eventos, Familia) y tocar otra vez su pestaña: vuelve arriba.
- [ ] Android → Ajustes → «Bloquear con huella» (solo si el móvil tiene huella o PIN): al encenderlo pide la huella. Cerrar Familink y abrirla: «Familink está bloqueada» y pide la huella o el PIN. Salir menos de 3 minutos (por ejemplo, a elegir fotos) no la bloquea.
- [ ] En un Android 8 o anterior con el bloqueo encendido: la app no se cierra al pedir la huella.

## Versión 0.2.10 (11 de diciembre): chat con ticks y reenviar, árbol con más parientes y comentarios según Figma 🤖

- [ ] Al abrir la app con la 0.2.9, ofrece la 0.2.10 sola. Ajustes → la versión dice 0.2.10.
- [ ] Ya no sale cada rato el aviso fijo «Familink está pendiente…». Ajustes → «Avisos al instante» está apagado; al encenderlo vuelve ese aviso (Android lo exige) y los mensajes llegan al momento.

Chat
- [ ] Mis mensajes llevan un tick al enviarlos, dos cuando han llegado a los móviles de todos y dos azules cuando todos los han visto (en claro y en oscuro se ve el azul).
- [ ] Mantener pulsado un mensaje → «Reenviar a otra conversación» → marcar una o varias → «Reenviar». Llega con «Reenviado» encima; vale con texto, foto, nota de voz y documento.
- [ ] Botón de fondo (familia) o menú del grupo → «Fondo de la conversación»: seis colores, una foto propia o quitarlo. Solo cambia en tu móvil. Con «Noche» en tema claro, las fechas y «Di hola» se siguen leyendo.
- [ ] El botón de reproducir de las notas de voz se ve en claro y en oscuro (antes era blanco sobre blanco).

Publicaciones y comentarios
- [ ] Ya no salen las etiquetas de quién aparece en la foto bajo las publicaciones.
- [ ] Bajo cada publicación: «😍❤️👏 6» a la izquierda y «4 comentarios» a la derecha; los dos abren la hoja «Comentarios y reacciones» con quién ha reaccionado arriba (tú primero) y los comentarios debajo.
- [ ] «Comentar» abre esa hoja con el teclado listo; sin texto, el botón es el micrófono.
- [ ] «Reaccionar» abre una bandeja flotante encima del botón con pestañas «Emojis» y «Familia» (pegatinas). Mantener pulsada una pegatina tuya la borra (con «Deshacer»).
- [ ] Ajustes → reacciones: «Pegatinas de la familia» con papelera en las tuyas (y en todas si eres admin). Si no puedes borrar una, te dice quién puede.
- [ ] Al publicar un recuerdo de otro año: «Publicado · Lo encontrarás también en 1995».

Editor de pegatinas
- [ ] Pellizcar o usar la barra amplía la foto; arrastrar elige la parte. Lo guardado es exactamente lo que se ve.
- [ ] Elegir letra (Gruesa, Normal, Máquina) y color del texto; el contorno cambia solo para que se lea.

Árbol
- [ ] Al seleccionar a alguien se ven, si existen, abuelos, padres, tíos (al lado de los padres), hermanos, parejas, primos (al lado), hijos y nietos, con su parentesco encima («Abuela», «Tío», «Prima»…).
- [ ] Nueva ficha o editar: «Nombre» y «Apellidos» por separado, y Mujer / Hombre / Sin decir (cambia «Abuelo»/«Abuela»).

Inicio, campana y barra
- [ ] En la barra de abajo, la pastilla de la pantalla activa va solo detrás del icono.
- [ ] La campana avisa también de cápsulas para ti, álbumes y listas nuevos, respuestas a tus preguntas, reacciones a lo tuyo y cumpleaños de hoy y mañana, cada uno con su icono y color. Al tocar, lleva a su sitio.
- [ ] Recuerdos y preguntas a pantalla completa: flechas a los lados siempre visibles.
- [ ] Responder un plan desde «Pendiente de tu respuesta»: sale «Respuesta enviada» con «Deshacer», que lo deja sin responder.
- [ ] Cambiar la fecha de un plan: cada uno conserva su respuesta y a los invitados les llega «ha cambiado el plan».
- [ ] Un plan que empezó a las 23:30 sigue en «Próximamente» pasada la medianoche (hasta una hora después de empezar).

## Versión 0.2.9 (10 de diciembre): «Soy yo» en el árbol e Inicio según Figma 🤖

- [ ] Al abrir la app con la 0.2.8, ofrece la 0.2.9 sola. Ajustes → la versión dice 0.2.9.

Soy yo y unir fichas
- [ ] Con una cuenta que no sea admin: árbol → mantén pulsada la ficha importada que eres tú → «Soy yo, reclamar ficha». Sale «Has dicho que eres tú» y no cambia nada más.
- [ ] El admin ve en la campana «X dice que es … en el árbol». Al tocarlo: «Ahora no», «No es así» o «Aprobar y unir». Lo mismo desde la ficha del árbol.
- [ ] Al aprobar, en el árbol queda una sola ficha (la de la cuenta) con los padres, hijos, pareja, fechas, lugares, notas y fotos de las dos. Ningún parentesco sale repetido.
- [ ] Como admin, en tu propia ficha importada: «Soy yo, reclamar ficha» une al momento.
- [ ] Admin → mantener pulsada una ficha → «Es la misma persona que…» → buscar la otra: se unen. Si las dos tienen cuenta, no deja.
- [ ] Vuelve a importar el mismo archivo de Gramps después de unir: no aparece ninguna ficha nueva ni datos repetidos.

Inicio (Wireframes · Inicio de Figma)
- [ ] Destacados: como mucho dos filas. Los planes sin responder y las fechas por votar van grandes y arriba; cumpleaños (hasta 3 días antes), el plan al que vas en los 2 días previos y la cápsula que se abre pronto, en pequeño (dos en una columna); recuerdo, pregunta y cápsula abierta sin ver, medianas. Sin ✕.
- [ ] Cápsula abierta para ti y sin ver: «Ya puedes abrir la cápsula de…» con «Abrir»; al abrirla desaparece de Inicio.
- [ ] Familia nueva sin publicaciones: tarjeta «Te damos la bienvenida a Familink» con «Subir la primera foto» y «Más tarde» (que la quita para siempre en ese dispositivo).
- [ ] Plan con fecha o sitio cambiado: etiqueta «HA CAMBIADO», lo nuevo primero y lo de antes tachado detrás.
- [ ] Mensaje largo: se corta a 6 líneas (3 en el pie de una foto) con «Ver más». Al escribir, no deja pasar de 2000 letras.
- [ ] «Reaccionar» abre la bandeja de reacciones; con una puesta, el botón dice su nombre (p. ej. «Me encanta»). Mantener pulsado pone o quita la principal.
- [ ] «Guardar» en una publicación con fotos: hoja con «En mi móvil» (a la galería) y «En Familink» (a «Guardadas»). Sin fotos, guarda directamente.
- [ ] Campana → «Notificaciones»: agrupadas en Hoy · Ayer · Esta semana · Anteriores; las no leídas con fondo ámbar suave y punto; insignia de color por tipo; «Marcar como leídas» arriba. Al abrir una, deja de estar sin leer. Vacía: «Todavía no hay notificaciones».
- [ ] Barra: Inicio · Recuerdos · Crear · Eventos · Familia.

## Versión 0.2.8 (10 de diciembre): lo que pediste el 10 de diciembre 🤖

- [ ] Al abrir la app en un dispositivo con la 0.2.7, ofrece la 0.2.8 sola (es la primera que llega por actualización tras el arreglo). Ajustes → la versión dice 0.2.8.

Vídeos
- [ ] Chat → clip → «Grabar un vídeo» y «Elegir un vídeo»: sale una miniatura con ▶ y la duración; al tocarla se ve dentro de la app (pausa, barra para avanzar, «Descargar»). Hasta 100 MB.
- [ ] En el otro dispositivo, mientras llega, dice «Descargando»; luego se ve igual.

Contactos y menciones
- [ ] Chat → clip → «Mandar un contacto»: en el móvil se abre la agenda del teléfono (sin pedir permiso para toda la agenda); en el PC se escribe nombre y teléfono. Llega como tarjeta con «Llamar» y «Copiar».
- [ ] Escribe «@» en el chat o en un comentario: aparecen las personas de la familia; al tocar una se escribe su nombre en negrita.
- [ ] La persona mencionada recibe un aviso «te ha mencionado…», aunque tenga apagados los avisos del chat. En comentarios también sale en la campana.

Planes
- [ ] Los avisos de un plan nuevo y los recordatorios traen botones «Voy», «Quizá», «No voy» (Android). Al pulsar uno se apunta la respuesta sin abrir la app y los demás la ven al sincronizar.
- [ ] En los planes ya no hay botones negro sobre negro ni blanco sobre blanco (claro y oscuro).

Avisos más rápidos
- [ ] Android: Ajustes → «Avisos al instante» (encendido de serie). Queda un aviso fijo pequeño «Familink está pendiente de la familia». Con la app cerrada, un mensaje del PC tiene que llegar en un minuto como mucho.
- [ ] Al apagarlo desaparece el aviso fijo y se vuelve al ritmo de ~15 minutos.

Árbol desde Gramps
- [ ] Árbol → botón de importar → elige el archivo .gramps de tu padre. Pide confirmación con el número de personas y dice que no borra nada.
- [ ] Quien ya estaba (mismo nombre, o el nombre de la app contenido en el de Gramps, con fecha de nacimiento compatible) conserva su nombre y sus datos; solo gana lo que le faltaba.
- [ ] Ficha de una persona importada → «Su historia en el árbol»: nacimiento, boda (con quién), fallecimiento, entierro… con fecha y lugar, y sus notas.
- [ ] Importar el mismo archivo otra vez no duplica a nadie.
- [ ] Ojo: alguien de la app con un solo nombre («Jesús») no se reconoce y aparece repetido en el árbol; mejor poner nombre y apellido antes de importar.

Lo demás
- [ ] Inicio → tarjeta de Recuerdos como en Figma (miniatura, «UN DÍA COMO HOY · año», título). Si aún no hay un año de fotos, enseña la primera foto subida. Ajustes → «Recuerdos en Inicio»: cada día / semana / mes.
- [ ] Los botones de nuevo álbum, voz, cápsula y plan quedan por encima de la barra de abajo y se pueden pulsar; el final de las listas no queda tapado.
- [ ] Publicación: ya no hay menú ⋮; arriba a la derecha un botón de descargar. En el visor de fotos también se puede descargar la foto que se ve.
- [ ] Ficha de una persona con cuenta → menú ⋮ → «Hacer administrador/a» (también está el interruptor en la pestaña «Ficha»).

## Versión 0.2.7 (10 de diciembre): arreglo del cierre al abrir en el móvil 🤖

- [ ] Esta vez hay que instalarla a mano en todos los dispositivos (PC incluido): los que tenían la 0.2.5 publicada llevaban dentro una compilación que ya decía «0.2.7» y no la ven como nueva. En el móvil que se cerraba, instálala encima: tiene que abrir normal, con todo lo que había.
- [ ] Ajustes → la versión dice 0.2.7. Desde la 0.2.8, las actualizaciones vuelven a llegar solas.

La 0.2.6 se cerraba en Android porque la sincronización de fondo arrancaba a la vez que la app y las dos actualizaban la base de datos al mismo tiempo; si una se quedaba a medias, ya no abría nunca. Ahora la actualización aguanta que se repita, las dos conexiones se esperan en vez de fallar, y la tarea de fondo no arranca hasta 15 minutos después.

## Versión 0.2.6 publicada (10 de diciembre): diseño completo, Inicio en filas, pegatinas, localizador y avisos en segundo plano

(Las secciones de abajo con números 0.2.6 y 0.2.7 eran mi numeración interna; la versión publicada 0.2.6 lo lleva todo.)

Avisos sin abrir la app
- [ ] Móvil Android con Familink cerrado (sin quitarla de recientes a la fuerza): publica algo desde el PC. En unos 15–30 minutos tiene que llegar el aviso sin abrir la app. Android decide el momento exacto; con ahorro de batería extremo puede tardar más.
- [ ] PC: Ajustes → «No dejar que el PC se suspenda» activado por defecto. Con la pantalla bloqueada sigue sincronizando; si lo apagas, Windows puede suspenderlo y entonces nadie recibe nada hasta que vuelva.

Inicio en dos filas (lo de la reunión)
- [ ] Debajo de las historias, la fila de planes; si hay más de uno, se desliza de lado como un carrusel.
- [ ] Debajo, una fila con una sola tarjeta por tipo: Recuerdos, Pregunta(s) de la semana, Cumpleaños, «Te esperan». Si no caben, también se desliza.
- [ ] Con varios recuerdos, la tarjeta va pasando sola las fotos (con puntitos). Al tocarla se abren a pantalla completa como historias: barras arriba, tocar a la derecha/izquierda para pasar, deslizar abajo para cerrar, mantener pulsado para parar.
- [ ] Lo mismo con varias preguntas de la semana: tocar abre el visor y cada pregunta tiene su botón para responder.

Preguntas de la semana 🤖
- [ ] Pregunta de la semana → menú ⋮ → «Preguntas por semana»: elige 1, 2 o 3. Salen tantas como elijas, sin repetir.
- [ ] Las preguntas propuestas por la familia salen antes que las genéricas (y se gastan).
- [ ] «Sacar otra pregunta ahora» añade una más a la semana.

Cápsulas del tiempo 🤖
- [ ] Cuando se abre una cápsula, en el muro solo les sale a las personas a las que iba dirigida (quien la escribió no la ve en su muro si no se la mandó a sí mismo).

Etiquetas («sale mi hermana») 🤖
- [ ] Publica una foto etiquetando a alguien: ya NO sale como historia suya ni en su muro. A esa persona le llega el aviso «te ha etiquetado en una publicación».
- [ ] Al abrirla, ve «X te ha etiquetado» y el botón «Añadir a mi muro»; al pulsarlo, sale en su muro y en sus historias. «Quitar de mi muro» lo deshace.

Descargar
- [ ] En una publicación con fotos: menú ⋮ → «Descargar la foto», o el botón de descarga arriba al abrirla. En el móvil va a la galería, álbum «Familink» (la primera vez pide permiso). En el PC va a Descargas\Familink.
- [ ] Si el original todavía no ha llegado al móvil, avisa de que se ha guardado en tamaño reducido.

Comentarios de voz y reacciones a comentarios 🤖
- [ ] Al abrir una publicación, junto a «Enviar» está el micrófono: graba, «Enviar», y sale el comentario con su reproductor. En el otro dispositivo se oye también.
- [ ] Cada comentario tiene una carita para reaccionar; salen las reacciones debajo con su número; tocar una la pone o la quita.

Pegatinas de la familia 🤖
- [ ] Mantén pulsado «Reaccionar» (o la carita de un comentario) → abajo «Crear una pegatina» → elige una foto (o hazla), escribe un texto si quieres, redonda o cuadrada → «Guardar y usar». Queda puesta como tu reacción.
- [ ] La pegatina sale en el resumen de reacciones, en el visor de historias y en el otro dispositivo (al rato de sincronizar), y ya la puede usar cualquiera.

¿Dónde estamos? (localizador) 🤖
- [ ] Familia → «¿Dónde estamos?». En el móvil: «Compartir mi ubicación con la familia» → pide permiso → sales en el mapa dibujado y en la lista como «Tú».
- [ ] Desde otro móvil que también comparta: sale su cara a la distancia que toca y «a 3,2 km de ti». «Ver en el mapa» abre la app de mapas del móvil en ese punto.
- [ ] Apágalo: desapareces de la lista en todos los dispositivos.
- [ ] En el PC solo se ve (no se puede compartir).

### Lo de antes de esta versión (diseño de Figma completo)


Inicio
- [ ] Historias: la tuya sin nada es una tarjeta blanca con «+»; con algo, enseña la miniatura de lo último y un «+» pequeño abajo para subir más.
- [ ] Sube una foto desde el móvil: mientras se sube, tu historia sale velada con un círculo y «Subiendo…». Con el PC apagado, al rato sale «Reintentar» en rojo; al tocarla lo vuelve a intentar. 🤖
- [ ] Las historias de los demás que no has visto llevan anillo ámbar y nombre en negrita; al verlas, pasan a borde gris y nombre en gris (solo en ese dispositivo). 🤖
- [ ] Campana: al pulsarla se oscurece un poco; con teclado (PC), al llegar con Tab sale un anillo oscuro.
- [ ] Plan sin responder: Voy / Quizá / No voy en tres píldoras grises; al responder, la elegida en negro con ✓.
- [ ] Cambia la fecha o el sitio de un plan: en Inicio y Calendario sale lo de antes tachado, la etiqueta «● NUEVA FECHA» con la nueva y el sitio nuevo en negrita (durante 2 semanas). 🤖
- [ ] Cancela un plan escribiendo unas palabras: sale «CANCELADO», fecha y título tachados y un recuadro con tu nombre y tu nota, sin Voy / No voy. Al reactivarlo, desaparece la nota. 🤖
- [ ] Si has dicho «Voy» a un plan de hoy, mañana o pasado, sale en pequeño («✓ Mañana · 21:00» y el título); el siguiente plan sale en grande.
- [ ] Publicación con varias fotos: «1/3» abajo en el centro de la foto y los puntos debajo de la foto; debajo del nombre, «Hace 3 horas · Todos».
- [ ] La barra de abajo ya no usa verde: la pantalla en la que estás se ve con el icono relleno y el nombre en negrita.

Planes con la fecha por votar 🤖
- [ ] Nuevo plan → «Aún no sé el día» → añade dos o tres fechas → «Proponer las fechas». En Inicio sale «● Fecha por decidir · 3 fechas posibles» y el botón «Votar fecha».
- [ ] Vota varias fechas desde otro dispositivo: salen sus caras y «N han votado»; la más votada va marcada en ámbar.
- [ ] Quien lo organiza toca «Elegir esta fecha»: se cierra la votación y el plan queda con esa fecha y con Voy / Quizá / No voy.

Resto de pantallas
- [ ] Todas las pantallas con las letras del diseño, botones en píldora negros (blancos en oscuro), campos de texto grises con borde oscuro al escribir, hojas y diálogos en el gris del fondo.
- [ ] Calendario: el día elegido en un círculo negro, hoy con un aro; los planes del día con la tarjeta completa (se puede responder sin entrar); fechas en Geist Mono.
- [ ] Familia: tu tarjeta en blanco (sin degradado morado); títulos de sección en Geist Mono gris.
- [ ] Muro: los avisos de plan pasado, cumpleaños y cápsula abierta son tarjetas blancas con su etiqueta (PLAN, CUMPLEAÑOS, CÁPSULA).
- [ ] Todo lo anterior también en tema Oscuro (Ajustes → Aspecto).

## Versión 0.2.7: Inicio con el diseño de Figma, y documentos y cámara en el chat (9 de diciembre, noche)

Inicio sigue ahora el diseño de la hermana en Figma («Temas» y «Componentes»): letras Instrument Sans y Geist Mono, fondo con manchas de color, cristal, historias redondeadas, el próximo plan con Voy / Quizá / No voy, recuerdo y pregunta en dos columnas, publicaciones en una hoja y barra flotante con «Subir» en medio. 🤖 (capturas en los tres temas, con letra normal y grande)

- [ ] Inicio se parece al diseño de Figma en el móvil y en el PC. Apunta lo que no cuadre (tamaños, colores, espacios).
- [ ] Ajustes → Aspecto: «Claro», «Oscuro», «Colorido» y «Automático» (sigue al móvil) cambian la app al momento y se recuerdan al reabrir.
- [ ] Historias: primero «Tu historia» (con «+» si no tienes nada; si tienes, el «+» pequeño sube algo nuevo), luego quien ha publicado en los dos últimos días (anillo ámbar) y después el resto. Al tocar se abren sus publicaciones.
- [ ] El próximo plan: tocar Voy / Quizá / No voy lo marca en oscuro con ✓ y se puede cambiar. Debajo, quién va. Un plan cancelado sale tachado con «CANCELADO»; uno cambiado esta semana, con «CAMBIADO».
- [ ] Un día como hoy (si hay fotos de otros años) sale a la izquierda de la pregunta; sin fotos, la pregunta ocupa todo el ancho.
- [ ] Publicaciones con varias fotos: se pasan deslizando, con «1/3» y puntos. Doble toque, reacción. Los botones de abajo muestran cuántas reacciones y comentarios hay.
- [ ] La campana y el chat de arriba llevan un punto ámbar cuando hay algo nuevo.
- [ ] La barra de abajo flota sobre el contenido; nada importante queda tapado al final de cada pantalla (Recuerdos, Calendario, Familia).
- [ ] Con letra «Muy grande» todo se sigue leyendo y nada se corta. 🤖

Chat: el clip junto al cuadro de texto ofrece «Hacer una foto» (solo en el móvil), «Elegir una foto» y «Mandar un documento» (PDF, Word, hojas de cálculo…, hasta 25 MB). 🤖

- [ ] En el móvil, «Hacer una foto» abre la cámara y la foto llega al chat.
- [ ] Mandar un PDF desde el móvil y desde el PC: sale con su icono, nombre y tamaño; en los demás dispositivos aparece y al tocarlo se abre con el lector del móvil o del PC.
- [ ] En un dispositivo con una versión anterior, el documento se ve como «📎 nombre» (sin abrirse).

Sincronización entre los dos PC: la foto que tu hermana mandó al chat desde el móvil a las 20:33 no llegó a tu PC (llegó el mensaje, no la foto). Su PC llevaba sin hablar con el tuyo desde las 20:10 (el relevo decía «apagado») y la subida de la foto desde su móvil no se reintentaba si fallaba. Ahora: si la conexión de un PC con el relevo se queda colgada (tras suspender el PC o un corte de wifi) se da por perdida en menos de un minuto y se abre otra (antes podía no volver nunca); al volver a la app se reconecta enseguida; el móvil sube las fotos a todos los PC a la vez y, si falla, lo reintenta solo cada poco. 🤖

- [ ] Con los dos PC abiertos, tu hermana manda una foto al chat desde el móvil: llega a tu PC en unos segundos.
- [ ] Suspender un PC un rato y despertarlo: en menos de un minuto vuelve a recibir lo de los demás (lo de su móvil, lo del otro PC).
- [ ] La foto de las 20:33 debería llegar sola cuando tu hermana abra la app en el móvil con tu PC encendido (o cuando vuestros dos PC estén abiertos a la vez).

## Versión 0.2.6: reacciones en el chat y aviso de versión nueva al abrir (9 de diciembre, noche)

- [ ] Abrir un chat nada más entrar en la app (sin pasar por Inicio) y mantener pulsado un mensaje: arriba salen las reacciones de la familia (antes, a veces salía el menú sin ellas). Tocar una la pone; tocar la misma quita. 🤖
- [ ] Igual en el PC (mantener pulsado con el ratón) y en el móvil.
- [ ] Cada vez que se abre la app con una versión nueva publicada, la propone, aunque antes se dijera «Más tarde». Al volver a la app ya abierta, como mucho una vez por hora.
- [ ] Recién publicada una versión, al abrir la app se ve enseguida (ya no espera a que pase una hora desde la última vez que miró).

## Versión 0.2.5: mensajes al momento en el móvil fuera de casa (9 de diciembre, noche)

En el móvil fuera de casa los mensajes tardaban 5 s o más: cada minuto se volvían a probar, una a una, las direcciones de casa del PC (3 s cada una) antes de ir por el relevo, y las direcciones viejas de la invitación se probaban en cada envío. Ahora se va directo por la que funcionó, las de casa se comprueban aparte y a la vez, y el móvil espera a cada PC por separado. 🤖

- [ ] Con el móvil fuera de casa (datos móviles), los mensajes salen y llegan en 1-2 s, también tras un rato sin escribir.
- [ ] Al volver a casa (wifi), en un minuto como mucho pasa a usar la dirección de casa (Ajustes → Dispositivos y servidores lo muestra).
- [ ] Con dos PC en la familia, un mensaje escrito en uno llega al móvil sin esperar a pasar por el otro.

## Versión 0.2.4: arreglo de la unión desde fuera de casa (9 de diciembre, noche)

Arreglo urgente. Al guardar las direcciones de una invitación, la app añadía «:47800» también a la del relevo, que así no funcionaba: quien se unía desde fuera de tu casa (tu hermana) se quedaba en «Conectando con el PC de la familia…» para siempre. 🤖

- [ ] Tu hermana instala la 0.2.4 encima (PC: el instalador; móvil: el APK), sin cancelar la unión: al abrirla, entra sola en menos de un minuto.
- [ ] Si un intento falla, la pantalla de espera dice por qué («El último intento falló: …») aunque se esté reintentando.
- [ ] Las direcciones de máquinas virtuales del PC (VirtualBox, Hyper-V…) ya no se reparten en las invitaciones.

## Versión 0.2.3: chat con reacciones y notas de voz, y la app se actualiza sola (9 de diciembre, tarde)

Cambia la base de datos (versión 13). Instálala en el PC y en los móviles; sube «Familink 0.2.3» a GitHub con los dos archivos. 🤖 La prueba de sincronización real cubre lo marcado.

**Chat**
- [ ] **Reaccionar a un mensaje:** mantenlo pulsado; arriba salen las reacciones de la familia, grandes. Al tocar una, aparece debajo de la burbuja («❤️ 2» si son varias). Tocar la de debajo pone o quita la tuya; otra distinta la cambia. Dejando el dedo encima de una, se ve quién ha reaccionado. 🤖
- [ ] **Nota de voz:** con la caja de texto vacía, el botón de enviar es un **micrófono**. Tócalo: graba enseguida (círculo rojo y tiempo); «Enviar» la manda y «Cancelar» la tira. No hay que mantener pulsado. Como mucho 5 minutos. 🤖
- [ ] En la burbuja sale el reproductor (▶, barra y tiempo). En el otro móvil se oye (el audio baja solo); en la lista de chats y en los avisos sale «🎤 Nota de voz». 🤖
- [ ] Se puede responder a una nota de voz y reaccionar a ella.
- [ ] Un chat largo se abre rápido: se cargan los últimos 300 mensajes (las respuestas a mensajes más antiguos se siguen viendo). 🤖
- [ ] En el PC: grabar con el micrófono del ordenador también funciona.

**La app se actualiza sola** (para probarlo hace falta publicar después una versión más nueva, p. ej. una 0.2.4 de prueba; las versiones anteriores a esta aún mandan al navegador)
- [ ] Al abrir la app (o volver a ella), si hay una versión nueva publicada sale: «Hay una versión nueva: la X», con **Instalar ahora** y **Más tarde**. «Más tarde» no vuelve a preguntar hasta la próxima vez que se abra; el aviso de Inicio («Instalar») sigue ahí. Se mira como mucho una vez por hora. 🤖
- [ ] **En el móvil:** «Instalar ahora» descarga dentro de la app (barra con el %) y abre la pantalla de instalación de Android: solo hay que pulsar «Instalar». La primera vez Android pide permitir instalar desde Familink: activarlo y volver.
- [ ] **En el PC:** «Instalar ahora» descarga el instalador y lo abre; Familink se cierra, se actualiza y vuelve a abrirse sola, con todo igual.
- [ ] Si se corta la conexión a mitad, avisa y ofrece descargarla con el navegador. 🤖
- [ ] Ajustes → «Buscar versión nueva» hace lo mismo.

## Versión 0.2.2: sincronización más rápida y fotos en segundo plano (9 de diciembre, siesta)

No cambia la base de datos. Hay que instalarla **en el PC y en los móviles** (el PC con el instalador nuevo). Sube a GitHub una publicación «Familink 0.2.2» con `familink.apk` y `familink-instalador.exe`. 🤖 Una prueba nueva une de verdad un móvil a un PC (con su servidor) y comprueba todo lo marcado.

**Entrar antes**
- [ ] Al unirse un móvil nuevo, entra en cuanto llega su ficha, sin esperar al resto. En Inicio sale «Trayendo las cosas de la familia… Puedes ir usando la app» y después «Trayendo fotos de la familia: N de M», con una barra. 🤖
- [ ] Las fotos van apareciendo solas mientras usas la app.

**Datos móviles** (prueba en el móvil, con el wifi apagado)
- [ ] Si faltan muchas fotos (más de 30) y estás con datos móviles, Inicio pregunta «Faltan N fotos de la familia… Son unos X MB» con **Bajarlas ahora** y **Esperar al wifi**. Las pocas fotos nuevas de cada día bajan siempre. 🤖
- [ ] Al encender el wifi, siguen bajando solas.
- [ ] Ajustes → **Bajar fotos con datos móviles**: encendido, ya no pregunta. (En el PC no sale.)

**Más rápido**
- [ ] **Chat:** un mensaje llega al otro móvil en uno o dos segundos, también mientras se están bajando fotos (antes esperaba a que terminaran). 🤖
- [ ] **Fuera de casa** (móvil con datos): cada mensaje ya no pierde 3 segundos probando antes la dirección de casa del PC.
- [ ] **Entre dos PC** (cuando tu hermana tenga el suyo): lo que llega a uno pasa al otro al momento, no cada 20 segundos.
- [ ] Con una familia grande, la sincronización ya no lee el registro entero de cambios cada vez (era lo que más tardaba). 🤖

**Árbol**
- [ ] Añade padre o madre a alguien que tiene hermanos apuntados: pregunta «¿X también es padre o madre de…?» con los hermanos marcados (los que ya tienen dos padres, sin marcar). «Sí, enlazar» los pone como hijos.

## Versión 0.2.1: invitar con un enlace e instalador de PC (9 de diciembre)

No cambia la base de datos. Antes: publica el relevo (doble clic en `relevo\publicar.cmd`) y sube a una publicación de GitHub llamada «Familink 0.2.1» **los dos archivos** de `Para subir`: `familink.apk` y `familink-instalador.exe`. 🤖 Las pruebas cubren que el móvil busca el APK y el PC el instalador.

**Invitar (lo que pasó al invitar desde fuera)**
- [ ] Familia → Invitar a alguien → una persona: ahora sale **un enlace** (y su QR), no un código. «Enviar por WhatsApp» manda «¡Hola, X! Te invito…» con el enlace.
- [ ] Si el dispositivo desde el que invitas no conoce ningún servidor de la familia, sale un aviso rojo: haz la invitación desde el PC.
- [ ] **Abrir el enlace en un móvil:** la página dice «¡Hola, X!», ofrece **Descargar para el móvil** (y, con «¿Lo quieres para el otro tipo de dispositivo?», la del ordenador). **En el ordenador** ofrece primero la del ordenador.
- [ ] Pulsa «Copiar mi invitación», abre Familink → **«Tengo una invitación»**: sale sola, «¡Hola, X! Ya tenemos tu invitación…», con el botón **Entrar**. (Si copias la invitación con la pantalla abierta, aparece al volver a la app.)
- [ ] **Pantalla de espera:** ya no dice «Esperando…» mientras trabaja. Va diciendo «Conectando con el PC de la familia…» (o «por internet»), «Recibiendo los datos de la familia (N)…» y «Bajando fotos: N de M». Si falla, dice por qué en rojo («El PC de la familia está apagado», «No se puede conectar»…).
- [ ] **Se entra en cuanto llegan los datos**, sin esperar a las fotos: las miniaturas siguen llegando después (se ven aparecer en Inicio). Las fotos se bajan de 4 en 4 (antes de una en una, muy lento por el relevo).
- [ ] Con una invitación sin servidores (hecha en un móvil que no conocía el PC), la espera lo explica en rojo en vez de esperar para siempre.

**Usar Familink en otro dispositivo tuyo (sin pedir otra invitación)**
- [ ] Ajustes → **Usar Familink en otro dispositivo**: sale tu enlace personal («Este enlace es tu llave…»). «Enviármelo» para mandártelo a ti mismo.
- [ ] Abre ese enlace en el ordenador: la página dice «Entra en Familink en este dispositivo» y ofrece el instalador del ordenador.

**Instalador de PC (`familink-instalador.exe`)**
- [ ] Ábrelo en un PC (mejor uno que no sea el tuyo, o una cuenta de Windows distinta). Windows avisará de que «protegió el equipo»: «Más información» → «Ejecutar de todas formas». No pide permisos de administrador.
- [ ] Se abre Familink sola y aparecen los accesos **Familink** en el escritorio y en el menú Inicio. Si Windows pregunta por el cortafuegos, «Permitir».
- [ ] Entra con un enlace de invitación (o el tuyo): ese PC pasa a ser otro servidor de la familia y se baja también los originales (tarda).
- [ ] En **Configuración → Aplicaciones** aparece «Familink» con su versión; «Desinstalar» quita la app y los accesos, pero los datos de la familia (en Documentos) se quedan.
- [ ] Instalar otra vez encima (una versión nueva) cierra la app si estaba abierta y la vuelve a abrir, con todo igual.
- [ ] En el PC también sale el aviso «Hay una versión nueva» cuando se publique una (busca el instalador `.exe` de la publicación).

## Versión 0.2.0: Inicio nuevo, fechas, planes, ajustes e invitaciones (8 de diciembre, noche)

Cambia la base de datos (versión 12). Para el móvil, instala el APK nuevo encima (no se pierde nada). 🤖 Las pruebas automáticas cubren la lógica de cada punto marcado y dibujan Inicio (Destacados y la fila de botones), Ajustes y el resto con letra normal y al máximo.

**Inicio**
- [ ] **Destacados** (debajo de la pregunta de la semana): como mucho 2 tarjetas. Por orden: un plan al que no has contestado, con **Voy · Quizá · No voy** (al contestar, la tarjeta cambia o desaparece); un cumpleaños de esta semana; «Un día como hoy» (fotos de otros años); tu próximo plan. 🤖
- [ ] **La ✕ de cada tarjeta** la quita solo en ese dispositivo, con «Deshacer». No vuelve a salir. 🤖
- [ ] Ya no está la franja «Próximamente» de Inicio (sigue en Calendario).
- [ ] **Botones de cada publicación:** Reaccionar · Comentar · Compartir · Guardar, con el icono encima y el nombre debajo. Mantener pulsado «Reaccionar» sigue abriendo las reacciones de la familia.
- [ ] **Guardar:** pasa a «Guardada» y sale «Guardada en tu perfil». En tu perfil hay una pestaña nueva, **Guardadas** (solo la ves tú, y la ves igual en tu PC y tu móvil). Vuelve a tocar para quitarla. 🤖
- [ ] **Compartir:** abre WhatsApp u otra app con un texto («Jesús ha subido 3 fotos a Familink…») y el enlace de la página de Familink. **No salen las fotos**: solo el texto.

**Fechas de los recuerdos**
- [ ] **Publicar fotos antiguas:** la fecha sale de la foto (pone «(fecha de la foto)»); si la foto no la trae, pone «Hoy». Toca «¿Cuándo fue?» → **Sé el día · Sé el mes · Solo el año · No lo sé**. 🤖
- [ ] En el muro, una foto de hace años sale como «Ha subido un recuerdo de 1995» (o «de marzo de 1995»; «un recuerdo antiguo» si no se sabe).
- [ ] **Recuerdos → Fotos:** botón **«Sin fecha (N)»** arriba con las fotos sin fecha; las de «solo el año» salen agrupadas como «1995 (sin saber el mes)».
- [ ] **Poner fecha después:** abre una foto → «Cambiar fecha» → la misma hoja «¿Cuándo fue?». Desde «Sin fecha», al ponerle fecha pasa a su mes.
- [ ] «Un día como hoy» solo usa fotos con el día exacto. 🤖

**Planes**
- [ ] **¿A quién invitas?** al crear o cambiar un plan: «A toda la familia» (lo normal) o marcando personas. Todos siguen viendo el plan; **solo los invitados reciben avisos** y recordatorios. En el plan pone «Invitada toda la familia» o «N personas invitadas», y en «Respuestas» solo salen los invitados. 🤖
- [ ] **Cancelar un plan:** ⋮ arriba a la derecha → «Cancelar el plan» → «Sí, cancelarlo». Queda tachado en el calendario con «Cancelado», sale un aviso rojo en el plan y a los invitados les llega «ha cancelado el plan…». Se puede **volver a activar** desde el mismo menú. «Borrar el plan» también está en ese menú. 🤖
- [ ] **Compartir un plan** (icono de compartir arriba): texto para WhatsApp con el día, la hora, el sitio y «¿Vienes? Contesta en Familink».

**Ajustes (nuevo)**
- [ ] **Familia → ⚙ arriba a la derecha → Ajustes.** Ahí están ahora Avisos, Reacciones de la familia, Dispositivos y servidores y Copias de seguridad (ya no están sueltos en Familia).
- [ ] **Tamaño de letra:** Normal · Grande · Muy grande. Cambia toda la app al momento y solo en ese dispositivo. Con la letra del móvil ya al máximo, no crece más (tope de siempre).
- [ ] **Versión:** pone 0.2.0 y el botón «Buscar versión nueva».

**Versión nueva (solo Android)**
- [ ] Cuando subas un APK nuevo a GitHub, **pon la versión en el nombre de la publicación** («Familink 0.2.0»): la app compara con eso. Si hay una más nueva, sale en Inicio una tarjeta «Hay una versión nueva de Familink» con **Descargar** (abre la descarga en el navegador) y «Ahora no» (no vuelve a salir hasta la siguiente). La app mira como mucho una vez al día. 🤖

**Invitaciones**
- [ ] **«¡Hola, Rosa!»:** al invitar a alguien, en su móvil la pantalla de espera le saluda por su nombre. (En la página web del QR, solo después de publicar el relevo; ver abajo.)
- [ ] **Enlace para toda la familia** (solo admins): Familia → «Invitar a alguien» → abajo, «Enlace para toda la familia» → QR, «Enviar por WhatsApp» o «Copiar el enlace». Vale 7 días. 🤖
- [ ] Quien entra con ese enlace, cuando le llegan los datos, ve **«¿Ya estás en el árbol? Búscate y tócate»**: elige su ficha (salen las personas sin cuenta, también las que solo están en el árbol) o «No estoy: soy nuevo en la familia» y escribe su nombre. 🤖
- [ ] **A los admins les llega un aviso** (y sale en la campana): «Rosa ha entrado en la familia con el enlace general · Comprueba que es quien dice ser». Tocándolo se abre su ficha. 🤖
- [ ] Un enlace caducado dice «Este enlace caducó el …. Pide uno nuevo». 🤖
- [ ] **Bienvenida:** al terminar de entrar (con cualquier invitación), sale «¡Hola, Rosa! Ya estás en Robles…» con «Ver mi sitio en el árbol» y tres consejos; «Empezar» lleva a Inicio.
- [ ] **Antes de pedir permiso de avisos**, sale «¿Te avisamos?» explicando para qué (cumpleaños, planes, mensajes). «Sí, avisadme» → el móvil pregunta. «Ahora no» → no pregunta (se puede activar en Ajustes → Avisos). Pruébalo en un móvil o emulador nuevo (o tras borrar los datos de la app).
- [ ] **Relevo:** la página del QR cambia (saluda por el nombre, avisa si el enlace caducó y, si se abre un enlace compartido sin invitación, dice «¿Ya tienes Familink? Ábrela»). Para que se vea, publica el relevo con `relevo\publicar.cmd`.

**Arreglo**
- [ ] **Batería con el chat:** la lista de chats se volvía a cargar sin parar cada vez que cambiaba un ajuste del dispositivo (por ejemplo, al leer un chat). No se notaba en pantalla, pero gastaba batería. Mira si el móvil se calienta menos con la app abierta. 🤖

## Rediseño: aspecto nuevo (8 de diciembre)

Toda la app cambia de colores: verde salvia, azul pizarra y fondo gris claro, con tarjetas blancas planas, como en el vídeo de tu hermana. 🤖 Hay una prueba automática que dibuja Inicio, Recuerdos, Calendario, Familia y el menú «Crear» con letra normal y con letra al máximo (1,6×) y comprueba que nada se desborda.

- [ ] **Cabecera de Inicio:** logotipo «Familink» (la «Fa» sobre un círculo verde) y, a la derecha, chat y campana en botones redondos claros con su número en naranja. Si mantienes el dedo sobre el logotipo, sale el nombre de la familia.
- [ ] **Barra de abajo:** blanca y opaca (no transparente sobre las fotos); el «+» es un círculo blanco con borde verde y «Crear» debajo, a la altura de las demás etiquetas.
- [ ] **Letra del móvil al máximo:** el texto de las pantallas crece, pero las etiquetas de la barra se quedan en su tamaño para que «Calendario» quepa en una línea.
- [ ] **Texto secundario más legible:** horas, «Organiza…», «En 3 días», «Aún nada»… algo más grandes y más oscuros que antes.
- [ ] **Colores por persona** (portadas y avatares sin foto), **tarjetas de planes, cumpleaños, pregunta de la semana, cápsulas, voces y amigo invisible:** tonos apagados a juego. Mira que el texto blanco encima se sigue leyendo bien.
- [ ] **Modo oscuro** del móvil (si lo usas): que nada quede ilegible.
- [ ] **PC:** barra lateral blanca, con el logotipo arriba y el botón «Crear».

## Rediseño: barra nueva con «+» (8 de diciembre)

Cambia la base de datos (versión 11): la primera vez que abras la app tras recompilar, tarda un poco más.

- [ ] **Barra de abajo:** Inicio · Recuerdos · **+ Crear** · Calendario · Familia. Ya no hay pestaña Listas. El «+» no cambia de pantalla: abre «¿Qué quieres crear?».
- [ ] **«+» → Publicación, Plan, Pregunta y Voz:** cada opción abre lo suyo (subir fotos, nuevo plan, proponer una pregunta, grabar una historia). La ✕ cierra sin hacer nada. Pruébalo desde varias pestañas.
- [ ] **Inicio sin botón «Compartir»:** ahora se publica desde el «+». Con el muro vacío, el mensaje dice que pulses el «+».
- [ ] **PC (pantalla ancha):** la barra lateral lleva arriba el botón «Crear» y debajo las cuatro pantallas.
- [ ] **Listas dentro de un plan:** abre un plan → «Listas del plan» → «Añadir una lista» (sale «Qué lleva cada uno» ya escrito) → se abre la lista. Al volver, aparece dentro del plan. 🤖
- [ ] **Amigo invisible en un plan:** en el plan de Nochebuena → «Amigo invisible» → se crea con la fecha del plan como día del intercambio y aparece dentro del plan. El botón desaparece cuando ya hay uno. 🤖
- [ ] **Todas las listas:** Calendario → botón «Listas» arriba → salen todas (las de los planes, las de antes, los deseos y los amigos invisibles).
- [ ] **Deseos en el perfil:** en tu ficha (pestaña Ficha) → «Crear mi lista de deseos» o «Mis deseos». En la ficha de otro con lista: «Sus deseos». Como admin, en alguien sin cuenta (un niño): «Crear su lista de deseos».
- [ ] Desde el otro dispositivo, la lista creada en un plan aparece también dentro de ese plan (si el otro aún no está recompilado, la ve solo en «Listas»).

## Arreglos de tu ronda del 4 de diciembre (noche)

- [ ] **Recordatorios de planes.** Familia → ⚙ Ajustes → Avisos → botón «Probar un recordatorio dentro de 1 minuto». Pruébalo en el PC (deja la app abierta) y en el móvil (puedes cerrar la app y bloquear el móvil). Si llega, prueba uno de verdad: un plan dentro de 20 minutos con «Quince minutos antes».
  - En el PC ahora los lanza la propia app (es el PC de la familia y está casi siempre abierto): solo llegan con la app abierta.
  - En Android ahora llegan en su minuto (alarma exacta); antes Android podía retrasarlos mucho con el móvil en reposo.
  - Recuerda: los recordatorios son de cada dispositivo (los que eliges en el plan valen para ese móvil o ese PC).
- [ ] **Chat casi instantáneo.** Con la app abierta en los dos lados, un mensaje debe llegar en 1–2 segundos (antes 8–20). Pruébalo en casa (wifi) y con datos (por el relevo). Con la app en segundo plano sigue como antes (cada 20 s mientras esté abierta). 🤖
  - Vale para todo, no solo el chat: un «me gusta», un plan nuevo… salen al momento.
- [ ] **Foto del grupo, más a mano.** Toca la foto redonda de arriba en la conversación (lleva una camarita) → eliges la foto → **pantalla de recorte**: arrastra, acerca con los dedos, la rueda del ratón o los botones + y − → «Usar esta parte». También desde ⋮ → «Poner una foto», y en «Cambiar nombre o personas» tocando la foto.
- [ ] **Foto del chat de toda la familia:** igual, pero solo para admins (camarita y ⋮ → «Cambiar la foto» / «Quitar la foto»). Con una cuenta que no es admin no debe salir.
- [ ] **Foto de perfil:** también pasa por el recorte (toca la foto en la ficha).
- [ ] **Quitar a alguien:** ahora está en el menú ⋮ de arriba a la derecha en su ficha («Quitar a … de la familia»), además del botón rojo abajo del todo en la pestaña «Ficha». Prueba con «te borro». 🤖
  - Ojo: si no lo veías, puede que el PC no estuviera recompilado tras el último cambio; recompila esta vez.

## Pendiente de rondas anteriores
- [ ] **Árbol → crear cuenta:** mantén pulsada a alguien del árbol → «Crear su cuenta en la app» → confirmar → aparece en Familia y sale su código de invitación.
- [ ] Las personas que se crearon antes con cuenta (Bebe bobo, Scarlet, Mandoble…): mantenlas pulsadas en el árbol y apaga «También en la familia de la app» si no deben estar.
- [ ] **Próximamente:** un plan con hora desaparece una hora después de empezar. 🤖
- [ ] En el dispositivo de una persona quitada, al sincronizar sale «Ya no estás en la familia». Para volver: árbol → «Crear su cuenta en la app» → nueva invitación.
- [ ] Borrar un elemento de una lista: el «Deshacer» flota sobre la barra, tiene X y se confirma solo a los 5 s.
- [ ] Letra del móvil al máximo: Inicio, Voces vacío y calendario se ven bien.
- [ ] Árbol: «+ Hermano o hermana». Amigo invisible con 3 personas y una pareja excluida. 🤖
- [ ] Segundo móvil: restaurar una copia y centrar las dos ventanas.

### Relevo: conexión desde fuera de casa
- [x] PC: «Conectado al relevo» sin configurar nada. Móvil: «Sincronizado».
- [x] El QR escaneado con la cámara abre la página de invitación; la descarga funciona.
- [x] «Copiar mi invitación» en la página y en la app.
- [ ] Móvil con datos (sin wifi): crea algo → llega al PC enseguida, y al revés. En Dispositivos, la dirección de casa en naranja y la del relevo en verde.
- [ ] Cierra la app del PC → el móvil (con datos) dice «El PC de la familia está apagado». Ábrela → vuelve solo.

## Sigue pendiente de antes
- [ ] Cápsula de mañana (5 de diciembre): debe aparecer en Inicio «Se ha abierto una cápsula…» y llegar el aviso a las 9:00.
- [ ] Historias de voz: en el emulador no graban (es el micrófono del emulador); en el PC sí. Probar a escucharlas.

## Ya probado ✅
**4 de diciembre (noche):** avisos por persona y de otra persona (con jesus y jesus 2.0);
borrar mensajes; copiar invitaciones (página y app) y QR; APK instalado en el móvil real
(Play Protect); el segundo emulador arranca.

**4 de diciembre (tarde):** los avisos asoman en pantalla; plan creado en el PC aparece en el
móvil; apuntarse desde el PC a un plan del móvil; cambiar la hora; los tres interruptores
nuevos («Cada publicación nueva» apagado); avisos en el PC; editar los campos del plan;
chat de la familia con cita; grupo con mensaje, foto y cita; nombre Familink en todas
partes; relevo conectado.

**4 de diciembre (mañana):** permisos y avisos en Android, comentar desde el PC, exportar y
comprobar copias, listas (añadir, marcar, responsable, nota, borrar), deseos, cápsulas,
calendario (navegar, crear, borrar), PC redimensionando, reacciones personalizadas y
resumen, doble toque, historias del carrusel, voy/no voy, pregunta de la semana, amigo
invisible, grabar voz.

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
