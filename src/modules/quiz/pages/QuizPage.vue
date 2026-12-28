<script setup>
import { computed, ref, watch } from 'vue'
import { RouterLink, useRoute } from 'vue-router'
import EmptyState from '../../../shared/components/EmptyState.vue'
import LoadError from '../../../shared/components/LoadError.vue'
import LoadingState from '../../../shared/components/LoadingState.vue'
import QuizQuestion from '../components/QuizQuestion.vue'
import QuizResults from '../components/QuizResults.vue'
import {
  getQuizSession,
  gradeQuizSession,
  isQuizSessionAlreadyGraded,
} from '../services/quizService'

const route = useRoute()
const quizSession = ref(null)
const questionIndex = ref(0)
const selectedAnswers = ref({})
const result = ref(null)
const loading = ref(true)
const loadFailed = ref(false)
const submitFailed = ref(false)
const submitting = ref(false)
const insufficientQuestions = ref(false)
const sessionAlreadyGraded = ref(false)
const availableQuestionCount = ref(0)
let loadSequence = 0

const currentQuestion = computed(
  () => quizSession.value?.questions[questionIndex.value] ?? null,
)
const selectedOptionId = computed(
  () => (currentQuestion.value ? selectedAnswers.value[currentQuestion.value.id] ?? null : null),
)

async function loadQuiz() {
  const requestSequence = ++loadSequence
  loading.value = true
  loadFailed.value = false
  submitFailed.value = false
  submitting.value = false
  sessionAlreadyGraded.value = false
  result.value = null
  quizSession.value = null
  questionIndex.value = 0
  selectedAnswers.value = {}
  insufficientQuestions.value = false
  availableQuestionCount.value = 0

  try {
    const session = await getQuizSession(route.params.packageId)
    if (requestSequence !== loadSequence) {
      return
    }

    quizSession.value = session
    availableQuestionCount.value = session.questionCount
    insufficientQuestions.value = session.questions.length < 10
  } catch (error) {
    if (requestSequence !== loadSequence) {
      return
    }
    console.error('Gagal memuat sesi quiz:', error)
    loadFailed.value = true
  } finally {
    if (requestSequence === loadSequence) {
      loading.value = false
    }
  }
}

function selectOption(optionId) {
  if (!currentQuestion.value || submitting.value || sessionAlreadyGraded.value) {
    return
  }

  selectedAnswers.value = {
    ...selectedAnswers.value,
    [currentQuestion.value.id]: optionId,
  }
  submitFailed.value = false
}

function goBack() {
  if (questionIndex.value > 0 && !submitting.value) {
    questionIndex.value -= 1
  }
}

function goForward() {
  if (
    questionIndex.value < 9
    && selectedOptionId.value
    && !submitting.value
    && !sessionAlreadyGraded.value
  ) {
    questionIndex.value += 1
  }
}

async function submitAnswers() {
  if (
    !quizSession.value
    || !quizSession.value.sessionId
    || !selectedOptionId.value
    || submitting.value
    || sessionAlreadyGraded.value
  ) {
    return
  }

  const requestSequence = loadSequence
  submitting.value = true
  submitFailed.value = false

  try {
    const scoredResult = await gradeQuizSession(
      quizSession.value.sessionId,
      quizSession.value.questions,
      selectedAnswers.value,
    )
    if (requestSequence === loadSequence) {
      result.value = scoredResult
    }
  } catch (error) {
    if (requestSequence !== loadSequence) {
      return
    }
    console.error('Gagal mengirim jawaban untuk dinilai:', error)
    if (isQuizSessionAlreadyGraded(error)) {
      sessionAlreadyGraded.value = true
    } else {
      submitFailed.value = true
    }
  } finally {
    if (requestSequence === loadSequence) {
      submitting.value = false
    }
  }
}

watch(() => route.params.packageId, loadQuiz, { immediate: true })
</script>

