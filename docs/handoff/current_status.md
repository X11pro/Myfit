# Estado actual

## Seguimiento 2026-12-29

- Activado invitado anónimo real en Supabase, demostraciones para invitados,
  vínculo de correo nuevo con OTP y borrado de identidad/archivos. La app
  abre el dashboard sin pedir perfil, y ahora pide consentimiento al enviar
  una foto a IA. Las cachés y bibliotecas locales quedan separadas por cuenta.
- GitHub Pages publica la landing, privacidad y soporte desde `gh-pages`.
- En el AVD se probó invitado → demostración → eliminación. El simulador
  iOS compiló e inició. Pasaron pruebas reales de API, y el ZIP de Chrome
  verificó un OTP de QA y subió una rutina a Supabase.
- Retomar en [el estado de la raíz](../../PROJECT_STATUS.md) y
  [las notas para Apple](../release/apple_review.md). Falta validar el
  vínculo por correo real y Chrome → iPhone físico, obtener la firma de
  distribución y completar App Store Connect.

## Seguimiento 2026-12-20

- Landing local en `website/`: estilo obsidiana, menta y durazno, texto
  EN-GB, seis capturas iPhone y sección Chrome → iPhone. Se verificaron
  imágenes, navegación y ausencia de desbordamiento en Chromium entre
  320 y 1440 px. Las instrucciones de vista previa están en `README.md`;
  falta decidir el alojamiento al publicarla.

## Continuidad AMARILLO 2026-12-18

- La app y la extensión llevan el nombre e icono **Killogram**; la ruta
  interna de Chrome sigue siendo `extensions/myfit-routine-builder`.
- **Chrome 0.2.6:** se quitó la pantalla de Supabase y se pasó el ajuste al
  empaquetado (`scripts/chrome/build_extension.py`). La instalación nueva
  abre **Sign in to sync**. El ZIP limita su permiso al proyecto configurado.
  Si la sesión vieja pertenece al mismo proyecto se conserva; si no, se
  descarta antes de cualquier llamada de autenticación. La configuración
  que se genera para cargar fuentes está ignorada por Git.
- Se validó en Chromium la primera apertura del ZIP, y se probaron OTP,
  guardado y migración de sesión con respuestas simuladas. Se verificó
  contra el proyecto real, sin enviar correos ni escribir datos, que acepta
  la clave pública empaquetada y tiene autenticación por email habilitada.
- En CachyOS pasaron `flutter analyze --no-pub` y `flutter test --no-pub
  test tool/stitch` (57 pruebas). Se verificaron los ocho entregables con
  SHA-256 en CachyOS y en la Mac mini.
- **Entregables de publicación:** seis capturas de iPhone 6,3″ aprobadas en
  inglés UK y sin contador, lámina Chrome → iPhone adicional y guía completa
  por idioma (EN-GB y ES). Se revisaron PDFs y PNGs después de retirar la
  configuración del recorrido público. Ubicaciones y contenido:
  [inventario de entrega](../release/killogram_delivery.md).
- Retomar en `PROJECT_STATUS.md`: envío real de una rutina Chrome → iPhone
  con la misma cuenta OTP, reproducción de una demostración en el iPhone
  físico y cierres de publicación. Los paquetes para las tiendas se
  prepararon; todavía no se enviaron a revisión.

## Seguimiento 2026-12-12

- **Marca móvil Killogram:** se cambió el nombre visible de la app y su icono
  en Android/iOS, a partir de `assets/branding/killogram-icon-3d.png`. Se
  conservaron los identificadores, la configuración de Supabase y la
  extensión Chrome. La nueva build se instaló sobre la anterior y abrió en
  el iPhone 16 y el AVD Pixel 10 Pro. Pasaron 51 pruebas Flutter, 6 recorridos
  de interfaz, auditoría de los recursos y compilación en ambos destinos.
- **Weekly routine:** cada bloque muestra un control de completado. Se puede
  tocar el bloque entero o el control; el borde menta y el tilde identifican
  los bloques terminados. La marca queda en el dispositivo para esa fecha y
  rutina y no altera la plantilla ni su sincronización. Pasaron 51 pruebas
  Flutter y 6 recorridos Stitch; la Release con el marcador se instaló y
  abrió en el iPhone 16 sin desinstalar. El usuario dio el visto bueno tras
  la instalación. La marca semanal vive en preferencias locales y es
  independiente de las series de la sesión activa.
- **Marcador de Entreno:** tocar el cuerpo de la tarjeta marca o desmarca
  todas las series de ese ejercicio en la sesión activa. El borde menta,
  el tilde y el texto **Completado** aparecen también al marcar la última
  serie individualmente. La flecha abre los detalles sin cambiar el estado
  y el marcador no inicia el descanso. El usuario confirmó que funciona
  en Android. La build instalada en el Pixel 10 Pro tiene el marcador de
  Entreno; para probar el marcador de Weekly routine allí falta actualizar
  la APK. `mobile_scanner` exige Android API 23 como mínimo. La actualización
  del AVD conservó datos al usar el mismo certificado debug de la Mac.
- **App:** demostraciones con miniatura y MP4 en Entreno y Weekly Routine.
  La búsqueda se abre desde **Ver ejercicio** cuando no hay coincidencia
  directa; muestra el equipo del resultado. `biceps` y `hammer curls`
  ofrecen variantes; el press inclinado o declinado combinado ofrece una
  demostración relacionada identificada como tal. La vista previa no
  cambia ejercicios, cargas ni repeticiones guardadas.
- **Workout:** Drop set marca la serie en curso como completada e inserta
  la siguiente con 25 % menos de peso y las mismas reps, sin iniciar REST
  ni alterar los objetivos de las series siguientes. Se retiró Warm-up y
  se eliminaron los rótulos KG/REPS repetidos dentro de los campos inline.
- **Chrome 0.2.5:** popup más alto, editor a página completa con traspaso de
  borrador, **Choose exercise** con 71 ejercicios coincidentes con Flutter,
  búsqueda y filtro por grupo. La selección conserva series, reps y kg;
  el guardado en Supabase es explícito.
- **Backend:** Supabase volvió a `ACTIVE_HEALTHY`. `exercise-demo` fue
  desplegada en el proyecto Myfit; autentica por Supabase Auth y usa
  AscendAPI Basic. La clave de prueba está como `RAPIDAPI_KEY` en Supabase.
  El plan sirve medios con marca de agua y tiene cobertura limitada.
- **QA:** `flutter analyze --no-pub` limpio, 49 pruebas Flutter y 6
  recorridos Stitch. En Chromium se ejercitaron el selector y el guardado
  con datos de prueba, tanto en popup como en pestaña completa. Con una
  cuenta temporal eliminada al terminar, la función real devolvió la búsqueda
  de press de banca con barra y MP4 accesibles para ese ejercicio,
  `Push-ups` y `Plank`; también se comprobaron las variantes de curl y la
  alternativa declinada. El iPhone 16 físico recibió la última build Release
  por USB mediante actualización sobre la instalación existente y abrió
  correctamente. Falta reproducir desde Flutter y confirmar Chrome → iPhone
  con la misma cuenta OTP.
- **Entorno:** `/Volumes/HDD/Github/Myfit` es la copia Git de la Mac mini
  (`Mariano@192.168.1.244`); `/Users/macmini/Projects/Myfit` es un espejo.
  Xcode 27.2 requiere iOS 15.0 como mínimo; Terminal en la sesión gráfica
  firmó con el equipo de desarrollo cuando SSH falló en el llavero.
  Ver [estado de reanudación](../../PROJECT_STATUS.md).

## Seguimiento 2026-11-22

- **Auditoría previa a release:** se consolidaron las tarjetas y los accesos duplicados de Home, Progress y Nutrición, junto con el formulario de peso y el guardado de comidas. Pasaron 44 pruebas y 6 recorridos de interfaz. La última build, incluida la revisión de Nutrición y de la paleta de rutinas, quedó instalada y abrió en el iPhone 16 físico (Release) y el Galaxy S23+ físico (APK ARM64 de prueba con la firma existente), sin desinstalar ni limpiar datos. [Detalle y pendientes de publicación](../release/first_release_audit.md).

- **Weekly Routine Editor:** nueva jerarquía inspirada en la captura: selector semanal con días de descanso, resumen por día, tarjetas diferenciadas para ejercicios, superseries y triseries y panel de biblioteca. La paleta Obsidian Kinetic reserva menta para selección/acción principal, usa durazno y coral en bloques y aplica los mismos acentos a los macros de Home y Nutrición. [Captura del editor](../qa/stitch-2026-11-22/weekly-routine-palette.webp). Verificado en Flutter; no instalado todavía.

