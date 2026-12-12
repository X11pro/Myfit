import { createClient } from 'npm:@supabase/supabase-js@2'

const host = 'edb-with-videos-and-images-by-ascendapi.p.rapidapi.com'
const bicepsOptions = [
  { name: 'Cross-body dumbbell hammer curl', id: 'exr_41n2hgCHNgtVLHna' },
  { name: 'Cable hammer curl', id: 'exr_41n2hGioS8HumEF7' },
]
const bicepsQueries = new Set(['bicep', 'biceps', 'bíceps', 'hammer curl', 'hammer curls'])
const declineAlternative = 'One-arm decline dumbbell hammer press'
const inclineAlternative = 'Neutral-grip incline dumbbell bench press'
const relatedExercises = new Map([
  ['flat barbell or dumbbell bench press', ['Flat barbell bench press']],
  ['decline barbell or dumbbell bench press', [declineAlternative]],
  ['incline barbell or dumbbell bench press', [inclineAlternative]],
  ['dumbbell, cable or machine lateral raises', ['Dumbbell lateral raise']],
  ['romanian deadlift', ['Dumbbell Romanian deadlift']],
])
const exerciseIds = new Map([
  ['barbell bench press', 'exr_41n2hxnFMotsXTj3'],
  ['flat barbell bench press', 'exr_41n2hxnFMotsXTj3'],
  ['press de banca con barra', 'exr_41n2hxnFMotsXTj3'],
  ['bulgarian split squat', 'exr_41n2hpLLs1uU5atr'],
  ['sentadilla búlgara', 'exr_41n2hpLLs1uU5atr'],
  ['bodyweight squat', 'exr_41n2hmGR8WuVfe1U'],
  ['sentadilla sin peso', 'exr_41n2hmGR8WuVfe1U'],
  ['one arm bent-over row', 'exr_41n2hHdjQpnyNdie'],
  ['one-arm dumbbell row', 'exr_41n2hHdjQpnyNdie'],
  ['remo con mancuerna a una mano', 'exr_41n2hHdjQpnyNdie'],
  ['push-ups', 'exr_41n2hNXJadYcfjnd'],
  ['pull-ups', 'exr_41n2hsBtDXapcADg'],
  ['chin-ups', 'exr_41n2hd6SThQhAdnZ'],
  ['close grip push-ups', 'exr_41n2hPgRbN1KtJuD'],
  ['arnold press', 'exr_41n2hMRXm49mM62z'],
  ['walking lunge', 'exr_41n2hQHmRSoUkk9F'],
  ['crunch', 'exr_41n2hskeb9dXgBoC'],
  ['plank', 'exr_41n2hXQw5yAbbXL8'],
  ['hip thrust', 'exr_41n2hxxePSdr5oN1'],
  ['donkey calf raise', 'exr_41n2hWbP5uF6PQpU'],
  ['jump rope', 'exr_41n2hN468sP27Sac'],
  ['dumbbell lateral raise', 'exr_41n2hjuGpcex14w7'],
  ['dumbbell romanian deadlift', 'exr_41n2hn8rpbYihzEW'],
  [declineAlternative.toLowerCase(), 'exr_41n2hZ7uoN5JnUJY'],
  [inclineAlternative.toLowerCase(), 'exr_41n2hsVHu7B1MTdr'],
  ...bicepsOptions.map(({ name, id }): [string, string] => [name.toLowerCase(), id]),
])

const headers = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
  'Cache-Control': 'no-store',
}

function json(body: object, status = 200) {
  return Response.json(body, { status, headers })
}

function mediaUrl(value: unknown): string | null {
  if (typeof value !== 'string') return null
  try {
    const url = new URL(value)
    return url.origin === 'https://cdn.exercisedb.dev' ? url.href : null
  } catch {
    return null
  }
}

function words(text: string): Set<string> {
  return new Set(text.toLowerCase().match(/[a-z\d]+/g)?.map((word) => word.replace(/s$/, '')))
}

const providerId = /^exr_[A-Za-z0-9]{8,32}$/

Deno.serve(async (request) => {
  if (request.method === 'OPTIONS') return new Response(null, { status: 204, headers })
  if (request.method !== 'POST') return json({ error: 'Method not allowed.' }, 405)

  const token = request.headers.get('Authorization')?.match(/^Bearer (\S+)$/i)?.[1]
  if (!token) return json({ error: 'Sign in to view demonstrations.' }, 401)

  const supabase = createClient(
    Deno.env.get('SUPABASE_URL')!,
    Deno.env.get('SUPABASE_ANON_KEY')!,
  )
  const { data: { user }, error } = await supabase.auth.getUser(token)
  if (error || !user || user.is_anonymous) {
    return json({ error: 'Sign in to view demonstrations.' }, 401)
  }

  const payload = await request.json().catch(() => null)
  const name = payload?.exerciseName
  const search = typeof payload?.search === 'string' ? payload.search.trim() : ''
  const selectedId = payload?.previewId
  if (search && (search.length > 80 || words(search).size === 0)) {
    return json({ error: 'Invalid search.' }, 400)
  }
  if (selectedId != null && (typeof selectedId !== 'string' || !providerId.test(selectedId))) {
    return json({ error: 'Invalid exercise ID.' }, 400)
  }
  const query = typeof name === 'string' ? name.trim().replace(/\s+/g, ' ').toLowerCase() : ''
  if (!search && !selectedId && (!query || query.length > 160)) {
    return json({ error: 'Exercise name is required.' }, 400)
  }
  const id = selectedId ?? exerciseIds.get(query)
  if (!search && !id) {
    const options = bicepsQueries.has(query) ? bicepsOptions.map(({ name }) => name) : undefined
    return json({ data: null, options, relatedOptions: relatedExercises.get(query) })
  }

  const key = Deno.env.get('RAPIDAPI_KEY')
  if (!key) return json({ error: 'Demonstrations are not configured.' }, 503)

  try {
    const params = new URLSearchParams({ name: search, limit: '25' })
    const path = search ? `?${params}` : `/${id}`
    const response = await fetch(`https://${host}/api/v1/exercises${path}`, {
      headers: { 'X-RapidAPI-Key': key, 'X-RapidAPI-Host': host },
      redirect: 'error',
      signal: AbortSignal.timeout(8000),
    })
    if (response.status === 404) return json({ data: null })
    if (!response.ok) return json({ error: 'Demonstrations are temporarily unavailable.' }, 503)

    const { data } = await response.json()
    if (search) {
      const terms = [...words(search)]
      const matches = (Array.isArray(data) ? data : []).flatMap((item) => {
        if (typeof item.name !== 'string' || !providerId.test(item.exerciseId ?? '')) return []
        const name = item.name.trim()
        const equipment = Array.isArray(item.equipments)
          ? item.equipments.filter((value: unknown) => typeof value === 'string').join(', ')
          : ''
        const available = words(`${name} ${equipment}`)
        return terms.every((term) => available.has(term)) ? [{ id: item.exerciseId, name, equipment }] : []
      })
      return json({ matches: matches.slice(0, 8) })
    }
    const videoUrl = mediaUrl(data?.videoUrl)
    if (data?.exerciseId !== id || !videoUrl) return json({ data: null })
    return json({
      data: {
        imageUrl: mediaUrl(data.imageUrls?.['360p']) ?? mediaUrl(data.imageUrl),
        videoUrl,
      },
    })
  } catch {
    return json({ error: 'Demonstrations are temporarily unavailable.' }, 503)
  }
})
