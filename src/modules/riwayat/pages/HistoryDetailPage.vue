<script setup>
import { ref, watch } from 'vue'
import { RouterLink, useRoute } from 'vue-router'
import { getHistoryDetail } from '../services/historyService'

const route = useRoute()
const history = ref(null)
const loading = ref(true)
const failed = ref(false)
const notFound = ref(false)

function formatDate(value) {
  return new Intl.DateTimeFormat('id-ID', {
    dateStyle: 'medium',
    timeStyle: 'short',
  }).format(new Date(value))
}

async function loadHistoryDetail() {
  loading.value = true
  failed.value = false
  notFound.value = false
  history.value = null

  try {
    history.value = await getHistoryDetail(route.params.historyId)
    notFound.value = !history.value
  } catch (error) {
    console.error('Gagal memuat rincian riwayat latihan:', error)
    failed.value = true
  } finally {
    loading.value = false
  }
}

watch(() => route.params.historyId, loadHistoryDetail, { immediate: true })
</script>

<template>
  <main class="page-shell history-detail-page">
    <RouterLink class="back-link" :to="{ name: 'history-list' }">
      Kembali ke riwayat
    </RouterLink>

    <p v-if="loading" class="detail-state" role="status">Memuat rincian latihan...</p>
    <section v-else-if="failed" class="detail-state" role="alert">
      <h1 class="detail-state-title">Rincian belum berhasil dimuat</h1>
      <p>Periksa koneksi internetmu, lalu coba lagi.</p>
      <button class="detail-action" type="button" @click="loadHistoryDetail">Coba lagi</button>
    </section>
    <section v-else-if="notFound" class="detail-state">
      <h1 class="detail-state-title">Riwayat tidak ditemukan</h1>
      <p>Riwayat ini tidak tersedia untuk akunmu.</p>
    </section>
    <template v-else-if="history">
      <header class="detail-heading">
        <p class="eyebrow">Rincian latihan</p>
        <h1 class="page-title">{{ history.package_name }}</h1>
        <p class="detail-date">{{ formatDate(history.created_at) }}</p>
        <p class="detail-score">
          {{ history.correct_count }} dari {{ history.total_questions }} benar
          <strong>{{ history.score }}/100</strong>
        </p>
      </header>

      <section class="detail-answers" aria-label="Jawaban dan pembahasan">
        <article
          v-for="answer in history.answers"
          :key="answer.question_number"
          class="detail-answer-card"
        >
          <div class="detail-answer-heading">
            <span class="detail-question-number">Soal {{ answer.question_number }}</span>
            <span
              class="detail-status"
              :class="answer.is_correct ? 'detail-status--correct' : 'detail-status--incorrect'"
            >
              {{ answer.is_correct ? 'Benar' : 'Belum tepat' }}
            </span>
          </div>
          <h2 class="detail-question">{{ answer.question_text }}</h2>
          <dl class="detail-answer-values">
            <div>
              <dt>Jawaban saya</dt>
              <dd>{{ answer.user_answer }}</dd>
            </div>
            <div>
              <dt>Jawaban benar</dt>
              <dd>{{ answer.correct_answer }}</dd>
            </div>
          </dl>
          <p class="detail-explanation">{{ answer.explanation }}</p>
        </article>
      </section>
    </template>
  </main>
</template>

<style scoped>
.history-detail-page {
  display: grid;
  gap: 1rem;
}

.detail-heading {
  margin-top: 0.5rem;
}

.detail-date {
  margin: 0.65rem 0 0;
  color: #777b98;
  font-size: 0.9rem;
}

.detail-score {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 0.75rem;
  margin: 0.85rem 0 0;
  color: #686d89;
}

.detail-score strong {
  padding: 0.35rem 0.7rem;
  border-radius: 999px;
  background: #f0efff;
  color: #514bb9;
  font-size: 1.05rem;
}

.detail-state {
  display: grid;
  justify-items: center;
  gap: 0.75rem;
  padding: 2rem 1.25rem;
  border: 1px solid #e7e9f8;
  border-radius: 1.4rem;
  background: white;
  color: #686d89;
  text-align: center;
}

.detail-state p {
  margin: 0;
  line-height: 1.55;
}

.detail-state-title {
  margin: 0;
  color: #292a50;
  font-size: 1.2rem;
  font-weight: 850;
}

.detail-action {
  display: inline-flex;
  min-height: 2.8rem;
  align-items: center;
  justify-content: center;
  padding: 0.65rem 1rem;
  border: 0;
  border-radius: 0.85rem;
  background: #625bd2;
  color: white;
  cursor: pointer;
  font: inherit;
  font-weight: 800;
}

.detail-answers {
  display: grid;
  gap: 0.85rem;
}

.detail-answer-card {
  padding: 1rem;
  border: 1px solid #e7e9f8;
  border-radius: 1.2rem;
  background: white;
  box-shadow: 0 0.5rem 1.3rem rgb(51 57 112 / 5%);
}

.detail-answer-heading {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 0.75rem;
}

.detail-question-number {
  color: #625bd2;
  font-size: 0.82rem;
  font-weight: 850;
  letter-spacing: 0.04em;
  text-transform: uppercase;
}

.detail-status {
  padding: 0.3rem 0.65rem;
  border-radius: 999px;
  font-size: 0.78rem;
  font-weight: 850;
}

.detail-status--correct {
  background: #e4f7ed;
  color: #197448;
}

.detail-status--incorrect {
  background: #fff2d6;
  color: #74590d;
}

.detail-question {
  margin: 0.7rem 0;
  color: #292a50;
  font-size: 1rem;
  font-weight: 800;
  line-height: 1.5;
}

.detail-answer-values {
  display: grid;
  gap: 0.55rem;
  margin: 0;
}

.detail-answer-values div {
  padding: 0.65rem 0.75rem;
  border-radius: 0.75rem;
  background: #f7f7fc;
}

.detail-answer-values dt {
  color: #686d89;
  font-size: 0.78rem;
  font-weight: 750;
}

.detail-answer-values dd {
  margin: 0.2rem 0 0;
  color: #333552;
  font-size: 0.92rem;
  font-weight: 700;
  line-height: 1.45;
}

.detail-explanation {
  margin: 0.75rem 0 0;
  padding: 0.75rem;
  border-left: 3px solid #f0c84b;
  border-radius: 0 0.65rem 0.65rem 0;
  background: #fff9e6;
  color: #5e5123;
  font-size: 0.92rem;
  line-height: 1.55;
}

@media (min-width: 40rem) {
  .detail-answer-card {
    padding: 1.25rem;
  }

  .detail-answer-values {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
}
</style>
