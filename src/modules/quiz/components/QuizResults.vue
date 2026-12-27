<script setup>
import { computed, onMounted } from 'vue'
import { RouterLink } from 'vue-router'
import { authState, initializeAuthState } from '../../../shared/auth'

const props = defineProps({
  packageItem: {
    type: Object,
    required: true,
  },
  questions: {
    type: Array,
    required: true,
  },
  selectedAnswers: {
    type: Object,
    required: true,
  },
  result: {
    type: Object,
    required: true,
  },
})

defineEmits(['retry'])

const reviewItems = computed(() => {
  const resultsByQuestion = new Map(
    props.result.results.map((result) => [result.question_id, result]),
  )

  return props.questions.map((question, index) => {
    const result = resultsByQuestion.get(question.id)
    const selectedOptionId = props.selectedAnswers[question.id]

    return {
      number: index + 1,
      questionText: question.questionText,
      isCorrect: result.is_correct,
      selectedAnswer: question.options.find((option) => option.id === selectedOptionId)?.option_text,
      correctAnswer: question.options.find((option) => option.id === result.correct_option_id)?.option_text,
      explanation: result.explanation,
    }
  })
})

onMounted(() => {
  initializeAuthState().catch((error) => {
    console.error('Gagal memeriksa status login untuk riwayat:', error)
  })
})
</script>

<template>
  <section class="quiz-results">
    <header class="quiz-score-card">
      <svg class="quiz-score-art" viewBox="0 0 116 96" fill="none" aria-hidden="true">
        <path d="m58 7 11 22 24 3-17 17 4 24-22-12-22 12 4-24-17-17 24-3L58 7Z" fill="#FFD76A" />
        <circle cx="23" cy="69" r="7" fill="#C6C1FF" />
        <circle cx="96" cy="69" r="7" fill="#C6C1FF" />
        <path d="m20 25 3 6 7 1-5 5 1 7-6-3-6 3 1-7-5-5 7-1 3-6Zm76 0 3 6 7 1-5 5 1 7-6-3-6 3 1-7-5-5 7-1 3-6Z" fill="#FFF2BC" />
      </svg>
      <p class="quiz-score-eyebrow">Keren, kamu sudah menyelesaikan latihan!</p>
      <h1 class="quiz-score-value">{{ result.score }}<span>/100</span></h1>
      <p class="quiz-score-summary">
        {{ result.correct_count }} dari {{ result.total_questions }} jawaban benar
      </p>
    </header>

    <section
      v-if="!authState.loading && !authState.user && !authState.error"
      class="quiz-history-prompt"
      aria-label="Simpan riwayat latihan"
    >
      <p>Masuk atau daftar untuk menyimpan riwayat latihan berikutnya.</p>
      <div class="quiz-history-prompt-actions">
        <RouterLink class="quiz-history-link" :to="{ name: 'profile-login' }">
          Masuk
        </RouterLink>
        <RouterLink
          class="quiz-history-link quiz-history-link--quiet"
          :to="{ name: 'profile-register' }"
        >
          Daftar
        </RouterLink>
      </div>
    </section>

    <section class="quiz-review" aria-labelledby="review-title">
      <div class="quiz-review-heading">
        <p class="eyebrow">Yuk, lihat hasilnya</p>
        <h2 id="review-title" class="quiz-review-title">Jawaban dan pembahasan</h2>
      </div>

      <article
        v-for="item in reviewItems"
        :key="item.number"
        class="quiz-review-card"
      >
        <div class="quiz-review-question-heading">
          <span class="quiz-review-number">Soal {{ item.number }}</span>
          <span
            class="quiz-review-status"
            :class="item.isCorrect ? 'quiz-review-status--correct' : 'quiz-review-status--incorrect'"
          >
            {{ item.isCorrect ? 'Benar' : 'Belum tepat' }}
          </span>
        </div>
        <h3 class="quiz-review-question">{{ item.questionText }}</h3>
        <dl class="quiz-review-answers">
          <div>
            <dt>Jawaban saya</dt>
            <dd>{{ item.selectedAnswer || 'Belum dijawab' }}</dd>
          </div>
          <div>
            <dt>Jawaban benar</dt>
            <dd>{{ item.correctAnswer || 'Opsi jawaban tidak tersedia' }}</dd>
          </div>
        </dl>
        <p class="quiz-review-explanation">{{ item.explanation }}</p>
      </article>
    </section>

    <div class="quiz-result-actions">
      <button class="quiz-retry-button" type="button" @click="$emit('retry')">
        <svg viewBox="0 0 20 20" width="18" height="18" fill="none" aria-hidden="true">
          <path d="M16 8a6 6 0 0 0-10-3L4 7m0-4v4h4m-4 5a6 6 0 0 0 10 3l2-2m0 4v-4h-4" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" />
        </svg>
        Ulangi dengan soal acak baru
      </button>
      <RouterLink
        class="quiz-back-button"
        :to="{ name: 'catalog-subject-packages', params: { subjectId: packageItem.subject_id } }"
      >
        Kembali ke daftar paket
      </RouterLink>
    </div>
  </section>
</template>

<style scoped>
.quiz-results {
  display: grid;
  gap: 1.4rem;
}

