import { createClient } from 'npm:@supabase/supabase-js@2'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

Deno.serve(async (request) => {
  if (request.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }
  if (request.method !== 'POST') {
    return jsonResponse({ error: 'Method not allowed.' }, 405)
  }

  try {
    const supabaseUrl = Deno.env.get('SUPABASE_URL')
    const anonKey = Deno.env.get('SUPABASE_ANON_KEY')
    const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')
    const authHeader = request.headers.get('Authorization')

    if (!supabaseUrl || !anonKey || !serviceRoleKey || !authHeader) {
      throw new Error('Missing Supabase configuration or auth header.')
    }

    const { action = 'export' } = await request.json()
    if (action !== 'export' && action !== 'delete' && action !== 'deleteAccount') {
      return jsonResponse({ error: 'Invalid action.' }, 400)
    }

    const userClient = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authHeader } },
    })
    const serviceClient = createClient(supabaseUrl, serviceRoleKey)

    const {
      data: { user },
      error: userError,
    } = await userClient.auth.getUser()

    if (userError || !user) {
      return jsonResponse({ error: 'User session is not valid anymore.' }, 401)
    }

    if (action === 'deleteAccount') {
      await deletePhotoFiles(serviceClient, user.id)
      // All private tables reference auth.users or a parent row with ON DELETE CASCADE.
      const { error } = await serviceClient.auth.admin.deleteUser(user.id)
      if (error) throw error
      return jsonResponse({ accountDeleted: true }, 200)
    }

    if (action === 'delete') {
      await deleteUserData(serviceClient, user.id)
      return jsonResponse({ success: true }, 200)
    }

    const exportPayload = await exportUserData(serviceClient, user.id)
    return jsonResponse({ data: exportPayload }, 200)
  } catch (error) {
    return jsonResponse(
      { error: 'Could not complete the account data request.' },
      500,
    )
  }
})

async function exportUserData(supabase: ReturnType<typeof createClient>, userId: string) {
  const [profile, bodyMetrics, mealPhotos, mealEntries, workoutSessions, gymSets,
    workoutRoutines, dailyEnergySummary, supplementRecommendations] = await Promise.all([
    selectTable(supabase, 'profiles', userId),
    selectTable(supabase, 'body_metrics', userId),
    selectTable(supabase, 'meal_photos', userId),
    selectTable(supabase, 'meal_entries', userId),
    selectTable(supabase, 'workout_sessions', userId),
    selectGymSets(supabase, userId),
    selectTable(supabase, 'workout_routines', userId),
    selectTable(supabase, 'daily_energy_summary', userId),
    selectTable(supabase, 'supplement_recommendations', userId),
  ])

  return {
    exportedAt: new Date().toISOString(),
    userId,
    profile,
    bodyMetrics,
    mealPhotos,
    mealEntries,
    workoutSessions,
    gymSets,
    workoutRoutines,
    dailyEnergySummary,
    supplementRecommendations,
  }
}

async function deletePhotoFiles(supabase: ReturnType<typeof createClient>, userId: string) {
  const bucket = supabase.storage.from('meal-photos')
  // Uploads use flat paths under the user's folder. List from the bucket so
  // uploads that failed before inserting meal_photos are also removed.
  for (;;) {
    const { data: files, error } = await bucket.list(userId, { limit: 100 })
    if (error) throw error
    if (!files.length) return
    const { data: removed, error: removeError } = await bucket.remove(
      files.map(({ name }) => `${userId}/${name}`),
    )
    if (removeError) throw removeError
    if (!removed?.length) throw new Error('No photo files were removed.')
  }
}

async function deleteUserData(supabase: ReturnType<typeof createClient>, userId: string) {
  const { data: photos, error: photoListError } = await supabase
    .from('meal_photos')
    .select('id, storage_path')
    .eq('user_id', userId)

  if (photoListError) {
    throw photoListError
  }

  const storagePaths = (photos ?? [])
    .map((item) => item.storage_path as string | null)
    .filter((value): value is string => !!value && value.trim().length > 0)

  if (storagePaths.length > 0) {
    const { error: storageError } = await supabase.storage
      .from('meal-photos')
      .remove(storagePaths)
    if (storageError) {
      throw storageError
    }
  }

  await deleteTable(supabase, 'body_metrics', userId)
  await deleteTable(supabase, 'meal_entries', userId)
  await deleteTable(supabase, 'meal_photos', userId)
  await deleteTable(supabase, 'workout_sessions', userId)
  await deleteTable(supabase, 'profiles', userId)
}

async function selectTable(
  supabase: ReturnType<typeof createClient>,
  table: string,
  userId: string,
) {
  return readPages(async (start, end) =>
    await supabase.from(table)
      .select('*')
      .eq('user_id', userId)
      .order(table === 'workout_routines' ? 'user_id' : 'id')
      .range(start, end)
  )
}

async function selectGymSets(supabase: ReturnType<typeof createClient>, userId: string) {
  return readPages(async (start, end) =>
    await supabase.from('gym_sets')
      .select('*, workout_sessions!inner()')
      .eq('workout_sessions.user_id', userId)
      .order('id')
      .range(start, end)
  )
}

async function readPages<T>(
  read: (start: number, end: number) => Promise<{ data: T[] | null; error: unknown }>,
) {
  const pageSize = 500
  const rows: T[] = []
  for (let start = 0;; start += pageSize) {
    const { data, error } = await read(start, start + pageSize - 1)
    if (error) throw error
    const page = data ?? []
    rows.push(...page)
    if (page.length < pageSize) return rows
  }
}

async function deleteTable(
  supabase: ReturnType<typeof createClient>,
  table: string,
  userId: string,
) {
  const { error } = await supabase.from(table).delete().eq('user_id', userId)
  if (error) {
    throw error
  }
}

function jsonResponse(body: unknown, status: number) {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      ...corsHeaders,
      'Content-Type': 'application/json',
    },
  })
}
