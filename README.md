# Killogram

**Killogram** es una app móvil de nutrición, entrenamiento y balance energético con soporte de IA, con una extensión de Chrome para crear rutinas. El repositorio conserva el nombre Myfit.

## Estado actual

Este repositorio ya incluye:

- Vision de producto y MVP.
- Arquitectura inicial mobile/backend/IA.
- Modelo de datos y contratos API de referencia.
- Estructura de carpetas para monorepo.
- Script de sincronizacion con GitHub.
- App Flutter real generada en `mobile/fitness_app`.
- Scaffold inicial de `login`, `onboarding` y `dashboard`.
- Flujos de comida, barcode, foto IA, workout manual, rutinas, progreso y persistencia híbrida guest/cuenta.
- [Extensión Killogram para Chrome 0.2.6](docs/setup/chrome_routine_builder.md), con acceso directo por correo y OTP, editor en popup o pestaña, y biblioteca semanal que se puede recargar en la app.
- Demostraciones de ejercicios con miniaturas y videos de AscendAPI en Flutter y Chrome.
- Rediseño dark minimalista aplicado a dashboard, onboarding y componentes compartidos.
- Primera migracion SQL de Supabase con tablas y RLS base.
- Marcadores de completado en Entreno y en los bloques de Rutina semanal.
- `flutter analyze` limpio, 51 pruebas Flutter y 6 recorridos de interfaz en CachyOS. La última build Release se instaló y abrió en el iPhone 16 físico.

## Landing de Killogram

- [Sitio](https://x11pro.github.io/Myfit/) · [Privacidad](https://x11pro.github.io/Myfit/privacy.html) · [Soporte](https://x11pro.github.io/Myfit/support.html)
- [Preparación de App Review y estado de QA](docs/release/apple_review.md).

La página estática para presentar la app en inglés británico está en
[`website/`](website/). Incluye las capturas aprobadas de iPhone, las funciones
principales y el recorrido Chrome → iPhone. Para verla desde la raíz:

```sh
python3 -m http.server 8876 --bind 127.0.0.1 --directory website
```

Abrir <http://127.0.0.1:8876/>. El sitio no necesita compilación; se puede
servir la carpeta `website/` completa desde un alojamiento estático.

## Documentacion principal

- `docs/product/fitness_product_plan.md`: plan maestro completo.
- `docs/product/vision.md`: resumen ejecutivo y diferenciacion.
- `docs/product/mvp.md`: alcance del MVP.
- `docs/product/roadmap.md`: fases y entregables.
- `docs/product/user_stories.md`: historias de usuario iniciales.
- `docs/product/app_roadmap_visual.md`: mapa de navegacion, funciones disponibles y roadmap visual actualizado.
- `docs/product/function_family_tree.md`: árbol visual de las familias de funciones.
- `docs/architecture/system_architecture.md`: arquitectura funcional.
- `docs/architecture/data_model.md`: modelo de datos inicial.
- `docs/architecture/api_contracts.md`: endpoints base.
- `docs/architecture/ai_architecture.md`: flujo y limites de IA.
- `docs/architecture/privacy_security.md`: privacidad, seguridad y cumplimiento.

## Estructura del repo

```text
Myfit/
  docs/
  mobile/
    fitness_app/
  backend/
    supabase/
      migrations/
      functions/
  prompts/
  scripts/
```

## Siguientes pasos tecnicos

1. Verificar en el iPhone físico las demostraciones, el vínculo de correo y la recarga de rutinas desde Chrome.
2. Completar firma de distribución Android/iOS, App Store Connect y el canal privado de soporte.
3. Consolidar la fusión con una cuenta existente y los conflictos de sincronización entre dispositivos.
4. Continuar con Health Connect/HealthKit después de esos cierres.

## Retomar en otro sistema

- `docs/setup/cachyos_resume.md`: pasos exactos para retomar en CachyOS.
- `docs/handoff/current_status.md`: estado actual y pendientes.
- `AGENTS.md`: instrucciones persistentes para el agente en la raiz del repo.
- `.agent/PLANS.md`: plantilla para planes de ejecucion largos.
- `prompts/codex_start_prompt.md`: prompt inicial recomendado para abrir el repo con un agente.
- `docs/setup/chrome_routine_builder.md`: empaquetado, instalación y acceso a la extensión.
- `docs/release/killogram_delivery.md`: capturas UK, guías de uso y entregables para las tiendas.

## GitHub

Remoto actual:

```bash
git remote set-url origin https://github.com/X11pro/Myfit.git
```

Script principal de sync:

```powershell
.\scripts\git\sync_to_github.ps1
```
