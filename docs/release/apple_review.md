# Killogram: revisión en TestFlight / App Store

## Datos para la ficha

- Bundle ID de iOS: `com.neanderlab.killogram`.
- Marketing: <https://x11pro.github.io/Myfit/>
- Privacy Policy URL: <https://x11pro.github.io/Myfit/privacy.html>
- Support URL: <https://x11pro.github.io/Myfit/support.html>
- Las incidencias de GitHub son públicas. Los controles para exportar y
  eliminar datos están en la app. Antes de distribuir, definir el canal
  privado de contacto para solicitudes sobre datos.

## Build iOS disponible

- Mac mini: `/Users/macmini/Downloads/Killogram-0.1.0-1-AppStore.ipa`.
- Xcode 27.2 exportó el IPA con firma **Apple Distribution** del equipo
  `33SY9X526C`. Se verificaron la firma y el perfil de App Store para
  `com.neanderlab.killogram`, versión `0.1.0`, build `1`.
- La build aún no se subió a App Store Connect. La validación local de
  Flutter señala que la imagen de arranque sigue siendo la genérica.

## Compilar para App Store Connect

Desde `mobile/fitness_app`, en Terminal de la sesión gráfica de la Mac mini:

```bash
export PATH="$HOME/development/flutter/bin:/opt/homebrew/bin:$PATH"
flutter build ipa --release --export-method app-store \
  --dart-define-from-file=dart_defines.local.json
```

El comando usa Xcode para archivar `Runner` en Release. Para revisar la
firma, abrir `ios/Runner.xcworkspace` y comprobar **Runner → Signing &
Capabilities**, el equipo `33SY9X526C` y el Bundle ID `com.neanderlab.killogram`.
En Xcode Organizer se puede validar y distribuir el archivo a App Store
Connect. El envío a revisión se realiza desde la ficha, una vez procesada
la build.

## Notas para App Review (EN-GB)

> On the welcome screen, select **Continue as guest**. You can start using the
> app without entering an email, password or access code, and the profile is
> optional. Internet access is required for the online session.
>
> **Nutrition:** record a meal manually, scan a barcode (for example
> `3017620422003`), or add a meal photo and choose AI analysis. After agreeing
> to send the image for analysis, review the confidence and confirm or edit
> the estimate before saving.
>
> **Workout:** add an exercise under **Workout → Add set → Chest → Flat
> barbell bench press**, enter a positive rep count and a load, then tap **Add**.
> Expand the exercise card, select **View exercise**, then **Play demonstration**.
> The weekly routine editor and Progress are available in guest mode.
>
> **Account:** export your online records or permanently delete the guest
> account in **Account → Delete account**. **Link an email** is optional and
> retains the same account. The separate Chrome extension uses a verified
> email to find the same account on another device.

## Verificación antes de enviar

- Supabase: el proyecto remoto tiene activado `auth.enable_anonymous_sign_ins`.
  `exercise-demo` y `user-data-manage` desplegadas; la plantilla **Change
  email address** usa un código de un solo uso. Para reproducir el ajuste:
  `supabase --workdir backend config diff --remote=<ref>` y luego `config push`;
  revisar que solo incluya las propiedades declaradas.
- Verificado contra Supabase real: alta y renovación de invitados, catálogo
  de demostraciones y búsqueda, barcode, foto IA con confianza, guardado y
  exportación de rutinas y series (501 series en dos páginas), aislamiento
  entre invitados y borrado de identidad y de una foto sin fila asociada.
- `flutter analyze --no-pub` limpio; 59 pruebas de Flutter y recorridos de
  interfaz pasaron.
- En el emulador Android: bienvenida → invitado → dashboard sin perfil →
  reproducción de un ejercicio → eliminación de la cuenta. Se usó una
  instalación de QA aparte. En iOS se compiló, instaló y abrió la build de
  simulador.
- Chrome 0.2.6: el ZIP real verificó un OTP de QA generado en Supabase, eligió
  un ejercicio y lo guardó en la biblioteca remota. Se confirmó con una
  lectura con permisos de la misma cuenta. Falta verificar el correo recibido
  y la recarga de esa rutina desde el iPhone físico.
- En iPhone físico: comprobar demo y búsqueda, permiso de cámara/escáner,
  análisis, persistencia tras cerrar la app, exportación/borrado y vínculo
  de un correo nuevo sin cambiar el `user_id`. Probar también Chrome →
  iPhone con ese correo, usando una cuenta de QA.
- Subir el IPA firmado a la ficha con `com.neanderlab.killogram`,
  completar la ficha de privacidad y comprobar que los servicios estén
  disponibles durante la revisión. El iPhone 16 figuraba desconectado.
- Sigue pendiente consolidar la fusión con cuentas de correo preexistentes
  y los conflictos de sincronización entre dispositivos. Vincular un correo
  nuevo conserva la identidad; no fusiona dos cuentas.