<template>
  <main class="page-shell">
    <template v-if="quizSession && !result">
      <RouterLink
        class="back-link"
        :to="{ name: 'catalog-subject-packages', params: { subjectId: quizSession.package.subject_id } }"
      >
        <svg viewBox="0 0 20 20" width="18" height="18" fill="none" aria-hidden="true">
          <path d="M16 10H4m5 5-5-5 5-5" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" />
        </svg>
        Kembali ke daftar paket
      </RouterLink>
      <header class="quiz-page-heading">
        <p class="eyebrow">Paket latihan</p>
        <p class="quiz-package-name">{{ quizSession.package.name }}</p>
      </header>
    </template>

    <LoadingState
      v-if="loading"
      title="Menyiapkan soal..."
      description="Kami sedang mengacak soal dan pilihan jawaban untukmu."
    />
    <LoadError
      v-else-if="loadFailed"
      title="Quiz belum berhasil dimuat"
      description="Periksa koneksi internetmu, lalu coba muat soal lagi."
      @retry="loadQuiz"
    />
    <EmptyState
      v-else-if="insufficientQuestions"
      title="Soalnya belum cukup"
      :description="`Paket ini baru memiliki ${availableQuestionCount} soal. Kuis membutuhkan setidaknya 10 soal. Coba paket lain dulu, ya!`"
    />
    <QuizResults
      v-else-if="result && quizSession"
      :package-item="quizSession.package"
      :questions="quizSession.questions"
      :selected-answers="selectedAnswers"
      :result="result"
      @retry="loadQuiz"
    />
    <section v-else-if="quizSession && currentQuestion" class="quiz-session">
      <template v-if="sessionAlreadyGraded">
        <p class="quiz-submit-error" role="alert">
          Sesi ini sudah dinilai. Mulai latihan baru untuk mendapatkan sesi dan soal yang baru.
        </p>
        <button
          class="quiz-new-session-button"
          type="button"
          @click="loadQuiz"
        >
          Mulai latihan baru
        </button>
      </template>
      <template v-else>
        <QuizQuestion
          :question="currentQuestion"
          :question-number="questionIndex + 1"
          :total-questions="10"
          :selected-option-id="selectedOptionId"
          @select-option="selectOption"
        />

        <p v-if="submitFailed" class="quiz-submit-error" role="alert">
          Jawabanmu masih tersimpan, tetapi belum berhasil dikirim. Coba lagi, ya.
        </p>

        <nav class="quiz-navigation" aria-label="Navigasi soal">
          <button
            v-if="questionIndex > 0"
            class="quiz-navigation-back"
            type="button"
            :disabled="submitting"
            @click="goBack"
          >
            Kembali
          </button>
          <span v-else aria-hidden="true" />

          <button
            class="quiz-navigation-next"
            type="button"
            :disabled="!selectedOptionId || submitting"
            @click="questionIndex === 9 ? submitAnswers() : goForward()"
          >
            {{
              submitting
                ? 'Mengirim...'
                : submitFailed
                  ? 'Coba lagi'
                  : questionIndex === 9
                    ? 'Selesai'
                    : 'Lanjut'
            }}
          </button>
        </nav>
      </template>
    </section>
  </main>
</template>

<style scoped>
.quiz-page-heading {
  margin: 1.25rem 0 0.85rem;
}

.quiz-package-name {
  margin: 0;
  color: #292a50;
  font-size: clamp(1.25rem, 5vw, 1.7rem);
  font-weight: 850;
  line-height: 1.3;
}

.quiz-session {
  display: grid;
  gap: 0.9rem;
  max-width: 48rem;
  margin-inline: auto;
}

.quiz-submit-error {
  margin: 0;
  padding: 0.8rem 1rem;
  border: 1px solid #f1d58a;
  border-radius: 0.9rem;
  background: #fff8e4;
  color: #67500d;
  font-size: 0.92rem;
  font-weight: 650;
  line-height: 1.5;
}

.quiz-navigation {
  display: flex;
  min-height: 3.25rem;
  justify-content: space-between;
  gap: 0.8rem;
}

.quiz-navigation-back,
.quiz-navigation-next,
.quiz-new-session-button {
  display: inline-flex;
  min-width: 7rem;
  min-height: 3.1rem;
  align-items: center;
  justify-content: center;
  padding: 0.7rem 1.1rem;
  border: 1px solid #dedcf9;
  border-radius: 0.95rem;
  background: #fff;
  color: #514bb9;
  cursor: pointer;
  font: inherit;
  font-weight: 800;
}

.quiz-navigation-next {
  margin-left: auto;
  border-color: transparent;
  background: #625bd2;
  color: #fff;
}

.quiz-new-session-button {
  width: fit-content;
  justify-self: end;
  border-color: transparent;
  background: #625bd2;
  color: #fff;
}

.quiz-navigation-back:disabled,
.quiz-navigation-next:disabled {
  cursor: not-allowed;
  opacity: 0.5;
}

.quiz-navigation-next:not(:disabled):hover {
  background: #4f49bd;
}

.quiz-new-session-button:hover {
  background: #4f49bd;
}

@media (min-width: 40rem) {
  .quiz-session {
    gap: 1rem;
  }
}
</style>
