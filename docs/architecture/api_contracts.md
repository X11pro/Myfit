# API interna de referencia

## Auth

- `POST /auth/signup`
- `POST /auth/login`
- `POST /auth/logout`

## Profile

- `GET /profile`
- `PUT /profile`

## Food

- `POST /food/parse-text`
- `POST /food/analyze-photo`
- `GET /food/search`
- `POST /meals`
- `GET /meals?date=`
- `DELETE /meals/{id}`

## Workout

- `POST /workouts/manual`
- `GET /workouts?date=`
- `POST /health/import`
- `POST /strava/connect`
- `POST /strava/sync`

### Demostraciones de ejercicios (implementado)

`POST /functions/v1/exercise-demo` requiere una sesión autenticada de
Supabase. La función llama a AscendAPI desde el backend.

| Entrada JSON | Respuesta |
| --- | --- |
| `exerciseName` | `data` con `imageUrl` y `videoUrl` o `null`. Puede incluir `options` (variantes) o `relatedOptions` (movimientos relacionados). |
| `search` | `matches`, hasta ocho resultados con `id`, `name` y `equipment`. |
| `previewId` | `data` para un resultado seleccionado, o `null`. |

Los enlaces del proveedor se obtienen al abrir la vista. La función no
persiste cambios en rutinas ni sesiones.

## Summary y coach

- `GET /daily-summary?date=`
- `GET /weekly-summary`
- `POST /coach/daily`
- `POST /coach/weekly`
- `POST /coach/supplements`

## Criterios

- Mantener respuestas JSON estructuradas.
- Devolver `confidence` cuando haya inferencia.
- Requerir confirmacion de usuario antes de persistir estimaciones dudosas.
