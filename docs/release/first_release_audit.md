# Auditoría previa a la primera publicación

## Actualización 2026-12-29

El modo invitado en línea ya está desplegado, con demostraciones, IA,
exportación y eliminación de cuenta. Las pruebas sobre Supabase real,
Android, el ZIP de Chrome y el simulador iOS están registradas en
[Killogram: revisión en TestFlight / App Store](apple_review.md). Quedan
la QA completa en iPhone físico, el canal de soporte privado, la firma
de distribución y el envío a Apple. Las notas de abajo son históricas.

## Actualización 2026-12-18

- Se prepararon las seis capturas iPhone 6,3″ para la ficha UK y las guías
  ilustradas EN-GB/ES. El paquete de la extensión Killogram 0.2.6 abre en
  correo/OTP, sin configuración para el usuario. Los archivos y sus
  formatos están en el [inventario de entrega](killogram_delivery.md).
- Falta probar sincronización Chrome → iPhone y vídeo con una cuenta real.
  La prueba Chromium del primer arranque usó el paquete real; el circuito
  OTP y guardado se ejercitó con respuestas simuladas.
- Antes de enviar a revisión, revisar el alcance de **Delete my data**:
  `user-data-manage` borra sus registros remotos soportados, pero no
  elimina la identidad de autenticación ni la biblioteca `workout_routines`.

## Actualización 2026-12-12

La marca móvil pasó a **Killogram**. Se verificaron el nombre del paquete
Android y la etiqueta del APK, el nombre de la build iOS firmada y las
dimensiones de los iconos nativos. Ambas builds se instalaron y abrieron
manteniendo sus identificadores y datos.

La build actualizada con demostraciones y marcadores de Entreno y Rutina
semanal se firmó e instaló por USB sobre la app del iPhone 16, y abrió con
`devicectl`. El usuario dio el visto bueno tras instalar el marcador semanal.
Pasaron 51 pruebas Flutter y 6 recorridos de interfaz. El marcador de Entreno
también se probó en el AVD local. El backend autenticado y los enlaces MP4 se
verificaron; queda probar reproducción en el teléfono y sincronización
Chrome → iPhone. La instalación iOS es de desarrollo, con el mismo identificador.

## Duplicados corregidos

- **Home:** se retiraron las tarjetas antiguas sin uso y la línea de proteína que repetía el mismo valor del resumen. El botón principal inicia la sesión; la tarjeta de entrenamiento abre una sesión existente.
- **Navegación:** la pestaña inferior es el acceso común a Progress. Se conservaron los accesos contextuales que cumplen otra función, como editar una sesión desde Home o abrir los gráficos detallados.
- **Progress:** un solo botón de exportación CSV. Home y Progress abren el mismo formulario de peso, con validación de valores finitos y positivos y una entrada por fecha. Los gráficos detallados se conservan: permiten seleccionar métricas y series que no ofrece el resumen.
- **Nutrición:** el escaneo se inicia desde **Barcode** de registro rápido, no desde un segundo icono dentro de la búsqueda del diario. Daily Meals conserva un único panel seleccionado; diario y galería usan el mismo detalle de comida. La confirmación de foto y el formulario manual usan un único guardado protegido contra doble pulsación.
- **Guardado:** una comida nueva y su foto remota reusan identificadores estables al reintentar en el mismo formulario. No se deduplican comidas distintas por nombre o contenido. Los controles de sesiones, series y rutina semanal siguen preservando registros intencionales.

## Verificación local

- `flutter analyze --no-pub`: sin incidencias.
- `flutter test --no-pub`: 44 pruebas, incluidos el doble toque en Guardar comida, los reintentos y las rutas en inglés y español.
- `flutter test --no-pub tool/stitch/*test.dart`: 6 recorridos de interfaz con datos de prueba.
- `git diff --check` y validación del `Info.plist` de iOS correctos.

## iPhone físico

Build **Release 0.1.0 (1)** construida en una copia temporal de la Mac mini. `devicectl` confirmó la actualización y la apertura de **Fitness App** en el iPhone 16 físico. Se actualizó sobre la app existente, sin desinstalar ni limpiar sus datos. La apertura es la comprobación realizada en el iPhone; los recorridos de UI se ejecutaron con datos de prueba.

## Galaxy S23+

La misma revisión se compiló como APK de prueba ARM64 y se firmó en la PC con el certificado que ya usaba la app instalada. `adb install -r` y el arranque en frío de Myfit por USB se completaron correctamente, sin desinstalar ni limpiar los datos. La APK de prueba no es una build de distribución de Google Play.

## Antes de publicar

Una build de desarrollo en configuración Release instalada en un iPhone no sustituye una validación de App Store/TestFlight. Quedan por comprobar con una cuenta de QA: OTP, cierre y reapertura con datos remotos, sincronización de rutinas, cámara/lector de códigos, análisis real de fotos y exportación/borrado de cuenta. Tampoco se verificó la reconciliación de borradores de invitado con una cuenta que ya tiene datos ni la recuperación de escrituras remotas parciales con varios dispositivos. No se borraron ni se probaron escrituras sobre registros reales del usuario.

Cerrar además la política pública de privacidad, el canal de soporte de datos y la configuración y firma de distribución. El identificador iOS de esta build sigue siendo `com.example.fitnessApp`; se conservó para actualizar la instalación existente.
