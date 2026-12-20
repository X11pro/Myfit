# Killogram — Estado del proyecto

Actualizado: 2026-12-20.

## Punto de reanudación

El nombre de la app móvil es **Killogram**. Las builds con el icono nuevo y
los marcadores de **Entreno** y **Rutina semanal** están instaladas y abrieron
en el **iPhone 16 físico** y en el **Pixel 10 Pro local**. El usuario dio el
visto bueno al marcador semanal en iPhone antes del cambio de marca. La
extensión **Killogram 0.2.6** abre directamente el acceso por correo y OTP.
El ZIP para Chrome Web Store y los materiales de publicación están preparados.

1. En iPhone, iniciar sesión y comprobar **Entreno → Ver ejercicio** con
   `Flat barbell bench press`, después probar **Buscar demostraciones** desde
   un ejercicio sin coincidencia y reproducir el video.
2. Probar el ZIP de **Killogram 0.2.6** en Chrome, iniciar sesión con una
   cuenta de QA, elegir el ejercicio con **Choose exercise**, guardar con
   **Push Routine to Mobile** y confirmar que aparece en el iPhone con la
   misma cuenta tras **Edit weekly routine → Reload routines**.
3. Cerrar la QA autenticada y los [pendientes de publicación](docs/release/first_release_audit.md):
    firma de distribución, identificador iOS, privacidad y soporte. Preparar
    la ficha y revisión en Chrome Web Store. Consolidar
   la migración de invitado a cuenta antes de Health Connect y HealthKit.

## Qué quedó implementado

- **Marca móvil:** nombre Killogram en el sistema y en Flutter; icono
  maestro en `assets/branding/killogram-icon-3d.png`. Android usa las cinco
  densidades del launcher e iOS usa un catálogo opaco con la máscara del
  sistema. Los identificadores de ambas apps se conservan para actualizar
  sin desinstalar.

- **Entreno:** Drop set completa la serie actual y añade una serie editable
  con el mismo número de repeticiones y un 25 % menos de peso, sin iniciar el
  descanso. Se quitó Warm-up y los campos de la tabla conservan solo los
  rótulos de columna KG/REPS. Tocar una tarjeta marca o desmarca el ejercicio
  en la sesión activa, con borde menta y un tilde; la flecha abre las series.
  El usuario confirmó el marcador en el Pixel 10 Pro local. El marcador de
  Entreno usa las series de la sesión activa.
- **Rutina semanal:** cada bloque tiene un marcador visible y reversible.
  Se guarda en el dispositivo, separado de la plantilla, para la rutina y
  fecha seleccionadas. El marcador semanal no se sincroniza con Chrome ni
  cambia el estado de las series de la sesión de Entreno.
- **Demostraciones:** miniatura y MP4 a demanda desde Entreno, Weekly Routine
  y el editor Chrome. La Edge Function `exercise-demo` está desplegada en
  Supabase y requiere una sesión autenticada. Flutter ofrece búsqueda por
  nombre; la cobertura depende de AscendAPI Basic. Un movimiento relacionado
  se identifica como tal y no reemplaza el ejercicio de la rutina.
- **Chrome 0.2.6:** nombre e icono Killogram, conexión incluida al empaquetar
  y acceso directo por OTP. Conserva las sesiones válidas del mismo
  proyecto, el selector de ejercicios, los filtros y el editor en pestaña.
- **Materiales:** seis capturas UK de iPhone 6,3″ sin contador, lámina
  Chrome → iPhone por separado y dos guías ilustradas (EN-GB y ES), cada
  una en PDF y 13 PNG. Ver el [inventario de archivos](docs/release/killogram_delivery.md).
- **Landing EN-GB:** sitio estático en [`website/`](website/) con las seis
  capturas aprobadas, funciones principales y el flujo Chrome → iPhone.
  Verificada en Chromium con anchos de 320, 390, 768, 1024 y 1440 px. Aún
  no está desplegada.
- **Firma iOS:** iOS mínimo 15.0; el equipo de desarrollo está configurado
  para Debug, Profile y Release. La instalación física es de desarrollo
  en configuración Release (`com.example.fitnessApp`).

## Verificación y entorno

- `flutter analyze --no-pub`: limpio; `flutter test --no-pub test tool/stitch`:
  57 pruebas (51 de Flutter y 6 recorridos de UI). En Chromium se verificaron la apertura
  del ZIP real en el formulario de correo y, con respuestas simuladas, OTP,
  guardado y migración de sesión. El proyecto real acepta la clave pública y
  tiene correo habilitado. Los enlaces MP4 se comprobaron en la QA previa.
- Build Release firmada, actualización sin borrar datos y arranque
  confirmados el 2026-12-12 en el iPhone 16 por USB con `devicectl`. La
  reproducción en el teléfono y la sincronización Chrome → iPhone con
  cuenta real siguen pendientes.
- Git de la Mac mini: `/Volumes/HDD/Github/Myfit`. La sesión gráfica de
  Terminal firmó la build después de que `codesign` falló por SSH.
  Android requiere API 23 por `mobile_scanner`; el emulador usa API 37.
  [Guía Mac mini](docs/setup/macos_resume.md) ·
  [Guía Chrome](docs/setup/chrome_routine_builder.md) ·
  [Historial técnico](docs/handoff/current_status.md).