- **Auditoría visual:** Flutter usa un único tema Stitch para pantallas, tarjetas y ventanas. Se corrigieron los diálogos de peso y CSV en Progress; la vista previa CSV conserva las filas sin partir y permite desplazamiento horizontal. Se revisaron Daily Meals y Add Meal, y se corrigieron desbordamientos en pantallas angostas en Perfil, Add Meal, Workout y gráficos detallados. Pasaron 42 pruebas, 6 recorridos de UI y la comprobación de 12 rutas en inglés y español. [Capturas y alcance](../qa/stitch-2026-11-22/README.md#auditoría-visual-de-la-app). Esta revisión no se instaló en dispositivos.

- **Nutrition:** Daily Meals ahora muestra un selector de categorías y solo la tarjeta elegida. La búsqueda sigue mostrando las coincidencias del día. En Add Meal, Nutrition totals queda plegado por defecto, conserva los valores al reabrir y se despliega si faltan calorías o proteína al guardar una comida con nombre. Validado en Flutter; esta revisión no se instaló.

- **Workout, revisión más reciente:** **Cargar rutina de [día]** aparece en Workout aunque ya haya series manuales. Los datos del plan tienen prioridad tras confirmar si hay un ejercicio coincidente; se conservan los que no coinciden y no se duplican las series al reaplicar. Al guardar, los ejercicios manuales adicionales cuentan para Progress y se pueden añadir selectivamente a la plantilla de ese día. Los formularios de Superset y Triset comparten el estilo con Add Set. Pasaron 39 pruebas y el recorrido adicional con capturas. Esta revisión se instaló y abrió en el iPhone 16 físico (Release, `devicectl`) y en el Pixel 10 Pro local (APK debug, `emulator-5554`, pantalla de bienvenida visible). No se desinstaló ni se limpiaron datos; falta QA del flujo autenticado en dispositivo.

- **Workout:** se rediseñaron **Add Set** y **Weekly Routine** según el ZIP de Stitch. Aplicar la rutina carga el día seleccionado una sola vez en un borrador vacío; las tarjetas de vista previa dejan de mostrarse al cargarlo. Se bloquean dobles guardados y nuevos duplicados de nombres de rutina o movimientos del mismo día (sin distinguir mayúsculas ni espacios repetidos). Las series iguales con números distintos se conservan y los conflictos existentes no se borran. [Comparación visual y verificación](../qa/stitch-2026-11-22/README.md). Validado en Flutter y Linux. Esta revisión local se instaló encima de la anterior, sin desinstalar ni limpiar datos, en el iPhone 16 físico (Release, instalación y apertura confirmadas con `devicectl`) y el Android local `Pixel_10_Pro` (`emulator-5554`, APK debug x86_64, instalación exitosa y actividad en primer plano). Pendiente revisar ambas pantallas en el iPhone y probar el guardado autenticado con Supabase real.

- La extensión Chrome **0.2.0** adopta el diseño del segundo ZIP: selector y semana compactos, tarjetas de series/superseries/triseries y pie fijo con **Push Routine to Mobile**. Conserva OTP y el documento de rutinas existente. Los campos kg/reps se aplican a las series del ejercicio; no se simulan parámetros por serie que el modelo no guarda. Se comprobó en Chromium con datos simulados el selector de día, edición, cambio de nombre y guardado con respuesta vacía `201`. [Comparación visual](../qa/stitch-2026-11-22/chrome-builder-comparison.webp). Pendiente validar OTP y recarga móvil contra Supabase real con la nueva UI.

- Se publicó la UI de Stitch en la rama secundaria `feature/stitch-mobile-ui` (`c4f37f1`), sin integrar en `main`.
- Se compiló e instaló la build Release correspondiente en el iPhone 16 físico desde una copia temporal de la Mac mini. CocoaPods estaba en `/opt/homebrew/bin`; la firma desde SSH falló con `errSecInternalComponent` y la compilación desde Terminal en la sesión gráfica funcionó. `devicectl` confirmó la instalación de `com.example.fitnessApp`. El lanzamiento remoto fue rechazado porque el iPhone estaba bloqueado; queda abrir la app desde su icono y verificarla en el dispositivo.

## Seguimiento 2026-11-20

- **Progress & Analytics** en `/dashboard/progress`: periodos 7D/30D/90D/1Y, media móvil de peso, registro de peso, barras de ingesta y objetivo, macros medios, e1RM Epley y volumen por ejercicio. Exportación CSV del periodo mediante vista previa y copia; los gráficos detallados previos siguen accesibles. No se afirma sincronización con HealthKit ni descarga cifrada.
- Entrega conjunta de las cinco vistas de Stitch, prompts y herramientas de seguimiento en la rama secundaria `feature/stitch-mobile-ui`. La APK debug x86_64 se compiló en una copia temporal de la Mac con su configuración Supabase y se instaló **sin borrar datos** en el AVD local `Pixel_10_Pro` (`emulator-5554`). Se abrió directamente Progress y se comprobó el título con UI Automator. El perfil del AVD no tenía registros en el periodo inicial. [Captura Android](../qa/stitch-2026-11-20/progress-android-local.webp) · [comparativa con datos de prueba](../qa/stitch-2026-11-20/progress-full.webp).
- Validación: `flutter analyze --no-pub` sin incidencias, 32 pruebas existentes y prueba del periodo/CSV en 412 × 884 y 412 × 2338. Próxima revisión: probar el aspecto del historial con los registros del usuario y texto ampliado; la última revisión iOS de Progress no se instaló.

- **Nutrition** tiene ruta `/nutrition` y acceso desde la navegación inferior. Reúne diario por fecha, macros reales, filtro local, accesos a foto/barcode/manual, grupos de comidas y galería. Los registros iniciados desde esta pantalla regresan al diario al guardar. No hay datos de hidratación, objetivos históricos ni plan de cenas en el modelo: se muestran azúcar/fibra, objetivos actuales y grupos sin registros. `flutter analyze`, 32 pruebas existentes y prueba de navegación por fecha/búsqueda en dos tamaños pasaron. [Captura de Nutrition](../qa/stitch-2026-11-20/nutrition-full.webp).

- **Review Meal Analysis** se abre al completar el análisis de una foto. Permite ajustar título, categoría, porción, macros e ingredientes antes de confirmar con el guardado existente. Los gramos de un ingrediente son una corrección para el reanálisis; no se inventan calorías ni confianza por ingrediente. Se comprobó que volver al peso inicial restaura los totales. Pasaron análisis, 32 pruebas existentes y la prueba de revisión/confirmación en dos tamaños; arrancó Linux. [Comparativa visual](../qa/stitch-2026-11-20/meal-review-full.webp). Quedan sin verificar cámara, IA remota y guardado autenticado en dispositivo para esta UI.

- Siguiente pantalla de Stitch: se implementó `Active Workout Logger` sobre `/workout/manual`, con controles de sesión y descanso, presets, serie activa, registro por fila, edición de kg/reps y rutina del día. Las marcas de ejecución son del borrador; Finish conserva el guardado existente. Las notas de serie se incluyen en las notas de sesión. Validación: `flutter analyze --no-pub`, 32 pruebas existentes, prueba del logger en dos tamaños y arranque Linux. [Comparación visual](../qa/stitch-2026-11-20/active-workout-full.webp); QA en dispositivo pendiente.

- Se implementó únicamente Home Dashboard según la captura de Stitch, con tema local a la pantalla, fotografía de gym y datos de los providers. Las modificaciones exploratorias de las otras pantallas y de Chrome se retiraron. La única adaptación fuera de Home es el parámetro compatible de los dos desplegables de onboarding para compilar con el Flutter local.
- Verificación del dashboard: `flutter analyze --no-pub`, 32 pruebas existentes, prueba de captura en dos tamaños y ejecución Linux. [Comparación y diferencias pendientes](../qa/stitch-2026-11-20/README.md). No se instaló esta revisión en los dispositivos físicos.
- El prompt general en inglés se dividió en 20 archivos independientes para pantallas, diálogos y estados de Chrome. Índice y contexto común: `prompts/pantallas/product-brief-en/README.md`. La colección de diseño anterior se conserva.

## Continuidad AMARILLO 2026-11-19

- Flujo iOS live preparado después de la sincronización Git: la Mac quedó en `24c0eba`; los tres archivos de UI que coincidían con el commit se guardaron en `stash@{0}` (`myfit-ui-backup-before-sync-24c0eba`) antes del pull, conservando los archivos sin seguimiento.
- Se creó `/Users/macmini/Projects/Myfit-live` como copia aislada para desarrollo. `scripts/git/watch_ios_live.sh` copia cada tres segundos solo archivos `.dart` de `lib/` desde CachyOS, sin eliminaciones ni secretos. El watcher inicial venció a los 10 minutos y se reemplazó por la unidad transitoria activa `myfit-ios-live-sync.service` de systemd de usuario; no está habilitada para arrancar tras reinicio. La sesión Flutter `myfit-ios-live` corre bajo `screen` en la Mac para el simulador `A048785F-667B-4FD7-97BD-CB97035601A4`. Se confirmó que el proceso Flutter existe, pero **aún no se verificó un hot reload completo**. Ver `docs/setup/macos_resume.md` para enviar `r`.
- La primera clonación local con hardlinks hacia `/Users/macmini/Projects/Myfit-hot-reload` falló; puede haber quedado una carpeta parcial. No borrarla sin inspección. La copia funcional es `Myfit-live`.
- Las instrucciones y el script live están sin commitear; no asumir que ya están en GitHub.
- Primera pasada visual: tema compartido azul grisáceo oscuro con acento menta, mejoras de jerarquía y estilos equivalentes en `extensions/myfit-routine-builder/styles.css`. El dashboard ya no muestra una variación de peso fija de 0.2.
- El emulador Android debe ser siempre el local de esta PC: `emulator-5554`. La APK debug se compiló en la Mac con su Flutter y configuración local, se copió temporalmente a `/tmp/opencode/` y se instaló sin borrar datos. El simulador iOS `A048785F-667B-4FD7-97BD-CB97035601A4` también ejecutó la UI nueva.
- La Mac está accesible por SSH en `Mariano@192.168.1.244` con `~/.ssh/id_ed25519_macmini`. Su copia Git real es `/Volumes/HDD/Github/Myfit`; `/Users/macmini/Projects/Myfit` es un espejo sin `.git`. Los tres archivos Dart de UI se copiaron a la copia Git de la Mac y están modificados allí: no sobrescribirlos ni hacer pull sin revisar.
- El iPhone físico sigue pendiente de instalación Release: Flutter por SSH reportó CocoaPods ausente o fuera del PATH. No se reinstaló la app del iPhone.
- Validación: 9 pruebas `manual_workout_screen_test.dart`, `node --check` para ambos JS de la extensión y `git diff --check` pasaron. `flutter analyze --no-pub` en CachyOS (Flutter 3.32.0) sigue con dos errores preexistentes de `initialValue` en onboarding; la Mac usa Flutter 3.47.6. La configuración local `dart_defines.local.json` falta en CachyOS y existe en la Mac; no copiar ni versionar secretos.
- Próximo paso: revisión visual en ambos simuladores y extensión recargada; comprobar la rutina `Prueba Chrome` con la misma cuenta, además de contraste y texto grande. No se ha validado esa sincronización end-to-end.

## Continuidad AMARILLO 2026-11-18

- Se aplicaron en Supabase remoto las cuatro migraciones que faltaban, incluida `20261117_000004_workout_routines.sql`; `public.workout_routines` existe con RLS en el proyecto enlazado `cyecalxewqcyxxglxloa`.
- Se probó la extensión Chrome con OTP real. Se corrigieron dos fallos de cliente: `JWT expired` ahora renueva la sesión con `refresh_token` o vuelve al acceso OTP, y el guardado acepta una respuesta exitosa vacía de Supabase.
- Los fixes de extensión están publicados como `c6f0238 Refresh expired extension sessions` y `5a52fdd Handle empty routine save responses`; recargar la extensión en `chrome://extensions` para usarlos.
- La navegación móvil de rutinas era poco visible: desde `Manual workout` ahora hay un botón de texto `Edit weekly routine`, y la pantalla `Weekly routine` incluye `Reload routines` para descargar manualmente la biblioteca remota. Está publicado como `7fb7afc Add manual routine refresh action`.
- Punto exacto de reanudación: en la Mac mini, hacer `git pull --ff-only origin main`, recompilar/instalar Myfit, autenticar con el mismo correo OTP de Chrome y comprobar `Manual workout` → `Edit weekly routine` → `Reload routines`. La rutina `Prueba Chrome` guardada desde la extensión debe aparecer.
- Verificación del bloque: `node --check extensions/myfit-routine-builder/popup.js`, `node --check extensions/myfit-routine-builder/options.js`, `git diff --check` y `flutter test test/features/workout/manual_workout_controller_test.dart` pasaron. En CachyOS, `flutter analyze` tiene dos errores preexistentes de compatibilidad en `onboarding_screen.dart` por `DropdownButtonFormField.initialValue`; no continuar asumiendo que el análisis completo está verde hasta resolverlos.

## Continuidad AMARILLO 2026-11-17

- Se implementó `extensions/myfit-routine-builder`, una extensión Manifest V3 para Chrome con UI oscura, navegación por días y edición de rutinas, ejercicios, sets, reps, kg, superseries y trisets.
- La extensión se configura localmente con `SUPABASE_URL` y la clave pública `SUPABASE_ANON_KEY`; solicita el mismo OTP por email que Myfit. No contiene ni acepta una clave `service_role`.
- La nueva migración `backend/supabase/migrations/20261117_000004_workout_routines.sql` crea `public.workout_routines` con una biblioteca JSON por usuario, timestamp y RLS. Aún no se aplicó al proyecto remoto: es el bloqueo inmediato para una prueba real.
- `weekly_workout_routine_controller.dart` ahora conserva SharedPreferences como cache/offline, carga la biblioteca remota tras autenticación y hace upsert tras cada edición local. La política de conflicto es last-write-wins.
- Carga de la extensión: abrir `chrome://extensions`, activar Developer mode y elegir `extensions/myfit-routine-builder` mediante Load unpacked. La guía completa es `docs/setup/chrome_routine_builder.md`.
- Validación: `node --check popup.js && node --check options.js`, `flutter test` (32 pruebas) y `git diff --check` pasaron. `flutter analyze` no tiene errores nuevos y conserva 8 avisos deprecados preexistentes.
- El simulador iOS actualmente utilizable es `iPhone 18 Pro` (`A048785F-667B-4FD7-97BD-CB97035601A4`); la app se compiló, instaló e inició con `xcrun simctl`. `Simulator.app` no está disponible en este equipo, por lo que `open -a Simulator` falla.
- La build Release se compiló y firmó para `Mariano's iPhone` (iPhone 16, UDID `00008140-0002313E1141801C`) usando `33SY9X526C`; `xcrun devicectl` confirmó su instalación. El intento de lanzamiento remoto fue rechazado porque el teléfono estaba bloqueado. Tras desbloquearlo, Myfit debe abrirse desde el icono sin Flutter conectado.
- Los cambios de Xcode de firma se incluyen. Mantener `.agent/skills/`, `.impeccable/`, `DESIGN.md` y `PRODUCT.md` sin seguimiento salvo instrucción explícita.
- Se corrigió el flujo OTP: tras `verifyOTP` correcto, `login_screen.dart` navega a `/onboarding` y deja que el router lleve los perfiles completos al dashboard. La Release con este fix se compiló e instaló en el iPhone 16; el único bloqueo de lanzamiento remoto fue la pantalla bloqueada del dispositivo.
- La verificación OTP se inicia automáticamente al ingresar seis dígitos, cierra el teclado y muestra estado de carga o un error inline para no depender de Snackbars ocultos.
- Se configuró `flutter_localizations` con `en_GB` para fechas Material y se unificó la presentación de fechas en `DD/MM/YYYY`. Las claves guardadas/remotas siguen ISO para orden y compatibilidad.
- Punto exacto de reanudación: aplicar la migración, probar OTP y una sincronización browser -> Flutter con la misma cuenta y resolver cualquier fallo antes de continuar con Health Connect/HealthKit o release closure.

## Continuidad AMARILLO 2026-11-16

- Se aplicó un rediseño dark minimalista sin alterar la lógica ni las rutas existentes: superficies verde bosque, verde menta para progreso y coral para estados de energía/acción.
- `dashboard_screen.dart` prioriza balance diario, macros, acciones rápidas, actividad, gasto, peso, historial y progreso. La navegación mantiene inicio, entreno, nutrición y progreso.
- `onboarding_screen.dart`, campos, botones y tarjetas comparten el sistema visual. La barra superior quedó simplificada a volver y menú de más opciones.
- El flujo OTP incorporado en el worktree muestra seis celdas, ofrece reenvío con contador y tiene tests específicos.
- Se añadió `.agent/plans/2026-11-16-ui-ux-refresh.md` con la dirección visual y las verificaciones.
- El AVD `Pixel_10_Pro` se inició como `emulator-5554`; la build debug se compiló, instaló y abrió con `flutter run -d emulator-5554 --no-resident`.
- Verificación actual desde `mobile/fitness_app`: `flutter test` pasó con 32 pruebas; `flutter analyze` no tiene errores y muestra 8 avisos informativos deprecados preexistentes; `git diff --check` pasó.
- Punto exacto de continuación: hacer QA visual móvil del rediseño, completar firma Android/privacy policy/soporte export-delete y consolidar guest a cuenta con rehidratación remota. No reiniciar OTP, barcode, foto IA, timers ni export/delete salvo regresión.
- Entrega publicada en `origin/main`: `eeea9bd Refresh dark UI and continuity`.
- `.agent/skills/impeccable/` permanece sin seguimiento de forma intencional; pertenece a una inicialización externa y no se debe incluir en commits de Myfit.

## Resumen

El repo quedo listo para continuar en CachyOS con una app Flutter guest-first pero ya muy cerca de `v1.0`: auth OTP funcional, persistencia remota base para `weight + manual meals + meal photos + manual workouts`, export/delete remoto minimo, release Android base saneada, idioma ingles por defecto, selector `EN / ESP`, light mode, top bar global, barcode/AI/comida conectados a Supabase/OpenRouter, y timers de workout ya probados en dispositivo.

## Continuidad AMARILLO 2026-10-12

- Inicio de la primera iteracion UX/UI light: superficies claras y flujo de workout centrado en sets.
- Paleta visual acordada: regla 60-30-10 con neutros claros como base, carbón para estructura y naranja energético para CTAs; rojo queda limitado a errores y verde a estados positivos.
- El onboarding ahora pide un perfil energético breve: peso, altura, fecha de nacimiento, sexo opcional y actividad diaria baja/media/media-alta/alta. Con perfil completo, el gasto diario usa Mifflin-St Jeor y actividad fuera del gym; sin perfil completo usa el cálculo anterior como fallback.
- Después de login OTP o entrada guest, el perfil energético completo es obligatorio antes de abrir dashboard. El usuario puede volver a editarlo tocando `Gasto diario estimado` en dashboard.
- Los sets se resumen en tarjetas desplegables por ejercicio; al abrirlas, `KG` y `REPS` se editan directamente. RPE, grupo muscular y acciones secundarias permanecen fuera del flujo rapido.
- Se crearon `docs/product/app_roadmap_visual.md` y `docs/product/function_family_tree.md`. `PROJECT_STATUS.md` en la raiz contiene el punto breve de reanudacion.
- Plan asociado: `.agent/plans/2026-10-12_light_workout_ux_execplan.md`.
- `flutter test test/features/workout/manual_workout_screen_test.dart` y `flutter test` pasaron. `flutter analyze` no introdujo errores; conserva 10 avisos deprecados previos.
- En macOS local, Myfit compiló, se instaló e inició en `iPhone 18 Pro` Simulator (`AB8AD4CB-BE80-4011-B664-3B062DC0EB07`) y Supabase inicializó. La sesión debug perdió conexión después del arranque con `The Dart compiler exited unexpectedly`; falta confirmar estabilidad de hot reload.
- La continuidad documental se commiteó y subió a `origin/main` como `7f766d5 Add visual roadmap and continuity status`.
- `flutter test` completo pasó después del perfil energético y el flujo post-login. La build actual volvió a iniciarse en `iPhone 18 Pro` con Supabase correcto.

## Continuidad AMARILLO 2026-08-16

- La QA real Android, incluidas sus pruebas secundarias, quedo aprobada por el usuario en `SM S916B`.
- El AVD `Pixel_10_Pro` esta iniciado como `emulator-5554`, Android 17 API 37 x86_64.
- Se genero e instalo la build debug actual con `scripts/flutter/reinstall_android_debug.sh emulator-5554`; usa `dart_defines.local.json` y queda en `mobile/fitness_app/build/app/outputs/flutter-apk/app-debug.apk`.
- La Mac mini responde por SSH como `Mariano@192.168.0.105` con la clave local `~/.ssh/id_ed25519_macmini`. El usuario remoto real es `macmini` y el repo esta en `/Users/macmini/Projects/Myfit`.
- `myfit-macmini-sync.service` esta activo como servicio de usuario en CachyOS. Ejecuta `scripts/git/watch_sync_to_macmini.sh` y replica cada 3 segundos los cambios fuente a la Mac mini por `rsync`.
- El watcher excluye secretos y artefactos generados: `.git`, `.dart_tool`, `build`, `.env`, `.env.local`, `dart_defines.local.json`, `ios/Pods`, `ios/.symlinks` y `macos/Flutter/ephemeral`.
- La primera ruta intentada `/Users/Mariano/Documents/Github/Myfit` no existia. No reutilizarla: la ruta correcta ya esta configurada en `AGENTS.md` y `docs/setup/macos_resume.md`.
- En la Mac mini: ejecutar `open -a Simulator`; despues, desde `/Users/macmini/Projects/Myfit/mobile/fitness_app`, ejecutar `flutter run -d ios`. Con la app corriendo, `r` aplica hot reload a cambios Dart sincronizados; cambios nativos requieren reiniciar.

Revision de continuidad: 2026-08-16. El ultimo bloque local mejora el tracker de gym y la reproducibilidad de builds con Supabase; la QA real Android, incluido el tono REST con `BytesSource` WAV y MIME explicito, esta aprobada en `SM S916B`.

Ultimo estado exacto antes de pausar:

- `manual meals`, `meal photos`, `daily weight` y `manual workouts` ya tienen base hibrida `guest local / auth remoto`.
- La nueva Edge Function `user-data-manage` ya esta desplegada y ofrece `export` + `delete` remoto por usuario autenticado.
- La release Android ya usa `applicationId = com.x11pro.myfit`, label `Myfit` y package nativo corregido en `MainActivity`.
- El warning de Samsung sobre `16 KB compatibility` desaparecio cuando se desinstalo la app vieja `debug` (`com.example.fitness_app`) y se dejo solo la app nueva `release` (`com.x11pro.myfit`).
- `Duration (min)` del workout manual ya no se pisa mientras se edita y `Duration (min)` / `Calories burned` quedaron marcados como opcionales.
- El flujo de auth ya no rebota a splash al pedir OTP, el back funciona mejor y el welcome autenticado muestra `Open app`.
- `meal photo` ahora permite editar ingredientes y peso total, y el cambio de peso recalcula macros localmente en forma proporcional sobre la ultima base IA.
- Si el usuario vuelve a tocar `Analyze with AI` despues de corregir ingredientes o peso, el backend recibe esas correcciones como prioridad para recalcular.
- `mobile_scanner` se actualizo a `7.3.0` para atacar la pantalla negra del scanner de barcode en Android moderno.
- `flutter analyze` y `flutter test` pasaron correctamente despues de todos estos cambios.
- El siguiente punto exacto NO es rediseñar UI/UX total todavia: primero hay que ejecutar QA real guiada en Android y confirmar `export/delete + rehidratacion real`.
- La QA critica ya se ejecuto y aprobo en `SM S916B`: OTP y sesion persistente, barcode con camara, foto IA con correcciones, timers, sync/rehidratacion tras reinstalar, export y borrado remoto.
- El dashboard ya agrega y muestra los tiempos total, activo y de descanso de las sesiones manuales del dia.
- QA detecto y se corrigio un overflow vertical del historial diario y la falta de acceso para editar/borrar comidas sin foto; Food Gallery ahora incluye todas las comidas guardadas.
- El temporizador REST ya no se activa ni se reinicia al agregar, editar o repetir un set: solo se controla manualmente desde su boton.
- El temporizador REST ahora se detiene automaticamente al alcanzar el objetivo, guarda ese ciclo y vuelve a `Ready`; no continua en tiempo positivo y conserva el objetivo configurado para el proximo descanso.
- Una sesion nueva de gym recibe por defecto la fecha `YYYY-MM-DD` como nombre. Si se cambia la fecha antes de personalizar el nombre, se actualiza; un nombre escrito por el usuario se conserva.
- Los ejercicios del workout manual se muestran plegados por defecto, con nombre y cantidad de sets; al tocar cada ejercicio se despliegan sus sets y acciones de editar/eliminar. Cada cabecera usa borde, esquinas redondeadas y recorte del efecto de toque.
- Ya existe la biblioteca local-first de rutinas semanales en `/workout/routine`: permite crear varias rutinas con nombre, elegir la activa, renombrarla, borrarla y actualizar cada bloque normal/superserie/triserie. Cada ejercicio comienza con 3 sets, 10 reps y 0 kg; una sesion nueva vacia carga bajo demanda la rutina activa correspondiente a su fecha, incluidos los pesos configurados.
- El catalogo de ejercicios de Chest, Back, Shoulders, Biceps y Triceps usa la lista proporcionada por el usuario; el grupo Legs se mantuvo sin cambios.
- La alerta REST emite dos tonos consecutivos con `AudioPlayer` y `BytesSource` WAV en memoria, usando `mimeType: 'audio/wav'` y `mixWithOthers` para no solicitar foco exclusivo. El preview y el final de REST de 1 segundo fueron aprobados en `SM S916B`, sin interrumpir audio externo.
- Las credenciales de Supabase son `dart-define` de compilacion, no se guardan en la app. Una APK creada sin `--dart-define-from-file=dart_defines.local.json` muestra el aviso de credenciales faltantes aunque se hubieran usado en una compilacion anterior. En CachyOS usar `scripts/flutter/save_local_dart_defines.sh` y `scripts/flutter/reinstall_android_debug.sh` para restaurar la configuracion local e impedir esa reinstalacion incorrecta; el instalador genera una APK universal para emulador x86_64 y telefonos ARM.

## Estado de diseño / Stitch

- El usuario ya compartio varias tandas de pantallas hechas en Google Stitch / Figma.
- La base visual mejor posicionada se identifico como `Equilibrium Dark`.
- Las pantallas mejor valoradas hasta ahora para tomar como base son:
  - `Account Settings`
  - `Log Food (Unified)`
  - `Workout Tracker (Unified)`
  - `Progress (Unified)`
  - `Sign In (Unified)`
  - `Sign In (OTP Verification)`
  - `Log Weight (Modal)`
- Falta decidir o pulir antes de implementar el rediseño completo:
  - `Dashboard` final
  - `Welcome` final
  - `Barcode scanner / result`
  - `Shared Food Catalog`
  - `Empty/Error states`
- El siguiente punto exacto al retomar diseño es revisar la hilera superior de la ultima tanda de pantallas compartidas por el usuario y marcar pantalla por pantalla: `usar`, `descartar` o `repetir`.

## Estado de codigo

- Remoto configurado: `origin -> https://github.com/X11pro/Myfit.git`.
- App Flutter real creada en `mobile/fitness_app`.
- Plataformas generadas: `android`, `ios`, `linux`, `macos`, `web`, `windows`.
- Scaffold actual:
  - `welcome/splash` con selector `EN / ESP`
  - `onboarding`
  - `dashboard`
  - `manual food entry`
  - `daily summary + daily weight` local-first
  - `meal photo attach` y boton `Analyze with AI`
  - router con `go_router`
  - estado con `Riverpod`
  - perfil guest persistido localmente con `shared_preferences`
- Bootstrap de Supabase preparado en `lib/core/bootstrap.dart`.
- Migracion inicial SQL creada en `backend/supabase/migrations/20260612_000001_initial_schema.sql`.
- Segunda migracion creada y aplicada en remoto: `backend/supabase/migrations/20260620_000002_food_items_shared_catalog.sql`.
- Migraciones nuevas ya aplicadas en remoto:
  - `backend/supabase/migrations/20260711_000003_manual_workout_remote_fields.sql`
  - `backend/supabase/migrations/20260711120001_meal_photos_storage.sql`
- ExecPlans relevantes:
  - `.agent/plans/20260612_supabase_auth_profiles_execplan.md`
  - `.agent/plans/20260620_manual_food_entry_execplan.md`
  - `.agent/plans/20260627_gym_diet_progress_execplan.md`
  - `.agent/plans/2026-06-28-gym-progress-metrics.md`

## Cambios implementados en esta etapa reciente

- `mobile/fitness_app/lib/features/splash/presentation/splash_screen.dart`
  - bienvenida en dark mode,
  - ingles por defecto,
  - selector `EN / ESP`,
  - entrada directa sin auth.
- `mobile/fitness_app/lib/shared/app_state.dart`
  - carga de sesion actual si existe,
  - fallback a perfil guest local,
  - persistencia local de onboarding con `shared_preferences`.
- `mobile/fitness_app/lib/features/onboarding/presentation/onboarding_screen.dart`
  - textos bilingues,
  - guardado local en guest mode,
  - redireccion al dashboard.
- `mobile/fitness_app/lib/features/dashboard/presentation/dashboard_screen.dart`
  - dark mode base,
  - acciones rapidas,
  - lectura de comidas manuales locales,
  - lista de comidas del dia,
  - acceso a catalogo compartido,
  - resumen diario local,
  - peso diario local,
  - historial diario local.
- `mobile/fitness_app/lib/features/food/`
  - primer flujo local-first de `manual food entry`,
  - pantalla para aportar productos al catalogo compartido,
  - soporte para OCR/AI de etiquetas y score nutricional `0-5`,
  - fotos locales por comida,
  - edicion/borrado,
  - persistencia local durable,
  - macros extendidas por comida: carbohidratos, grasas, azucar y fibra,
  - guardado local del `confidence` devuelto por AI para fotos de comida.
- `mobile/fitness_app/lib/features/workout/`
  - registro manual local-first de sesiones de gym,
  - carga manual de sets, reps, peso y RPE opcional,
  - guardado por fecha para seguimiento historico,
  - borrado local de sesiones,
  - edicion de sesiones existentes,
  - edicion y borrado de sets cargados,
  - `repeticiones` visibles junto a `sets` en resumenes de sesion y dashboard.
- `mobile/fitness_app/lib/features/dashboard/`
  - targets diarios derivados de `goal + peso + actividad laboral + calorias de entrenamiento`,
  - recomendaciones simples de rutina y foco nutricional segun objetivo,
  - diagrama de progreso para peso levantado, peso corporal, calorias quemadas y vista combinada,
  - pantalla separada de progreso,
  - filtro por ejercicio para la vista de fuerza,
  - selector de metrica de fuerza entre `peso maximo`, `volumen` y `1RM estimado`,
  - agrupado diario corregido para sumar calorias y volumen por fecha,
  - CTA principal del dia,
  - secciones plegables para movil,
  - grafico de progreso tipo linea/area.
- `mobile/fitness_app/lib/shared/widgets/app_top_bar.dart`
  - top bar reusable con iconos de `back`, `home` y `menu`,
  - accesos rapidos globales desde menu a dashboard, profile, meal, workout, progress y welcome.
- `mobile/fitness_app/lib/features/auth/`
  - login screen alineada con ingles por defecto y traduccion al espanol via `AppStrings`.
- `mobile/fitness_app/lib/features/auth/presentation/login_screen.dart`
  - split implicito `email -> verify code` por ruta,
  - fix de back navigation,
  - layout estable con teclado,
  - acciones nuevas `Export my data` y `Delete my data` para usuarios autenticados.
- `mobile/fitness_app/lib/features/auth/application/account_data_service.dart`
  - cliente Flutter para invocar `user-data-manage`.
- `mobile/fitness_app/lib/features/auth/application/auth_controller.dart`
  - helper para limpiar providers sincronizados localmente al borrar datos remotos.
- `mobile/fitness_app/lib/shared/app_language.dart`
  - limpieza de textos mezclados EN/ES para dashboard, auth y workout,
  - helpers de localizacion para labels de sets, reps y progreso,
  - nuevos labels para metricas de fuerza y `reps today`,
  - mensajes mas claros para errores de red/servidor,
  - textos de export/delete y labels opcionales en workout.
- `backend/supabase/functions/food-catalog-upsert/index.ts`
  - edge function para extraer datos desde OCR/AI y guardar `food_items` compartidos.
- `backend/supabase/functions/meal-photo-analyze/index.ts`
  - edge function para analizar foto de comida y estimar nombre, calorias, proteina, carbohidratos, grasas, azucar, fibra y confianza.
- `backend/supabase/functions/_shared/openrouter.ts`
  - helper compartido para llamar OpenRouter con `qwen/qwen3-vl-8b-instruct` y parsear JSON multimodal.
- `backend/supabase/migrations/20260620_000002_food_items_shared_catalog.sql`
  - indice unico para catalogo compartido por `source + source_id`,
  - columnas `nutrition_quality_score` y `nutrition_quality_reason`.
- `mobile/fitness_app/lib/features/food/presentation/shared_food_catalog_screen.dart`
  - alta de productos compartidos,
  - foto de etiqueta,
  - OCR/manual input,
  - score nutricional `0-5`,
  - migrada a la nueva base visual premium compartida.
- `mobile/fitness_app/lib/shared/ui/`
  - nueva base visual reusable con `theme/` y `widgets/` compartidos.
- `mobile/fitness_app/lib/app/app.dart`
  - la app ya usa `AppTheme.dark()` como fuente visual central.
- `mobile/fitness_app/test/widget_test.dart`
  - test actualizado al welcome screen en ingles por defecto,
  - test del cambio a espanol desde el selector de idioma.
- `mobile/fitness_app/test/features/food/manual_food_entries_controller_test.dart`
  - test de persistencia local y resumen nutricional para macros extendidas y confianza.
- `mobile/fitness_app/test/features/dashboard/daily_targets_calculator_test.dart`
  - test de calculo de objetivos diarios, recomendaciones por goal y filtro de progreso por ejercicio,
  - test de `training volume`, `estimated 1RM` y suma diaria de calorias por multiples sesiones.
- `mobile/fitness_app/test/features/workout/manual_workout_controller_test.dart`
  - test de persistencia local y actualizacion de sesiones gym con sets y fecha.
- `mobile/fitness_app/lib/features/workout/presentation/manual_workout_screen.dart`
  - fix del crash al abrir `Log Workout` por lectura reactiva en `initState`.
- `mobile/fitness_app/lib/features/workout/application/manual_workout_controller.dart`
  - provider de ejercicios recientes para sugerir carga rapida dentro de la sesion.
- `mobile/fitness_app/lib/features/workout/presentation/manual_workout_screen.dart`
  - boton `Repeat last` para duplicar el ultimo set cargado,
  - chips con ejercicios recientes al agregar sets nuevos,
  - campo `Sets` para crear multiples series iguales de una vez,
  - selector visual de `RPE` con valores `6-10` y medios puntos,
  - flujo reordenado a `muscle group -> exercise`,
  - dropdown de ejercicios populares por grupo muscular,
  - opcion de `custom exercise` cuando el ejercicio no esta en la lista.
- `mobile/fitness_app/lib/features/food/presentation/shared_food_catalog_screen.dart`
  - validacion previa de configuracion Supabase,
  - manejo mas robusto de respuestas incompletas o errores de Edge Functions.
- `mobile/fitness_app/lib/features/food/presentation/barcode_scanner_screen.dart`
  - migrado a `MobileScannerController` explicito,
  - manejo de lifecycle y errores,
  - preparado para probar fix de pantalla negra en Android.
- `mobile/fitness_app/lib/features/food/presentation/manual_food_entry_screen.dart`
  - validacion previa de configuracion Supabase,
  - manejo mas robusto de respuesta AI,
  - normalizacion de `confidence` entre `0` y `1`,
  - subida remota de `meal photos` a Storage para usuarios autenticados,
  - signed URL remota para preview de foto,
  - cleanup best-effort de fotos viejas,
  - campo de `peso de la comida` editable,
  - campo de `ingredientes` editable,
  - recálculo automático de macros al cambiar el peso,
  - reanálisis IA priorizando ingredientes y peso corregidos por el usuario,
  - migrada a la nueva base visual premium compartida.
- `mobile/fitness_app/lib/features/auth/presentation/login_screen.dart`
  - migrada a la nueva base visual premium compartida.
- `mobile/fitness_app/lib/features/food/presentation/food_gallery_screen.dart`
  - migrada a la nueva base visual premium compartida.
- `mobile/fitness_app/lib/features/dashboard/presentation/progress_screen.dart`
  - migrada a la nueva base visual premium compartida.
- `mobile/fitness_app/lib/features/dashboard/presentation/dashboard_screen.dart`
  - rehecha y refinada sobre la nueva base visual para acercarse al diseño premium de referencia.
- `mobile/fitness_app/lib/features/splash/presentation/splash_screen.dart`
  - rehecha sobre la nueva base visual premium.
- `mobile/fitness_app/lib/features/workout/presentation/manual_workout_screen.dart`
  - migración parcial a la base visual nueva; sigue siendo la siguiente pantalla principal a pulir.
- `mobile/fitness_app/lib/features/food/application/manual_food_entries_controller.dart`
  - persistencia hibrida local/remota,
  - sync remoto de `meal_entries`,
  - soporte para `photo_id`, `remotePhotoId` y `remotePhotoStoragePath`,
  - soporte persistido para `estimatedGrams` e `ingredientsText`.
- `mobile/fitness_app/lib/features/food/domain/manual_food_entry.dart`
  - nuevos campos `remotePhotoId`, `remotePhotoStoragePath`, `estimatedGrams` e `ingredientsText`.
- `mobile/fitness_app/lib/features/food/presentation/widgets/meal_photo_view.dart`
  - soporte para `NetworkImage` ademas de `FileImage` y `data:`.
- `mobile/fitness_app/test/features/workout/manual_workout_controller_test.dart`
  - test nuevo para sugerencias de ejercicios recientes sin duplicados,
  - verificacion explicita de persistencia local de `RPE` por set.
- `mobile/fitness_app/test/features/workout/manual_workout_screen_test.dart`
  - test del flujo UI para crear multiples sets iguales desde el dialogo.
- `mobile/fitness_app/lib/features/workout/domain/manual_workout_session.dart`
  - nuevos campos persistidos para `totalDurationSeconds`, `activeDurationSeconds` y `restDurationSeconds`.
- `mobile/fitness_app/lib/features/workout/application/manual_workout_controller.dart`
  - compatibilidad local-first para guardar y leer los nuevos tiempos sin romper sesiones viejas.
- `mobile/fitness_app/lib/features/workout/presentation/manual_workout_screen.dart`
  - cronometro general manual de entrenamiento,
  - timer REST con countdown negativo y overtime positivo,
  - guardado real de `tiempo total`, `tiempo activo` y `tiempo de descanso`,
  - alerta de sonido seleccionable,
  - vibracion opcional al llegar `REST` a `0`,
  - preview automatico del sonido al cambiar la opcion elegida,
  - estado visual del boton REST en rojo/verde segun countdown u overtime,
  - fix para que `Duration (min)` no se sobreescriba mientras el usuario tipea.
- `mobile/fitness_app/lib/features/dashboard/application/daily_weight_controller.dart`
  - persistencia hibrida local/remota para peso diario.
- `mobile/fitness_app/lib/features/workout/application/manual_workout_controller.dart`
  - persistencia hibrida local/remota para workouts manuales y sets.
- `mobile/fitness_app/lib/features/dashboard/application/daily_targets_calculator.dart`
  - las rutinas recomendadas por goal ya salen en ingles cuando la app esta en ingles; no quedan hardcodeadas solo en espanol.
- `mobile/fitness_app/lib/features/workout/application/manual_workout_controller.dart`
  - agregado reutilizable de tiempos total, activo y descanso para los workouts del dia.
- `mobile/fitness_app/lib/features/dashboard/presentation/dashboard_screen.dart`
  - resumen de actividad con desglose agregado de tiempos total, activo y descanso.
- `mobile/fitness_app/lib/shared/app_language.dart`
  - nuevos textos para alertas REST, sonido, vibracion y labels relacionados.
- `mobile/fitness_app/pubspec.yaml`
  - nuevas dependencias `audioplayers` y `vibration` para alertas de descanso en Android.
- `mobile/fitness_app/pubspec.yaml`
  - `mobile_scanner` actualizado a `7.3.0`.
- `mobile/fitness_app/test/features/workout/manual_workout_screen_test.dart`
  - tests nuevos para countdown REST, persistencia de settings de alerta y guardado de tiempos.
- `mobile/fitness_app/test/features/dashboard/daily_targets_calculator_test.dart`
  - ajuste para verificar que la recomendacion por defecto sale en ingles.
- `backend/supabase/functions/_shared/openrouter.ts`
  - helper comun para llamadas a OpenRouter con imagen + JSON.
- `backend/supabase/functions/food-catalog-upsert/index.ts`
  - migracion real de OpenAI a OpenRouter,
  - correcciones TS/Deno minimas para deploy limpio.
- `backend/supabase/functions/meal-photo-analyze/index.ts`
  - migracion real de OpenAI a OpenRouter con parsing JSON mas robusto,
  - ahora devuelve `identifiedIngredients` y `estimatedGrams`,
  - y acepta correcciones del usuario para recalcular macros.
- `backend/supabase/functions/user-data-manage/index.ts`
  - export/delete minimo real de datos por usuario autenticado.
- `docs/release/android_release_checklist.md`
  - checklist de release Android base.
- `docs/legal/privacy_policy_draft.md`
  - borrador inicial de politica de privacidad.
- `docs/legal/data_export_delete.md`
  - notas tecnicas y funcionales de export/delete.
- `docs/qa/android_real_device_checklist.md`
  - checklist de QA real Android para cerrar antes de `v1.0`.
- `docs/research/free_food_photo_llm_recommendation.md`
  - contiene referencia vieja a `Qwen2.5-VL-7B-Instruct`; el modelo realmente adoptado en esta iteracion es `qwen/qwen3-vl-8b-instruct` via OpenRouter.

## Estado del entorno CachyOS

- Flutter operativo desde `/home/x11pro_lnx_up/flutter`.
- `flutter doctor -v`: sin errores.
- Android SDK operativo en `/home/x11pro_lnx_up/Android/Sdk`.
- `android/app/build.gradle.kts` alineado a `ndkVersion = "28.2.13676358"`.
- `cmdline-tools` instalados en `~/Android/Sdk/cmdline-tools/latest`.
- Licencias Android aceptadas.
- Chromium instalado via Flatpak y visible para Flutter web.
- Shell local actualizado fuera del repo para exponer:
  - `PATH` de Flutter,
  - `JAVA_HOME`,
  - `ANDROID_HOME`,
  - `ANDROID_SDK_ROOT`,
  - `CHROME_EXECUTABLE`.

## Verificaciones ya hechas

En CachyOS se ejecuto correctamente:

```bash
flutter pub get
dart format .
flutter analyze
flutter test
flutter doctor -v
flutter clean
flutter build apk --debug
```

En esta sesion adicionalmente se verifico:

```bash
flutter analyze
flutter test
```

Resultado:

- `flutter test`: paso.
- `flutter analyze`: paso con 4 warnings deprecados ya existentes por `value` -> `initialValue` en formularios, sin errores nuevos de la migracion OpenRouter.
- La API key de OpenRouter fue validada manualmente fuera del repo con respuesta correcta y prueba multimodal minima OK.
- `deno fmt` y `deno check` no se pudieron correr en la shell Windows de esta sesion porque `deno` no estaba instalado ahi.

APK debug mas reciente generado en:

- `mobile/fitness_app/build/app/outputs/flutter-apk/app-debug.apk`
- regenerado despues de la limpieza de idiomas y del pulido visual de dashboard/progreso.
- regenerado tambien despues de agregar top bar global y alinear NDK 28.

## Verificaciones hechas en la ultima sesion

En la ultima sesion se volvio a ejecutar correctamente:

```bash
flutter pub get
flutter analyze
flutter test
```

Tambien en esta sesion se volvieron a ejecutar correctamente:

```bash
dart format mobile/fitness_app/lib/features/workout/application/manual_workout_controller.dart mobile/fitness_app/lib/features/workout/presentation/manual_workout_screen.dart mobile/fitness_app/lib/features/food/presentation/shared_food_catalog_screen.dart mobile/fitness_app/lib/features/food/presentation/manual_food_entry_screen.dart mobile/fitness_app/lib/shared/app_language.dart mobile/fitness_app/test/features/workout/manual_workout_controller_test.dart
flutter analyze
flutter test
```

## Verificaciones hechas en esta etapa reciente

En esta sesion se ejecuto correctamente:

```bash
npx supabase secrets set OPENROUTER_API_KEY=... OPENROUTER_MODEL=qwen/qwen3-vl-8b-instruct --project-ref cyecalxewqcyxxglxloa
npx supabase functions deploy food-catalog-upsert --project-ref cyecalxewqcyxxglxloa --workdir backend
npx supabase functions deploy meal-photo-analyze --project-ref cyecalxewqcyxxglxloa --workdir backend
npx supabase migration repair --status reverted 20260711 --linked --workdir backend
npx supabase db push --linked --workdir backend
npx supabase functions deploy user-data-manage --project-ref cyecalxewqcyxxglxloa --workdir backend
```

En la sesion mas reciente tambien se ejecuto correctamente:

```bash
flutter analyze
flutter test
flutter devices
flutter run -d linux --dart-define=SUPABASE_URL=placeholder --dart-define=SUPABASE_ANON_KEY=placeholder
```

En la sesion actual de Windows tambien se ejecuto correctamente:

```bash
npx supabase projects list
npx supabase link --project-ref cyecalxewqcyxxglxloa --workdir backend --yes
npx supabase functions list --project-ref cyecalxewqcyxxglxloa --workdir backend
flutter run -d edge --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
flutter run -d windows --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
flutter build apk --debug --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
```

Resultado confirmado de esa prueba:

- `flutter analyze` sigue OK.
- `flutter test` sigue OK en toda la app.
- El APK `release` ahora compila correctamente y pasa `zipalign -P 16`.
- El warning `16 KB compatibility` desaparecio en `SM S916B` cuando se dejo solo la app nueva `release` `com.x11pro.myfit` y se desinstalo la vieja `com.example.fitness_app`.
- La release instalada ya no deberia confundirse con la debug vieja.
- `ingredients_text` se agrego en remoto con SQL directo via `supabase db query` porque el historial remoto de migraciones `20260711` quedo sucio; no asumir que `db push` esta completamente saneado sin revisar `migration list`.
- La app release mas reciente ya fue reinstalada limpia en el telefono con `mobile_scanner 7.3.0`; el punto inmediato de QA es confirmar si desaparecio la pantalla negra al abrir la camara de barcode.

## Verificaciones hechas en la sesion mas reciente de Android/workout

En la sesion mas reciente en CachyOS se ejecuto correctamente:

```bash
flutter pub get
dart format lib test
flutter analyze
flutter test test/features/workout/manual_workout_screen_test.dart
flutter test test/features/workout/manual_workout_controller_test.dart
flutter test test/features/dashboard/daily_targets_calculator_test.dart
flutter build apk --debug --target-platform android-arm64
flutter install --debug -d "adb-RZCW82F6TRL-J7io0E._adb-tls-connect._tcp"
flutter run -d "adb-RZCW82F6TRL-J7io0E._adb-tls-connect._tcp"
```

Resultado confirmado:

- El primer intento de instalacion debug fallo por `INSTALL_FAILED_NO_MATCHING_ABIS` porque el APK viejo solo traia `x86_64`; se resolvio recompilando para `android-arm64`.
- La app debug quedo instalada y abierta correctamente en `SM S916B`.
- El preview automatico del sonido REST al cambiar selector quedo probado en dispositivo.
- La vibracion REST al llegar a `0` quedo confirmada por el usuario en dispositivo.
- El flujo actual de workout timer/rest timer se considera funcional en Android real.
- `flutter test` sigue OK.
- La app Flutter arranca en Linux y llega a inicializar Supabase cuando se le pasan `--dart-define`.
- En Windows ya se valido `SUPABASE_ACCESS_TOKEN`, `SUPABASE_URL` y `SUPABASE_ANON_KEY` reales durante la sesion, pero no quedaron persistidos en archivos del repo.
- `supabase link` ya quedo ejecutado localmente en esta maquina y `functions list` confirmo `food-catalog-upsert` y `meal-photo-analyze` activas en remoto.
- La app arranca tanto en `Edge` como en `Windows` con Supabase inicializado cuando recibe `--dart-define` reales.
- En Windows ya existe automatizacion local para no repetir `--dart-define` manualmente en Android/web/desktop: `scripts/flutter/save_local_dart_defines.ps1`, `scripts/flutter/build_android_debug.ps1`, `scripts/flutter/build_android_release.ps1`, `scripts/flutter/run_android_debug.ps1`, `scripts/flutter/run_windows_debug.ps1` y `scripts/flutter/run_edge_debug.ps1`.
- Se implemento barcode real en `Add meal`: campo manual, `Scan barcode` con camara en Android/iOS, lookup remoto por `Open Food Facts` y cache en `food_items` via nueva Edge Function `food-barcode-lookup`.
- El mismo flujo de barcode ya quedo conectado tambien a `shared food catalog` para precargar productos empaquetados antes de guardar el item compartido.
- La UI de barcode se pulo en `Add meal` y `shared food catalog` con una card de resultado visible que muestra nombre, marca, fuente, cache/fresh lookup, source id y confianza antes de guardar.
- El flujo web ya no se rompe al elegir foto desde galeria: `manual food entry` ahora soporta `data:` URLs y preview sin depender de `path_provider` para web.
- Se agrego una galeria local-first de comidas con foto y resumen nutricional en `/food/gallery`, basada en la persistencia local ya existente.
- El flujo de `gym tracker` ahora incluye cronometro de sesion y cronometro de descanso entre series dentro de la misma pantalla.
- El cronometro de sesion sincroniza el campo `Duration (min)` y el cronometro REST se inicia y detiene exclusivamente de forma manual.
- Se regenero `app-debug.apk` con ese flujo nuevo para probar en Android.
- Tambien se regenero `app-debug.apk` con `SUPABASE_URL` y `SUPABASE_ANON_KEY` reales para destrabar `Analyze with AI` en Android.
- Quedo preparado tambien el flujo de `flutter run -d windows`, `flutter run -d edge` y `flutter build apk --release` usando `--dart-define-from-file` sobre `mobile/fitness_app/dart_defines.local.json`.
- En esta iteracion tambien se desplego `food-barcode-lookup` y se verifico con barcode real `737628064502`, devolviendo nombre, marca y macros desde `Open Food Facts`.
- Tambien se instalo la build debug mas reciente directamente en el telefono `SM S916B` por `flutter run --no-resident` y se confirmo en logs `Supabase init completed`; el error previo de `SUPABASE_URL/SUPABASE_ANON_KEY` venia de una instalacion vieja del APK.
- Se agregaron `docs/product/status_map.md`, `docs/product/status_map_visual.md` y `prompts/notebooklm_status_map_diagram_prompt.md` para entregar a otra IA un mapa estructurado y una vista Mermaid local del estado del producto.

Smoke tests remotos confirmados:

- `food-catalog-upsert` respondio OK en `mode=extract`.
- `meal-photo-analyze` ya no falla por `OPENAI_API_KEY` y ahora pega a OpenRouter.
- `food-barcode-lookup` respondio `200 OK` en remoto con cache `food_items` + `Open Food Facts` para barcode empaquetado.
- El fallback `USDA` ya quedo implementado y validado en remoto dentro de `food-barcode-lookup` despues de cargar `USDA_FDC_API_KEY`; caso confirmado con barcode `030034954949`, devolviendo `source=usda`.
- El error observado en `meal-photo-analyze` fue por imagen base64 invalida de prueba, lo cual confirma que la ruta nueva ya esta activa.
- `food-catalog-upsert` tambien respondio `200 OK` con payload manual autenticado usando la anon key real.
- `meal-photo-analyze` respondio autenticado y llego a OpenRouter; el riesgo pendiente real esta en probar con una foto valida y confirmar que no aparezcan limites de credito o proveedor.

## Commits relevantes

- `efc2e21` `Add AMARILLO continuity rule`
- `f80f5df` `Update workout UX and reboot handoff`
- `9986cb7` `Generate Flutter app platforms`
- `eb29587` `Add Flutter scaffold and initial schema`
- `c4466fe` `Add project structure and planning docs`

## Pendientes inmediatos

1. Preparar firma release real y volver a generar build release firmada para pre-publicacion.
2. Publicar version final de privacy policy y cerrar contacto/proceso de soporte para export/delete.
3. Consolidar la migracion guest -> cuenta sin perdida de datos ni duplicados.
4. Reevaluar en ese punto si ya conviene abrir la mejora total de UI/UX; ese sigue siendo el siguiente gran paso despues de QA real + cierre release/legal.

## Punto exacto para continuar

La QA real Android esta cerrada, incluida la prueba de alerta REST, sign out, barcode manual/no-match/sin red, error de backend y edicion/borrado de workouts. La sincronizacion fuente CachyOS -> Mac mini tambien esta activa cada 3 segundos. Continuar con firma release, privacy policy publica y proceso de soporte para export/delete; despues consolidar la migracion guest -> cuenta. No reabrir auth OTP, sync/rehidratacion, scanner con camara, foto IA, timers ni export/delete salvo una regresion nueva.

## Riesgos o notas

- Android release usa `applicationId` y `namespace` `com.x11pro.myfit`; la antigua debug `com.example.fitness_app` solo debe desinstalarse si aun queda instalada en un dispositivo.
- Falta definir bundle identifier iOS real.
- No hay claves reales ni `.env` comprometidos en el repo.
- La app esta temporalmente en guest mode para destrabar UX y desarrollo de producto.
- El perfil guest y las comidas manuales ya persisten localmente con `shared_preferences`.
- El flujo manual actual ya muestra y guarda `carbs`, `fat`, `sugar`, `fiber` y `confidence` cuando vienen del analisis AI.
- La UI principal quedo revisada para evitar mezcla accidental de ingles/espanol en dashboard, auth y workout; el selector `EN / ESP` cambia el copy visible del flujo principal.
- Todas las pantallas principales ahora usan top bar uniforme con `back`, `home` y `menu`.
- Los workouts manuales ya usan persistencia hibrida: local como fallback y sincronizacion remota por usuario autenticado. Progreso y dashboard todavia deben validar la rehidratacion remota completa.
- `RPE` ya se guarda dentro de cada `GymSetEntry` junto con los datos del set y la fecha de su sesion, lo que deja la base lista para futuras metricas de progresion.
- El flujo de alta de sets ahora es mas guiado: primero grupo muscular, luego ejercicio sugerido, y solo despues entrada manual si hace falta.
- La pantalla de progreso de fuerza ahora deja alternar entre `peso maximo`, `volumen` y `1RM estimado`; `1RM` es solo una estimacion educativa.
- El dashboard y el historial de workout ya muestran `repeticiones` junto a `sets`, lo que mejora la lectura rapida de carga total.
- `gym tracker` ahora incluye dos ayudas nuevas locales: cronometro de sesion y cronometro de descanso; por ahora no se persisten como eventos separados ni corren en background.
- El modulo workout ya guarda `totalDurationSeconds`, `activeDurationSeconds` y `restDurationSeconds` por sesion; todavia falta explotarlos en dashboard/analitica.
- Si la build Android falla tras tocar NDK, correr `flutter clean` antes de volver a `flutter build apk --debug`.
- Las edge functions `food-catalog-upsert` y `meal-photo-analyze` quedaron migradas localmente a OpenRouter y redeployadas en Supabase.
- La nueva edge function `food-barcode-lookup` usa `Open Food Facts` como fuente primaria gratuita, cachea en `food_items` y ya incluye fallback `USDA` validado en remoto.
- Los secrets remotos vigentes para AI son `OPENROUTER_API_KEY` y `OPENROUTER_MODEL`; ya no corresponde documentar `OPENAI_API_KEY` como dependencia actual de estas funciones.
- El modelo efectivamente adoptado y validado para esta iteracion es `qwen/qwen3-vl-8b-instruct` via OpenRouter.
- La prueba end-to-end real del frontend con Supabase si sigue bloqueada en esta maquina hasta tener `SUPABASE_URL` y `SUPABASE_ANON_KEY` reales o un `SUPABASE_ACCESS_TOKEN` que permita recuperarlas por CLI.
- `food-catalog-upsert` respondio OK en smoke test remoto; `meal-photo-analyze` respondio contra OpenRouter y fallo solo con una imagen base64 invalida de prueba.
- `deno` no estuvo disponible en esta maquina, por lo que no se corrieron `deno fmt` ni `deno check` antes del deploy.
- Por seguridad, conviene rotar `OPENROUTER_API_KEY` y `SUPABASE_ACCESS_TOKEN` porque fueron expuestos durante la sesion.
- Auth OTP de Supabase y persistencia remota base ya estan implementados. El pendiente es validar guest -> cuenta, export/delete y rehidratacion completa en Android real.
- `currentWeightKg` del onboarding se guarda en `body_metrics`, no en `profiles`, porque el esquema actual ya separa ese dato historico.
- El worktree del repo contiene cambios previos y/o de entorno no relacionados, especialmente en `backend/supabase/functions/meal-photo-analyze` y varios archivos Android; revisar cuidadosamente antes de hacer commits amplios.
- En esta maquina Windows ya se activo `Developer Mode`, por lo que `flutter run -d windows` vuelve a compilar; la sesion de debug puede perder conexion despues del arranque, pero la app si levanta e inicializa Supabase.
- La galeria conserva una lectura local-first; para usuarios autenticados, meals y fotos ya se sincronizan con Postgres y Supabase Storage. Falta validar rehidratacion end-to-end en Android real.
- En web se corrigio el flujo de foto guardando `data:` URLs localmente; eso resuelve preview/AI, pero puede crecer mas que un path local y no es el target principal a largo plazo.
- No persistir API keys en `docs/`, `prompts/`, `.env.example` ni commits. Recargarlas solo como variables de entorno o secrets de Supabase.
- `mobile/fitness_app/dart_defines.local.json` queda ignorado por Git y es el lugar local recomendado para recordar `SUPABASE_URL` y `SUPABASE_ANON_KEY` en esta maquina sin volver a escribir `--dart-define` a mano.
- Desde ahora el punto de entrada recomendado en Windows es `scripts/flutter/`; no depender de memorizar flags manuales para `android`, `windows` o `edge`.
- Si se necesita un diagrama entendible del producto para terceros o para NotebookLM, usar `docs/product/status_map.md` como fuente estructurada y `docs/product/status_map_visual.md` como referencia visual local.
- La rutina recomendada por goal debe mantenerse en ingles cuando el idioma de app este en ingles; ya no asumir textos hardcodeados en espanol en esa parte del dashboard/workout.
- Para instalar debug en el `SM S916B`, si aparece `INSTALL_FAILED_NO_MATCHING_ABIS`, recompilar con `flutter build apk --debug --target-platform android-arm64` antes de reinstalar.
- El mejor momento para una mejora total de UI/UX aun no es ahora; primero cerrar QA real, export/delete, rehidratacion remota y conectar los tres tiempos de workout al analisis/dashboard.
- Desde este punto exacto, el siguiente bloque de trabajo debe continuar desde `firma release + cierre legal/soporte + migracion guest a cuenta`, no reiniciar sobre auth/persistencia base ni sobre QA real Android, que ya quedaron aprobadas.

## Regla persistente del usuario

Si el usuario escribe `AMARILLO` en mayusculas, el agente debe generar o actualizar el paquete de continuidad antes de cerrar la sesion o cambiar de sistema operativo.

Ese paquete debe dejar como minimo:

- estado actualizado del proyecto,
- pasos de setup o resume del OS destino,
- instrucciones persistentes de agente si hicieron falta,
- prompt de reanudacion actualizado,
- commit y push si Git esta disponible.