.quiz-score-card {
  display: grid;
  justify-items: center;
  gap: 0.35rem;
  padding: 1.5rem 1rem;
  border-radius: 1.5rem;
  background: linear-gradient(135deg, #625bd2, #8b7ef0);
  color: #fff;
  text-align: center;
  box-shadow: 0 1rem 2.2rem rgb(82 76 183 / 20%);
}

.quiz-score-art {
  width: 6rem;
  margin-bottom: 0.3rem;
}

.quiz-score-eyebrow {
  margin: 0;
  color: #fff3bb;
  font-size: 0.9rem;
  font-weight: 800;
}

.quiz-score-value {
  margin: 0.15rem 0 0;
  font-size: clamp(3.2rem, 12vw, 5rem);
  font-weight: 950;
  letter-spacing: -0.07em;
  line-height: 1;
}

.quiz-score-value span {
  margin-left: 0.25rem;
  font-size: 1.4rem;
  font-weight: 750;
  letter-spacing: 0;
}

.quiz-score-summary {
  margin: 0;
  color: rgb(255 255 255 / 90%);
  font-weight: 700;
}

.quiz-history-prompt {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  justify-content: space-between;
  gap: 0.85rem;
  padding: 1rem;
  border: 1px solid #dedcf9;
  border-radius: 1rem;
  background: white;
  color: #514bb9;
}

.quiz-history-prompt p {
  margin: 0;
  font-weight: 750;
  line-height: 1.45;
}

.quiz-history-prompt-actions {
  display: flex;
  flex-wrap: wrap;
  gap: 0.55rem;
}

.quiz-history-link {
  display: inline-flex;
  min-height: 2.6rem;
  align-items: center;
  justify-content: center;
  padding: 0.55rem 0.85rem;
  border-radius: 0.75rem;
  background: #625bd2;
  color: white;
  font-weight: 800;
  white-space: nowrap;
}

.quiz-history-link--quiet {
  border: 1px solid #dedcf9;
  background: white;
  color: #514bb9;
}

.quiz-review {
  display: grid;
  gap: 0.85rem;
}

.quiz-review-heading {
  margin-block: 0.25rem 0.3rem;
}

.quiz-review-title {
  margin: 0;
  color: #292a50;
  font-size: clamp(1.3rem, 5vw, 1.8rem);
  font-weight: 850;
}

.quiz-review-card {
  padding: 1rem;
  border: 1px solid #e7e9f8;
  border-radius: 1.2rem;
  background: #fff;
  box-shadow: 0 0.5rem 1.3rem rgb(51 57 112 / 5%);
}

.quiz-review-question-heading {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 0.75rem;
}

.quiz-review-number {
  color: #625bd2;
  font-size: 0.82rem;
  font-weight: 850;
  letter-spacing: 0.04em;
  text-transform: uppercase;
}

.quiz-review-status {
  padding: 0.3rem 0.65rem;
  border-radius: 999px;
  font-size: 0.78rem;
  font-weight: 850;
}

.quiz-review-status--correct {
  background: #e4f7ed;
  color: #197448;
}

.quiz-review-status--incorrect {
  background: #fff2d6;
  color: #74590d;
}

.quiz-review-question {
  margin: 0.7rem 0;
  color: #292a50;
  font-size: 1rem;
  font-weight: 800;
  line-height: 1.5;
}

.quiz-review-answers {
  display: grid;
  gap: 0.55rem;
  margin: 0;
}

.quiz-review-answers div {
  padding: 0.65rem 0.75rem;
  border-radius: 0.75rem;
  background: #f7f7fc;
}

.quiz-review-answers dt {
  color: #686d89;
  font-size: 0.78rem;
  font-weight: 750;
}

.quiz-review-answers dd {
  margin: 0.2rem 0 0;
  color: #333552;
  font-size: 0.92rem;
  font-weight: 700;
  line-height: 1.45;
}

.quiz-review-explanation {
  margin: 0.75rem 0 0;
  padding: 0.75rem;
  border-left: 3px solid #f0c84b;
  border-radius: 0 0.65rem 0.65rem 0;
  background: #fff9e6;
  color: #5e5123;
  font-size: 0.92rem;
  line-height: 1.55;
}

.quiz-result-actions {
  display: grid;
  gap: 0.7rem;
  padding-bottom: 0.5rem;
}

.quiz-retry-button,
.quiz-back-button {
  display: inline-flex;
  min-height: 3.1rem;
  align-items: center;
  justify-content: center;
  gap: 0.5rem;
  padding: 0.75rem 1rem;
  border: 0;
  border-radius: 0.95rem;
  background: #625bd2;
  color: #fff;
  cursor: pointer;
  font: inherit;
  font-weight: 800;
  text-align: center;
}

.quiz-back-button {
  border: 1px solid #dedcf9;
  background: #fff;
  color: #514bb9;
}

@media (min-width: 40rem) {
  .quiz-results {
    gap: 1.8rem;
  }

  .quiz-score-card {
    padding: 2rem;
  }

  .quiz-review {
    gap: 1rem;
  }

  .quiz-review-card {
    padding: 1.25rem;
  }

  .quiz-review-answers {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }

  .quiz-result-actions {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
}
</style>
