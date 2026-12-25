<script setup>
import { onMounted, ref } from 'vue'
import { RouterLink } from 'vue-router'
import EmptyState from '../../../shared/components/EmptyState.vue'
import LoadError from '../../../shared/components/LoadError.vue'
import LoadingState from '../../../shared/components/LoadingState.vue'
import WelcomeBanner from '../components/WelcomeBanner.vue'
import { getSubjects } from '../services/catalogService'

const subjects = ref([])
const loading = ref(true)
const failed = ref(false)

async function loadSubjects() {
  loading.value = true
  failed.value = false

  try {
    subjects.value = await getSubjects()
  } catch (error) {
    console.error('Gagal memuat mata pelajaran:', error)
    failed.value = true
  } finally {
    loading.value = false
  }
}

onMounted(loadSubjects)
</script>

<template>
  <main class="page-shell">
    <WelcomeBanner />

    <section class="page-heading" aria-labelledby="subjects-heading">
      <p class="eyebrow">Pilih dan mulai</p>
      <h2 id="subjects-heading" class="page-title">Mata pelajaran</h2>
      <p class="page-description">Mau belajar apa hari ini? Pilih satu, yuk!</p>
    </section>

    <LoadingState
      v-if="loading"
      title="Mencari mata pelajaran..."
      description="Sebentar ya, kami sedang menyiapkan pilihan untukmu."
    />
    <LoadError
      v-else-if="failed"
      title="Mata pelajaran belum berhasil dimuat"
      description="Periksa koneksi internetmu, lalu coba lagi."
      @retry="loadSubjects"
    />
    <EmptyState
      v-else-if="subjects.length === 0"
      title="Belum ada mata pelajaran"
      description="Pilihan belajar baru akan muncul di sini. Coba cek lagi nanti, ya!"
    />
    <div v-else class="subject-grid">
      <RouterLink
        v-for="subject in subjects"
        :key="subject.id"
        class="subject-card"
        :to="{ name: 'catalog-subject-packages', params: { subjectId: subject.id } }"
      >
        <span class="subject-icon" aria-hidden="true">
          <svg viewBox="0 0 28 28" width="26" height="26" fill="none">
            <path d="M4 6.5c0-1.1.9-2 2-2h6a4 4 0 0 1 4 4v15a4 4 0 0 0-4-4H6a2 2 0 0 0-2 2v-15Z" stroke="currentColor" stroke-width="2" stroke-linejoin="round" />
            <path d="M24 6.5c0-1.1-.9-2-2-2h-6a4 4 0 0 0-4 4v15a4 4 0 0 1 4-4h6a2 2 0 0 1 2 2v-15Z" stroke="currentColor" stroke-width="2" stroke-linejoin="round" />
          </svg>
        </span>
        <span class="subject-card-copy">
          <span class="subject-card-title">{{ subject.name }}</span>
          <span class="subject-card-hint">Lihat paket latihan</span>
        </span>
        <svg class="card-arrow" viewBox="0 0 20 20" width="20" height="20" fill="none" aria-hidden="true">
          <path d="M4 10h12m-5-5 5 5-5 5" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" />
        </svg>
      </RouterLink>
    </div>
  </main>
</template>
