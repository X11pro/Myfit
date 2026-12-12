# Myfit — Estado del proyecto

Actualizado: 2026-12-12.

## Punto de reanudación

La build Release con los marcadores de **Entreno** y **Rutina semanal** está
instalada y abrió en el **iPhone 16 físico**. El usuario dio el visto bueno
tras instalar la corrección de Rutina semanal. El **Pixel 10 Pro local**
tiene la build anterior con el marcador de Entreno, probado por el usuario;
para probar ahí el marcador semanal hay que actualizar la APK. La extensión
**Myfit Routine Builder 0.2.5** se recarga en `chrome://extensions`.

1. En iPhone, iniciar sesión y comprobar **Entreno → Ver ejercicio** con
   `Flat barbell bench press`, después probar **Buscar demostraciones** desde
   un ejercicio sin coincidencia y reproducir el video.
2. En Chrome, elegir el ejercicio con **Choose exercise**, guardar con
   **Push Routine to Mobile** y confirmar que aparece en el iPhone con la
   misma cuenta tras **Edit weekly routine → Reload routines**.
3. Cerrar la QA autenticada y los [pendientes de publicación](docs/release/first_release_audit.md):
   firma de distribución, identificador iOS, privacidad y soporte. Consolidar
   la migración de invitado a cuenta antes de Health Connect y HealthKit.

## Qué quedó implementado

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
- **Chrome 0.2.5:** selector de los 71 ejercicios del catálogo de Myfit,
  filtro por músculo, nombres personalizados y **Open in tab**, que
  conserva el borrador y el día si hay cambios sin guardar.
- **Firma iOS:** iOS mínimo 15.0; el equipo de desarrollo está configurado
  para Debug, Profile y Release. La instalación física es de desarrollo
  en configuración Release (`com.example.fitnessApp`).

## Verificación y entorno

- `flutter analyze --no-pub`: limpio; 51 pruebas Flutter y 6 recorridos
  de interfaz pasaron. Chromium: selector de ejercicios probado en popup
  y pestaña completa; Supabase real: búsqueda y enlaces MP4 comprobados.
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
