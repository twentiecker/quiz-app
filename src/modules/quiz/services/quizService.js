import { getSupabaseClient } from '../../../shared/supabase'

const SESSION_QUESTION_COUNT = 10
const OPTION_COUNT = 4
const SESSION_ALREADY_GRADED_MESSAGE = 'Quiz session has already been graded'

export async function getQuizSession(packageId) {
  const { data, error } = await getSupabaseClient().rpc('start_quiz_session', {
    p_package_id: packageId,
  })

  if (error) {
    throw error
  }

  if (
    !data
    || !data.package
    || typeof data.package.id !== 'string'
    || typeof data.package.name !== 'string'
    || typeof data.package.subject_id !== 'string'
    || typeof data.question_count !== 'number'
    || !Array.isArray(data.questions)
  ) {
    throw new Error('Sesi latihan tidak dapat dibaca.')
  }

  if (data.questions.length < SESSION_QUESTION_COUNT) {
    return {
      package: data.package,
      questionCount: data.question_count,
      questions: [],
    }
  }

  if (
    typeof data.session_id !== 'string'
    || data.question_count < SESSION_QUESTION_COUNT
    || data.questions.length !== SESSION_QUESTION_COUNT
  ) {
    throw new Error('Sesi latihan tidak lengkap.')
  }

  const questions = data.questions.map((question) => {
    if (
      !question
      || typeof question.id !== 'string'
      || typeof question.question_text !== 'string'
      || !Array.isArray(question.options)
      || question.options.length !== OPTION_COUNT
      || question.options.some(
        (option) => (
          !option
          || typeof option.id !== 'string'
          || typeof option.option_text !== 'string'
        ),
      )
    ) {
      throw new Error('Ada soal yang belum memiliki empat opsi jawaban.')
    }

    return {
      id: question.id,
      questionText: question.question_text,
      options: question.options,
    }
  })

  return {
    sessionId: data.session_id,
    package: data.package,
    questionCount: data.question_count,
    questions,
  }
}

export async function gradeQuizSession(sessionId, questions, selectedAnswers) {
  if (
    typeof sessionId !== 'string'
    || questions.length !== SESSION_QUESTION_COUNT
    || questions.some((question) => !selectedAnswers[question.id])
  ) {
    throw new Error('Pilih jawaban untuk semua soal sebelum menyelesaikan kuis.')
  }

  const answers = questions.map((question) => ({
    question_id: question.id,
    option_id: selectedAnswers[question.id],
  }))
  const { data, error } = await getSupabaseClient().rpc('grade_quiz_session', {
    p_session_id: sessionId,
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

export function isQuizSessionAlreadyGraded(error) {
  return error?.message === SESSION_ALREADY_GRADED_MESSAGE
}
