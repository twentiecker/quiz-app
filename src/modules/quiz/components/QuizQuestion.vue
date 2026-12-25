<script setup>
defineProps({
  question: {
    type: Object,
    required: true,
  },
  questionNumber: {
    type: Number,
    required: true,
  },
  totalQuestions: {
    type: Number,
    required: true,
  },
  selectedOptionId: {
    type: String,
    default: null,
  },
})

defineEmits(['select-option'])

const optionLetters = ['A', 'B', 'C', 'D']
</script>

<template>
  <section class="quiz-question-card" aria-labelledby="question-text">
    <div class="quiz-progress-heading">
      <span class="quiz-progress-label">Latihan</span>
      <span class="quiz-progress-count">Soal {{ questionNumber }} dari {{ totalQuestions }}</span>
    </div>
    <div class="quiz-progress-track" aria-hidden="true">
      <span
        class="quiz-progress-value"
        :style="{ width: `${(questionNumber / totalQuestions) * 100}%` }"
      />
    </div>

    <h1 id="question-text" class="quiz-question-text">{{ question.questionText }}</h1>
    <p class="quiz-option-hint">Pilih satu jawaban yang menurutmu paling tepat.</p>

    <div class="quiz-options">
      <button
        v-for="(option, index) in question.options"
        :key="option.id"
        class="quiz-option"
        :class="{ 'quiz-option--selected': selectedOptionId === option.id }"
        type="button"
        :aria-pressed="selectedOptionId === option.id"
        @click="$emit('select-option', option.id)"
      >
        <span class="quiz-option-letter">{{ optionLetters[index] }}</span>
        <span class="quiz-option-text">{{ option.option_text }}</span>
        <svg
          v-if="selectedOptionId === option.id"
          class="quiz-option-check"
          viewBox="0 0 20 20"
          width="20"
          height="20"
          fill="none"
          aria-hidden="true"
        >
          <path d="m4 10 4 4 8-8" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" />
        </svg>
      </button>
    </div>
  </section>
</template>

<style scoped>
.quiz-question-card {
  padding: 1.15rem;
  border: 1px solid #e7e9f8;
  border-radius: 1.4rem;
  background: #fff;
  box-shadow: 0 0.6rem 1.6rem rgb(51 57 112 / 6%);
}

.quiz-progress-heading {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 1rem;
}

.quiz-progress-label {
  color: #625bd2;
  font-size: 0.8rem;
  font-weight: 850;
  letter-spacing: 0.08em;
  text-transform: uppercase;
}

.quiz-progress-count {
  color: #646987;
  font-size: 0.9rem;
  font-weight: 750;
}

.quiz-progress-track {
  height: 0.55rem;
  overflow: hidden;
  margin-top: 0.75rem;
  border-radius: 999px;
  background: #eeedfb;
}

.quiz-progress-value {
  display: block;
  height: 100%;
  border-radius: inherit;
  background: linear-gradient(90deg, #625bd2, #9188f4);
  transition: width 180ms ease;
}

.quiz-question-text {
  margin: 1.5rem 0 0;
  color: #292a50;
  font-size: clamp(1.3rem, 5vw, 1.8rem);
  font-weight: 850;
  line-height: 1.35;
}

.quiz-option-hint {
  margin: 0.6rem 0 1.1rem;
  color: #686d89;
  font-size: 0.92rem;
}

.quiz-options {
  display: grid;
  gap: 0.7rem;
}

.quiz-option {
  display: flex;
  min-height: 3.7rem;
  align-items: center;
  gap: 0.8rem;
  padding: 0.7rem 0.85rem;
  border: 2px solid #e7e9f8;
  border-radius: 1rem;
  background: #fff;
  color: #353653;
  cursor: pointer;
  text-align: left;
  transition: border-color 150ms ease, background-color 150ms ease, transform 150ms ease;
}

.quiz-option:hover {
  transform: translateY(-1px);
  border-color: #bcb8f3;
  background: #faf9ff;
}

.quiz-option--selected {
  border-color: #625bd2;
  background: #f3f2ff;
}

.quiz-option-letter {
  display: grid;
  width: 2rem;
  height: 2rem;
  flex: 0 0 auto;
  place-items: center;
  border-radius: 0.65rem;
  background: #f0efff;
  color: #514bb9;
  font-size: 0.85rem;
  font-weight: 900;
}

.quiz-option--selected .quiz-option-letter {
  background: #625bd2;
  color: #fff;
}

.quiz-option-text {
  flex: 1;
  font-size: 0.98rem;
  font-weight: 650;
  line-height: 1.4;
}

.quiz-option-check {
  flex: 0 0 auto;
  color: #514bb9;
}

@media (min-width: 40rem) {
  .quiz-question-card {
    padding: 1.75rem;
  }

  .quiz-options {
    gap: 0.85rem;
  }
}
</style>
