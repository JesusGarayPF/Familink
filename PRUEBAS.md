# Pruebas pendientes a mano

Lo que hay que probar a mano en el emulador y en el PC. Las pruebas
automáticas (`flutter test`) ya cubren la lógica de cada punto marcado
con 🤖; esto es para comprobar que se ve y se usa bien.

Para empezar: abre el **Lanzador Familink**, marca «Recompilar» y pulsa
«Las dos a la vez». Esta vez hay que recompilar sí o sí: la base de datos
pasa a la versión 10 (avisos por persona y foto de grupo).

## Arreglos de tu ronda del 4 de diciembre (tarde)

### Importante para probar avisos y campana
En el PC y en el emulador entras como **la misma persona** (Jesus): por eso la
campana no tenía número y no llegaban avisos de planes. La app no te avisa de lo
que haces tú mismo, sea desde el dispositivo que sea. Para probarlo hace falta
que el otro dispositivo sea **otra persona** (p. ej. «jesus 2.0»): invítala desde
el PC (su ficha → «Invitar a la app») y entra con ese código en el segundo móvil.

### Lo que he cambiado
- [ ] **Próximamente:** un plan con hora desaparece una hora después de empezar (los de todo el día, al acabar el día). Mira Inicio y Calendario. 🤖
- [ ] **Avisos por persona:** Familia → Avisos. Lo que elijas vale en todos tus dispositivos (cámbialo en el PC y míralo en el móvil tras sincronizar). 🤖
- [ ] **Avisos de otra persona (solo admins):** en la ficha de alguien → «Avisos de …» → cambiar un interruptor → en su dispositivo sale igual. 🤖
- [ ] **Árbol:** «+ Persona nueva» ya no tiene el interruptor «También en la familia de la app»: queda solo en el árbol y no aparece en Familia. 🤖
- [ ] **Árbol → crear cuenta:** mantén pulsada a alguien del árbol → «Crear su cuenta en la app» → confirmar → aparece en Familia y sale su código de invitación.
- [ ] Las personas que se crearon antes con cuenta (Bebe bobo, Scarlet, Mandoble…): mantenlas pulsadas en el árbol y apaga «También en la familia de la app» si no deben estar.
- [ ] **Foto del grupo:** en un grupo → ⋮ → «Cambiar nombre o personas» → «Poner una foto». Se ve en la lista de chats y arriba en la conversación, también en el otro dispositivo. «Quitar la foto» vuelve al icono.
- [ ] **Descarga del QR (404):** la release de GitHub estaba marcada como «pre-release» y el enlace de «la última» se las salta. Ahora el relevo busca él mismo la versión más reciente con APK. **Vuelve a publicar el relevo** (doble clic en `relevo\publicar.cmd`) y prueba otra vez el botón «Descargar Familink».
- [ ] **Segundo móvil:** no arrancaba porque **no hay espacio en el disco**: necesita 7,4 GB y en C: quedan 2,5 GB. El lanzador ahora lo dice claramente en vez de quedarse esperando para siempre. Hace falta liberar unos 5 GB.

- [ ] **Quitar a alguien (admin):** en su ficha, abajo del todo, «Quitar a … de la familia» (rojo) → confirmar. Desaparece de Familia, de los chats y de los cumpleaños; lo que publicó sigue ahí. Si estaba en el árbol, sigue en el árbol sin cuenta. 🤖
- [ ] En el dispositivo de esa persona (p. ej. el segundo móvil), al sincronizar sale «Ya no estás en «familia»». Para volver: en el árbol → «Crear su cuenta en la app» → nueva invitación.
- [ ] **Play Protect** en tu móvil real: «Más detalles» → «Instalar de todos modos».

### Pendiente de tu ronda anterior
- [ ] Recordatorio «Quince minutos antes» de un plan: ¿llegó?
- [ ] Chat: Copiar, Borrar para todos; con el chat abierto no llegan avisos de esa conversación.
- [ ] Borrar un elemento de una lista: el «Deshacer» flota sobre la barra, tiene X y se confirma solo a los 5 s.
- [ ] Letra del móvil al máximo: Inicio, Voces vacío y calendario se ven bien.
- [ ] Árbol: «+ Hermano o hermana». Amigo invisible con 3 personas y una pareja excluida. 🤖
- [ ] Segundo móvil (cuando haya espacio): restaurar una copia y centrar las dos ventanas.
- [ ] Relevo con datos (cuando el QR descargue): ver la sección siguiente.

### Relevo: conexión desde fuera de casa
- [x] PC: «Conectado al relevo» sin configurar nada. Móvil: «Sincronizado».
- [x] El QR escaneado con la cámara abre la página de invitación.
- [ ] Móvil con datos (sin wifi): crea algo → llega al PC en ≈20 s, y al revés. En Dispositivos, la dirección de casa en naranja y la del relevo en verde.
- [ ] Cierra la app del PC → el móvil (con datos) dice «El PC de la familia está apagado». Ábrela → vuelve solo.
- [ ] «Copiar mi invitación» en la página → en la app, «Tengo un código» → pegar → entra.
- [ ] En un móvil real: instalar el APK descargado, entrar, y comprobar avisos y recordatorios (la versión de publicación se optimiza distinto que la de pruebas).

## Sigue pendiente de antes
- [ ] Cápsula de mañana (5 de diciembre): debe aparecer en Inicio «Se ha abierto una cápsula…» y llegar el aviso a las 9:00.
- [ ] Historias de voz: en el emulador no graban (es el micrófono del emulador); en el PC sí. Probar a escucharlas.

## Ya probado ✅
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
