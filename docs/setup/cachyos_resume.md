# Retomar en CachyOS

## Estado de reanudación 2026-12-18

- Usar [PROJECT_STATUS.md](../../PROJECT_STATUS.md) como punto de referencia.
  Con Flutter 3.32.0 se verificaron el análisis, 51 pruebas y 6 recorridos;
  el SDK local puede volver a resolver versiones de dependencias fijadas por Flutter.
- Para recargar **Killogram 0.2.6** desde el código fuente, ejecutar desde
  la raíz `python3 scripts/chrome/build_extension.py --configure-source`
  y recargar en `chrome://extensions`; para probar el paquete, extraer el
  ZIP y cargar la carpeta. La primera pantalla es el acceso por correo.
- ZIPs, guías y capturas finales están en `~/Downloads/Killogram-2026-12-18/`.
  Ver el [inventario y su equivalente en la Mac](../release/killogram_delivery.md).
- Para revisar la landing, servir la carpeta `website/` con el
  [comando del README](../../README.md#landing-de-killogram).
- La app requiere Android API 23 como mínimo por `mobile_scanner`. La APK
  debug x86_64 con el marcador de Entreno se instaló y abrió en `emulator-5554`;
  se firmó en la Mac con el certificado debug que ya usaba el emulador,
  para conservar los datos al instalar con `adb install -r`. El marcador
  de Rutina semanal requiere una APK nueva en ese AVD.
- La Mac mini responde en `Mariano@192.168.1.244`; la copia Git es
  `/Volumes/HDD/Github/Myfit`. Para compilar o instalar en el iPhone,
  seguir [la guía de la Mac mini](macos_resume.md).

## Estado de reanudación 2026-11-19

- El emulador Android a usar es **siempre el local de esta PC**, `emulator-5554` (`Pixel_10_Pro`), no uno remoto.
- El Flutter local es 3.32.0 y presenta dos errores de compatibilidad en onboarding (`DropdownButtonFormField.initialValue`); la Mac tiene Flutter 3.47.6. La configuración local `mobile/fitness_app/dart_defines.local.json` falta en esta PC. No generar builds sin configuración Supabase ni guardar secretos en Git.
- La última APK debug de la UI se compiló en la Mac con su configuración local y se instaló en el emulador local sin borrar datos. Revisar visualmente antes de release.
- La Mac responde en `Mariano@192.168.1.244`; el repo Git real está en `/Volumes/HDD/Github/Myfit`. Contiene cambios de UI copiados desde esta PC; comprobar `git status` antes de sincronizar.

## 1. Clonar el repo

```bash
git clone https://github.com/X11pro/Myfit.git
cd Myfit
```

## 2. Leer primero

Abrir estos archivos antes de seguir:

- `AGENTS.md`
- `docs/product/fitness_product_plan.md`
- `docs/handoff/current_status.md`

## 3. Dependencias base recomendadas

En CachyOS, instalar como minimo:

```bash
sudo pacman -S --needed git base-devel curl unzip xz zip cmake ninja android-tools flatpak
```

Si vas a desarrollar Android tambien necesitaras Android Studio o command line tools del SDK.

## 4. Flutter

En este equipo ya quedo funcionando desde:

```bash
$HOME/flutter
```

Si Flutter no esta instalado, ejemplo manual:

```bash
mkdir -p "$HOME"
cd "$HOME"
git clone https://github.com/flutter/flutter.git -b stable
echo 'export PATH="$HOME/flutter/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
flutter --version
```

Si usas `zsh`, cambia `~/.bashrc` por `~/.zshrc`.

Variables utiles para login shells:

```bash
export PATH="$HOME/flutter/bin:$PATH"
export JAVA_HOME="$HOME/.local/share/JetBrains/Toolbox/apps/android-studio/jbr"
export PATH="$JAVA_HOME/bin:$PATH"
export ANDROID_HOME="$HOME/Android/Sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
export PATH="$HOME/.local/share/flatpak/exports/bin:$PATH"
export CHROME_EXECUTABLE="$HOME/.local/share/flatpak/exports/bin/org.chromium.Chromium"
```

## 5. Android toolchain

- Android Studio ya esta instalado en este equipo via JetBrains Toolbox.
- Tambien ya quedaron instalados `cmdline-tools` en `~/Android/Sdk/cmdline-tools/latest`.
- Las licencias Android ya fueron aceptadas en este entorno.

Comandos utiles:

```bash
flutter doctor
flutter doctor --android-licenses
```

Si necesitas reinstalar `cmdline-tools` manualmente:

```bash
curl -fLo /tmp/commandlinetools.zip https://dl.google.com/android/repository/commandlinetools-linux-14742923_latest.zip
mkdir -p "$HOME/Android/Sdk/cmdline-tools/latest"
unzip -oq /tmp/commandlinetools.zip -d /tmp/android-cmdline-tools
cp -r /tmp/android-cmdline-tools/cmdline-tools/. "$HOME/Android/Sdk/cmdline-tools/latest/"
```

Para aceptar licencias si hiciera falta:

```bash
yes | sdkmanager --licenses
```

Para web, en este equipo se uso Chromium via Flatpak:

```bash
flatpak --user install -y flathub org.chromium.Chromium
```

## 6. Verificar el proyecto

```bash
cd mobile/fitness_app
flutter pub get
dart format .
flutter analyze
flutter test
```

## 7. Variables de entorno

Usar `.env.example` como referencia. No poner secretos en Git.

Variables esperadas:

- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`
- `OPENROUTER_API_KEY`
- `OPENROUTER_MODEL`
- `USDA_FDC_API_KEY`

Ejemplo de carga local en la shell antes de retomar:

```bash
export SUPABASE_URL="https://TU-PROYECTO.supabase.co"
export SUPABASE_ANON_KEY="TU_ANON_KEY"
export OPENROUTER_API_KEY="TU_OPENROUTER_API_KEY"
export OPENROUTER_MODEL="qwen/qwen3-vl-8b-instruct"
```

No guardar esas claves en el repo ni en prompts versionados.

## 8. Supabase

El proyecto real de Supabase ya esta conectado y tiene aplicadas estas migraciones:

- `backend/supabase/migrations/20260612_000001_initial_schema.sql`
- `backend/supabase/migrations/20260620_000002_food_items_shared_catalog.sql`

Tambien ya esta desplegada la Edge Function:

- `food-catalog-upsert`
- `meal-photo-analyze`

Pendiente importante para OCR/AI real desde imagen:

1. Cargar otra vez `SUPABASE_URL`, `SUPABASE_ANON_KEY` y opcionalmente `SUPABASE_ACCESS_TOKEN` en la shell donde se vaya a probar, sin escribirlos en el repo.
2. Correr la app Flutter con `--dart-define` para `SUPABASE_URL` y `SUPABASE_ANON_KEY`.
3. Probar la pantalla Flutter de catalogo compartido contra la funcion desplegada.
4. Probar el boton `Analyze with AI` de comidas manuales contra `meal-photo-analyze` con una foto valida.
5. Confirmar en Android que la nueva galeria local `/food/gallery` muestra la foto guardada y la info nutricional asociada.
6. Si `deno` esta disponible en otra maquina, correr `deno fmt` y `deno check` sobre `backend/supabase/functions`.

Estado confirmado al cerrar esta sesion:

- `food-catalog-upsert` y `meal-photo-analyze` ya fueron redeployadas.
- Los secrets remotos actuales son `OPENROUTER_API_KEY` y `OPENROUTER_MODEL`.
- El modelo en uso es `qwen/qwen3-vl-8b-instruct` via OpenRouter.
- El smoke test remoto de `food-catalog-upsert` dio OK.
- El smoke test remoto de `meal-photo-analyze` confirmo que ya pega a OpenRouter; el error observado fue solo por imagen base64 invalida.
- En esta maquina `flutter analyze`, `flutter test` y `flutter run -d linux` siguen funcionando.
- La app arranca en Linux con `--dart-define` placeholder, asi que la integracion base de Flutter no esta rota.
- En Windows ya se validaron `SUPABASE_URL`, `SUPABASE_ANON_KEY` y `SUPABASE_ACCESS_TOKEN` reales durante una sesion de prueba, pero no quedaron persistidos.
- `npx supabase link --project-ref cyecalxewqcyxxglxloa --workdir backend --yes` y `npx supabase functions list ...` ya quedaron probados en Windows.
- En workout manual ya quedo implementado el flujo `muscle group -> exercise`, sets multiples desde el dialogo y selector visual de `RPE`.
- `RPE` queda persistido por set dentro de la sesion del dia para analisis futuro de progresion.
- `manual food entry` ya soporta preview web con `data:` URLs para fotos elegidas desde galeria.
- Ya existe una galeria local-first de comidas en `/food/gallery` con foto, fecha, macros, confianza, editar y eliminar.
- Se regenero `mobile/fitness_app/build/app/outputs/flutter-apk/app-debug.apk` con la galeria incluida.
- En `SM S916B` ya quedaron probados los timers de workout y la vibracion al llegar a `0`. La implementacion actual de alerta REST usa `AudioPlayer` + WAV en memoria con `BytesSource`, `mimeType: 'audio/wav'`, dos repeticiones y `mixWithOthers`; confirmar su preview y audibilidad real tras la proxima instalacion.
- El package `vibration` ya esta agregado y funcionando en Android real.
- La app nueva `release` usa package `com.x11pro.myfit`.
- El warning de `16 KB compatibility` desaparecio cuando se desinstalo la app vieja `debug` `com.example.fitness_app` y se dejo solo la nueva `release`.
- `MainActivity` ya esta alineada con el package nuevo; no reintroducir `com.example.fitness_app`.
- `app-release.apk` ya compila localmente y pasa `zipalign -P 16`.
- `user-data-manage` ya fue desplegada en Supabase para `export/delete` minimo real por usuario autenticado.
- `meal-photo-analyze` ya fue redeployada otra vez para soportar `identifiedIngredients`, `estimatedGrams` y recálculo con correcciones del usuario.
- `ingredients_text` ya existe en remoto, pero se aplicó con `supabase db query` por un problema del historial de migraciones `20260711`; revisar `migration list` antes de asumir que el historial está limpio.
- `mobile_scanner` ya fue actualizado a `7.3.0`; el siguiente chequeo real es confirmar en Android si desapareció la pantalla negra de la cámara de barcode.
- Punto de reanudacion de diseño mas reciente: revisar la ultima tanda de pantallas Stitch/Figma y cerrar la seleccion final de bases para `Dashboard`, `Log Food`, `Workout`, `Progress`, `Account`, `Auth` y `Food Gallery`.
- La base visual reusable ya existe en `mobile/fitness_app/lib/shared/ui/`; al retomar no volver a hardcodear estilos sueltos si ya existe componente reutilizable.

## 9. Primer objetivo al volver

Seguir el guest flow actual y avanzar estas piezas en orden:

- prueba real del catalogo compartido con OCR/AI ya migrado a OpenRouter,
- prueba real de `Analyze with AI` ya migrado a OpenRouter,
- prueba real en Android de la nueva galeria local de comidas,
- validar UX del modulo gym/progreso ya implementado,
- integrar al dashboard/analisis los tiempos `total / activo / descanso` del workout,
- ejecutar QA real Android con el checklist nuevo antes de entrar al rediseño total,
- partir del ultimo punto ya hecho: metricas de fuerza con `peso maximo`, `volumen` y `1RM estimado`,
- revisar si la siguiente mejora de gym debe ser duplicar set anterior, autocompletar ejercicios recientes o resumen por ejercicio,
- prueba real del catalogo compartido con OCR/AI ya migrado a OpenRouter,
- destrabar credenciales locales de Supabase para poder correr esa prueba E2E real,
- decidir siguientes metricas de progreso por ejercicio o volumen,
- validar autenticacion OTP, export/delete y rehidratacion remota multiusuario,
- consolidar migracion guest -> cuenta sin perder datos.

## 10. Guest flow actual

Estado funcional actual de la app:

- dark mode fijo,
- ingles por defecto,
- selector `EN / ESP` en welcome,
- onboarding guest con perfil local persistido,
- dashboard con acciones rapidas,
- top bar global con `back`, `home` y `menu`,
- manual food entry local,
- manual workout local con edicion de sesiones y sets,
- pantalla separada de progreso con filtro por ejercicio,
- metricas de fuerza alternables: `peso maximo`, `volumen` y `1RM estimado`,
- `repeticiones` visibles junto a `sets` en resumenes de workout,
- `muscle group` como primer selector al agregar sets,
- dropdown de ejercicios populares por grupo muscular con opcion de custom exercise,
- `sets` multiples desde el dialogo,
- selector visual de `RPE` con persistencia por set,
- cronometro general de entrenamiento con inicio/fin manual,
- cronometro REST manual que se detiene en el objetivo, conserva ese objetivo para el siguiente descanso, sonido seleccionable, preview automatico y vibracion opcional; no se activa ni reinicia al agregar, editar o repetir sets,
- meal photos remotas en Storage para usuarios autenticados,
- meal photos con ingredientes editables y peso total editable,
- recálculo local automático de macros al cambiar el peso,
- reanálisis IA que debe respetar ingredientes y peso corregidos,
- export/delete remoto minimo ya disponible desde auth screen,
- dashboard pulido con CTA principal, secciones plegables y grafico de linea/area,
- ingles por defecto verificado y cambio consistente a espanol desde `EN / ESP`,
- pantalla para aportar productos al catalogo compartido,
- fotos locales por comida,
- galeria local de comidas con foto y resumen nutricional,
- resumen diario y peso diario local,
- boton `Analyze with AI` conectado a backend,
- APK debug reciente en `build/app/outputs/flutter-apk/app-debug.apk`.

## 10.1 Ultimo punto implementado confirmado

Antes de seguir, confirmar en el repo que el ultimo bloque funcional ya presente es:

- top bar global,
- fix de `Log Workout`,
- NDK 28 alineado,
- progreso de fuerza con selector de metrica,
- `reps` al lado de `sets` en workout/dashboard,
- `Repeat last`,
- sugerencias de ejercicios recientes,
- `sets` multiples y `RPE` visual,
- flujo `muscle group -> exercise`.

## 11. Comandos utiles para Supabase

Desde la raiz del repo:

```bash
npx supabase link --project-ref cyecalxewqcyxxglxloa --workdir backend --yes
npx supabase db push --linked --workdir backend
npx supabase secrets set OPENROUTER_API_KEY="$OPENROUTER_API_KEY" OPENROUTER_MODEL="${OPENROUTER_MODEL:-qwen/qwen3-vl-8b-instruct}" --project-ref cyecalxewqcyxxglxloa
npx supabase functions deploy food-catalog-upsert --project-ref cyecalxewqcyxxglxloa --workdir backend
npx supabase functions deploy meal-photo-analyze --project-ref cyecalxewqcyxxglxloa --workdir backend
```

Para correr la app Flutter desde CachyOS con Supabase configurado:

```bash
export SUPABASE_ACCESS_TOKEN="sbp_TU_TOKEN"
npx supabase projects list
npx supabase link --project-ref cyecalxewqcyxxglxloa --workdir backend --yes
npx supabase functions list --project-ref cyecalxewqcyxxglxloa --workdir backend
npx supabase secrets set OPENROUTER_API_KEY="tu_key" OPENROUTER_MODEL="qwen/qwen3-vl-8b-instruct" --project-ref cyecalxewqcyxxglxloa
```

Deploy actual de funciones:

```bash
npx supabase functions deploy food-catalog-upsert --project-ref cyecalxewqcyxxglxloa --workdir backend
npx supabase functions deploy meal-photo-analyze --project-ref cyecalxewqcyxxglxloa --workdir backend
```

Para correr la app Flutter desde CachyOS con Supabase configurado:

```bash
cd mobile/fitness_app
flutter run -d android \
  --dart-define="SUPABASE_URL=$SUPABASE_URL" \
  --dart-define="SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY"
```

Para release local de verificacion:

```bash
cd mobile/fitness_app
flutter build apk --release --target-platform android-arm64
"$HOME/Android/Sdk/build-tools/36.0.0/zipalign" -c -P 16 -v 4 build/app/outputs/flutter-apk/app-release.apk
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

Si el telefono muestra un warning viejo, revisar primero si siguen instaladas ambas apps:

```bash
adb shell pm list packages | rg "fitness_app|myfit"
adb uninstall com.example.fitness_app
```

Si vas a reinstalar la build debug en `SM S916B` y aparece un error de ABI, usar:

```bash
cd mobile/fitness_app
flutter build apk --debug --target-platform android-arm64
flutter install --debug -d "adb-RZCW82F6TRL-J7io0E._adb-tls-connect._tcp"
flutter run -d "adb-RZCW82F6TRL-J7io0E._adb-tls-connect._tcp"
```

Para no generar una APK sin configuracion de Supabase, preferir el script de reinstalacion. Exige el archivo local ignorado `dart_defines.local.json`, falla antes de instalar si las claves no estan disponibles y genera una APK universal para dispositivos ARM y emuladores x86_64:

```bash
./scripts/flutter/save_local_dart_defines.sh
./scripts/flutter/reinstall_android_debug.sh \
  "adb-RZCW82F6TRL-J7io0E._adb-tls-connect._tcp"
```

La URL debe ser exactamente la del proyecto Supabase, con el formato `https://<project-ref>.supabase.co`; no usar `https://supabase.com` ni la URL del dashboard.

La prueba manual minima recomendada al retomar Android es:

1. abrir `Gym tracker`,
2. entrar a workout manual,
3. activar sonido/vibracion REST si hace falta,
4. cambiar el sonido y confirmar preview automatico,
5. poner REST en `1` segundo,
6. confirmar que se detiene en `00:00`, emite dos tonos sin pausar otro audio y queda `Ready` para el proximo descanso.

Prueba minima recomendada extra para `meal photo`:

1. elegir foto de comida,
2. tocar `Analyze with AI`,
3. confirmar que aparezcan ingredientes y peso si la IA los detecta,
4. cambiar `Meal weight (g)` y verificar recálculo inmediato de macros,
5. corregir ingredientes y volver a tocar `Analyze with AI`,
6. confirmar que el recálculo respeta esas correcciones.

Prueba minima recomendada extra para barcode scan:

1. abrir scanner de barcode,
2. confirmar que aparece preview real de cámara y no pantalla negra,
3. escanear producto real,
4. verificar autocompletado.

Si `deno` esta disponible en CachyOS, conviene correr tambien antes del deploy:

```bash
deno fmt backend/supabase/functions/_shared/openrouter.ts backend/supabase/functions/meal-photo-analyze/index.ts backend/supabase/functions/food-catalog-upsert/index.ts
deno check backend/supabase/functions/meal-photo-analyze/index.ts
deno check backend/supabase/functions/food-catalog-upsert/index.ts
```

## 12. Prompt recomendado para agente

Usar `prompts/codex_start_prompt.md`.

## 13. Build debug Android

Desde `mobile/fitness_app`:

```bash
flutter clean
flutter build apk --debug --dart-define="SUPABASE_URL=$SUPABASE_URL" --dart-define="SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY"
```

Salida esperada:

- `build/app/outputs/flutter-apk/app-debug.apk`

## 14. Auto-sync opcional cada 20 minutos en Linux

Desde la raiz del repo:

```bash
chmod +x scripts/git/sync_to_github.sh scripts/git/install_linux_autosync.sh
./scripts/git/install_linux_autosync.sh
systemctl --user status myfit-git-sync.timer
```

Esto crea un timer de `systemd --user` que ejecuta sync cada 20 minutos.

## 15. Regla de continuidad

La palabra clave del usuario es `AMARILLO`.

Cuando aparezca en una sesion futura, el agente debe actualizar el paquete de continuidad antes de terminar, para que el cambio de OS o entorno no corte el progreso.

## 16. Android emulator and Mac mini

Iniciar el AVD Android configurado y esperar que este online:

```bash
cd mobile/fitness_app
flutter emulators --launch Pixel_10_Pro
flutter devices
```

El identificador esperado es `emulator-5554`. Para compilar e instalar la build debug actual con las credenciales locales:

```bash
cd ../..
./scripts/flutter/reinstall_android_debug.sh emulator-5554
```

La Mac mini se conecta como `Mariano@192.168.1.244`. El watcher apunta al
espejo `/Users/macmini/Projects/Myfit`; para Git, usar
`/Volumes/HDD/Github/Myfit`. La clave local es `~/.ssh/id_ed25519_macmini`.

El watcher de sincronizacion fuente ya esta activo como servicio de usuario y replica cada 3 segundos. Verificarlo:

```bash
systemctl --user status myfit-macmini-sync.service
journalctl --user -u myfit-macmini-sync.service --since "5 minutes ago"
```

Para iniciarlo otra vez si fuera necesario:

```bash
systemd-run --user --unit=myfit-macmini-sync --collect \
  "$PWD/scripts/git/watch_sync_to_macmini.sh" \
  Mariano@192.168.1.244 /Users/macmini/Projects/Myfit
```
