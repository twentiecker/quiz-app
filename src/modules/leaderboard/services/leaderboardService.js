import { getSupabaseClient } from '../../../shared/supabase'

export async function getLeaderboardFilters() {
  const client = getSupabaseClient()
  const [subjectsResult, classesResult] = await Promise.all([
    client.from('subjects').select('id, name').order('name'),
    client.from('classes').select('id, label').order('sort_order'),
  ])

  if (subjectsResult.error) {
    throw subjectsResult.error
  }
  if (classesResult.error) {
    throw classesResult.error
  }
  if (!Array.isArray(subjectsResult.data) || !Array.isArray(classesResult.data)) {
    throw new Error('Filter leaderboard tidak dapat dibaca.')
  }

  return {
    subjects: subjectsResult.data,
    classes: classesResult.data,
  }
}

export async function getLeaderboard(subjectId, classId) {
  if (typeof subjectId !== 'string' || !subjectId) {
    throw new Error('Pilih mata pelajaran untuk melihat leaderboard.')
  }

  const { data, error } = await getSupabaseClient().rpc('get_leaderboard', {
    p_subject_id: subjectId,
    p_class_id: classId || null,
  })

  if (error) {
    throw error
  }
  if (!Array.isArray(data)) {
    throw new Error('Daftar leaderboard tidak dapat dibaca.')
  }

  return data.map((row) => {
    if (
      !row
      || !Number.isSafeInteger(row.rank)
      || row.rank < 1
      || typeof row.nickname !== 'string'
      || typeof row.avatar !== 'string'
      || (row.class_label !== null && typeof row.class_label !== 'string')
      || !Number.isSafeInteger(row.points)
      || row.points < 0
      || typeof row.is_me !== 'boolean'
    ) {
      throw new Error('Data leaderboard tidak lengkap.')
    }

    return row
  })
}
