<script setup>
import { onMounted, ref } from 'vue'
import { RouterLink } from 'vue-router'
import { getHistoryList } from '../services/historyService'

const history = ref([])
const loading = ref(true)
const failed = ref(false)

function formatDate(value) {
  return new Intl.DateTimeFormat('id-ID', {
    dateStyle: 'medium',
    timeStyle: 'short',
  }).format(new Date(value))
}

async function loadHistory() {
  loading.value = true
  failed.value = false

  try {
    history.value = await getHistoryList()
  } catch (error) {
    console.error('Gagal memuat riwayat latihan:', error)
    failed.value = true
  } finally {
    loading.value = false
  }
}

onMounted(loadHistory)
</script>

<template>
  <main class="page-shell history-page">
    <RouterLink class="back-link" to="/">Kembali ke beranda</RouterLink>
    <section class="page-heading" aria-labelledby="history-title">
      <p class="eyebrow">Perjalanan belajarmu</p>
      <h1 id="history-title" class="page-title">Riwayat latihan</h1>
      <p class="page-description">Lihat hasil latihan yang sudah kamu selesaikan.</p>
    </section>

    <div v-if="loading" class="history-state" role="status">
      Memuat riwayat latihan...
    </div>
    <section v-else-if="failed" class="history-state" role="alert">
      <h2 class="history-state-title">Riwayat belum berhasil dimuat</h2>
      <p>Periksa koneksi internetmu, lalu coba lagi.</p>
      <button class="history-action" type="button" @click="loadHistory">Coba lagi</button>
    </section>
    <section v-else-if="history.length === 0" class="history-state">
      <h2 class="history-state-title">Belum ada riwayat latihan</h2>
      <p>Selesaikan latihan saat masuk untuk menyimpan hasilnya di sini.</p>
      <RouterLink class="history-action" to="/">Pilih latihan</RouterLink>
    </section>
    <ol v-else class="history-list">
      <li v-for="item in history" :key="item.id">
        <RouterLink
          class="history-card"
          :to="{ name: 'history-detail', params: { historyId: item.id } }"
        >
          <span class="history-card-main">
            <span class="history-package">{{ item.package_name }}</span>
            <time class="history-date" :datetime="item.created_at">
              {{ formatDate(item.created_at) }}
            </time>
          </span>
          <span class="history-card-result">
            <span class="history-correct">
              {{ item.correct_count }}/{{ item.total_questions }} benar
            </span>
            <span class="history-score">{{ item.score }}<small>/100</small></span>
          </span>
          <svg class="history-arrow" viewBox="0 0 20 20" width="20" height="20" fill="none" aria-hidden="true">
            <path d="M4 10h12m-5-5 5 5-5 5" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" />
          </svg>
        </RouterLink>
      </li>
    </ol>
  </main>
</template>

<style scoped>
.history-page {
  display: grid;
}

.history-state {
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

.history-state p {
  margin: 0;
  line-height: 1.55;
}

.history-state-title {
  margin: 0;
  color: #292a50;
  font-size: 1.2rem;
  font-weight: 850;
}

.history-action {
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

.history-list {
  display: grid;
  gap: 0.75rem;
  margin: 0;
  padding: 0;
  list-style: none;
}

.history-card {
  display: flex;
  min-height: 5.5rem;
  align-items: center;
  gap: 1rem;
  padding: 1rem;
  border: 1px solid #e7e9f8;
  border-radius: 1.15rem;
  background: white;
  box-shadow: 0 0.5rem 1.4rem rgb(51 57 112 / 5%);
}

.history-card:hover {
  border-color: #c9c6ff;
  box-shadow: 0 0.7rem 1.7rem rgb(51 57 112 / 9%);
}

.history-card-main {
  display: grid;
  min-width: 0;
  flex: 1;
  gap: 0.3rem;
}

.history-package {
  overflow: hidden;
  color: #292a50;
  font-weight: 850;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.history-date {
  color: #777b98;
  font-size: 0.82rem;
}

.history-card-result {
  display: grid;
  justify-items: end;
  gap: 0.15rem;
}

.history-correct {
  color: #686d89;
  font-size: 0.8rem;
  white-space: nowrap;
}

.history-score {
  color: #514bb9;
  font-size: 1.2rem;
  font-weight: 900;
}

.history-score small {
  margin-left: 0.1rem;
  font-size: 0.72rem;
  font-weight: 750;
}

.history-arrow {
  flex: 0 0 auto;
  color: #625bd2;
}
</style>
