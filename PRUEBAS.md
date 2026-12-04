# Pruebas pendientes a mano

Lo que hay que probar a mano en el emulador y en el PC. Las pruebas
automáticas (`flutter test`) ya cubren la lógica de cada punto marcado
con 🤖; esto es para comprobar que se ve y se usa bien.

Para empezar: abre el **Lanzador Familink**, marca «Recompilar» y pulsa
«Las dos a la vez». Para tu móvil real hace falta un APK nuevo (te lo genero
cuando quieras): los recordatorios y el chat instantáneo cambian también allí.

## Arreglos de tu ronda del 4 de diciembre (noche)

- [ ] **Recordatorios de planes.** Familia → Avisos → nuevo botón «Probar un recordatorio dentro de 1 minuto». Pruébalo en el PC (deja la app abierta) y en el móvil (puedes cerrar la app y bloquear el móvil). Si llega, prueba uno de verdad: un plan dentro de 20 minutos con «Quince minutos antes».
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
