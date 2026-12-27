import { getSupabaseClient } from '../../../shared/supabase'

export async function getHistoryList() {
  const { data, error } = await getSupabaseClient()
    .from('quiz_history')
    .select('id, package_name, correct_count, total_questions, score, created_at')
    .order('created_at', { ascending: false })

  if (error) {
    throw error
  }
  if (!Array.isArray(data)) {
    throw new Error('Daftar riwayat latihan tidak dapat dibaca.')
  }

  return data
}

export async function getHistoryDetail(historyId) {
  const client = getSupabaseClient()
  const { data: history, error: historyError } = await client
    .from('quiz_history')
    .select('id, package_name, correct_count, total_questions, score, created_at')
    .eq('id', historyId)
    .maybeSingle()

  if (historyError) {
    throw historyError
  }
  if (!history) {
    return null
  }

  const { data: answers, error: answersError } = await client
    .from('quiz_history_answers')
    .select('question_number, question_text, user_answer, correct_answer, explanation, is_correct')
    .eq('history_id', historyId)
    .order('question_number')

  if (answersError) {
    throw answersError
  }
  if (!Array.isArray(answers)) {
    throw new Error('Rincian riwayat latihan tidak dapat dibaca.')
  }

  return { ...history, answers }
}
