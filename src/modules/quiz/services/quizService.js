import { getSupabaseClient } from '../../../shared/supabase'

const SESSION_QUESTION_COUNT = 10
const OPTION_COUNT = 4

function shuffle(items) {
  const shuffledItems = [...items]

  for (let index = shuffledItems.length - 1; index > 0; index -= 1) {
    const swapIndex = Math.floor(Math.random() * (index + 1))
    ;[shuffledItems[index], shuffledItems[swapIndex]] = [
      shuffledItems[swapIndex],
      shuffledItems[index],
    ]
  }

  return shuffledItems
}

export async function getQuizSession(packageId) {
  const client = getSupabaseClient()
  const [packageResult, questionResult] = await Promise.all([
    client
      .from('packages')
      .select('id, name, subject_id')
      .eq('id', packageId)
      .maybeSingle(),
    client
      .from('questions')
      .select('id, question_text, options(id, option_text)')
      .eq('package_id', packageId),
  ])

  if (packageResult.error) {
    throw packageResult.error
  }
  if (questionResult.error) {
    throw questionResult.error
  }
  if (!packageResult.data) {
    throw new Error('Paket latihan tidak ditemukan.')
  }
  if (!Array.isArray(questionResult.data)) {
    throw new Error('Daftar soal tidak dapat dibaca.')
  }

  if (questionResult.data.length < SESSION_QUESTION_COUNT) {
    return {
      package: packageResult.data,
      questionCount: questionResult.data.length,
      questions: [],
    }
  }

  const randomizedQuestions = shuffle(questionResult.data)
    .slice(0, SESSION_QUESTION_COUNT)
    .map((question) => {
      if (!Array.isArray(question.options) || question.options.length !== OPTION_COUNT) {
        throw new Error('Ada soal yang belum memiliki empat opsi jawaban.')
      }

      return {
        id: question.id,
        questionText: question.question_text,
        options: shuffle(question.options),
      }
    })

  return {
    package: packageResult.data,
    questionCount: questionResult.data.length,
    questions: randomizedQuestions,
  }
}

export async function gradeQuizSession(questions, selectedAnswers) {
  if (
    questions.length !== SESSION_QUESTION_COUNT
    || questions.some((question) => !selectedAnswers[question.id])
  ) {
    throw new Error('Pilih jawaban untuk semua soal sebelum menyelesaikan kuis.')
  }

  const answers = questions.map((question) => ({
    question_id: question.id,
    option_id: selectedAnswers[question.id],
  }))
  const { data, error } = await getSupabaseClient().rpc('grade_quiz_session', {
    p_answers: answers,
  })

  if (error) {
    throw error
  }

  if (
    !data
    || typeof data.correct_count !== 'number'
    || data.total_questions !== SESSION_QUESTION_COUNT
    || typeof data.score !== 'number'
    || !Array.isArray(data.results)
    || data.results.length !== SESSION_QUESTION_COUNT
  ) {
    throw new Error('Hasil penilaian tidak dapat dibaca.')
  }

  const expectedQuestionIds = new Set(questions.map((question) => question.id))
  const resultQuestionIds = new Set()
  for (const result of data.results) {
    if (
      !expectedQuestionIds.has(result.question_id)
      || resultQuestionIds.has(result.question_id)
      || typeof result.is_correct !== 'boolean'
      || typeof result.correct_option_id !== 'string'
      || typeof result.explanation !== 'string'
    ) {
      throw new Error('Rincian hasil penilaian tidak lengkap.')
    }
    resultQuestionIds.add(result.question_id)
  }

  return data
}
