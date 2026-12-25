<script setup>
import { ref, watch } from 'vue'
import { RouterLink, useRoute } from 'vue-router'
import EmptyState from '../../../shared/components/EmptyState.vue'
import LoadError from '../../../shared/components/LoadError.vue'
import LoadingState from '../../../shared/components/LoadingState.vue'
import { getSubjectPackages } from '../services/catalogService'

const route = useRoute()
const subject = ref(null)
const packages = ref([])
const loading = ref(true)
const failed = ref(false)

async function loadPackages() {
  loading.value = true
  failed.value = false

  try {
    const catalog = await getSubjectPackages(route.params.subjectId)
    subject.value = catalog.subject
    packages.value = catalog.packages
  } catch (error) {
    console.error('Gagal memuat paket mata pelajaran:', error)
    failed.value = true
  } finally {
    loading.value = false
  }
}

watch(() => route.params.subjectId, loadPackages, { immediate: true })
</script>

<template>
  <main class="page-shell">
    <RouterLink class="back-link" to="/">
      <svg viewBox="0 0 20 20" width="18" height="18" fill="none" aria-hidden="true">
        <path d="M16 10H4m5 5-5-5 5-5" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" />
      </svg>
      Kembali ke mata pelajaran
    </RouterLink>

    <section class="page-heading" aria-labelledby="packages-heading">
      <p class="eyebrow">Waktunya berlatih</p>
      <h1 id="packages-heading" class="page-title">
        {{ subject?.name || 'Paket latihan' }}
      </h1>
      <p class="page-description">Pilih paket yang ingin kamu coba.</p>
    </section>

    <LoadingState
      v-if="loading"
      title="Menyiapkan paket latihan..."
      description="Sebentar ya, kami sedang mencarikan paket untukmu."
    />
    <LoadError
      v-else-if="failed"
      title="Paket latihan belum berhasil dimuat"
      description="Coba periksa koneksi internetmu, lalu muat ulang daftar paket."
      @retry="loadPackages"
    />
    <EmptyState
      v-else-if="packages.length === 0"
      title="Belum ada paket latihan"
      description="Paket untuk mata pelajaran ini belum tersedia. Coba kembali lagi nanti!"
    />
    <div v-else class="package-list">
      <RouterLink
        v-for="packageItem in packages"
        :key="packageItem.id"
        class="package-card"
        :to="{
          name: 'catalog-package-coming-soon',
          params: { subjectId: route.params.subjectId, packageId: packageItem.id },
        }"
      >
        <span class="subject-icon" aria-hidden="true">
          <svg viewBox="0 0 28 28" width="26" height="26" fill="none">
            <rect x="4" y="4" width="20" height="20" rx="6" stroke="currentColor" stroke-width="2" />
            <path d="M9 10h10M9 14h7M9 18h5" stroke="currentColor" stroke-width="2" stroke-linecap="round" />
          </svg>
        </span>
        <span class="package-card-copy">
          <span class="package-card-title">{{ packageItem.name }}</span>
          <span class="package-card-description">
            {{ packageItem.description || 'Deskripsi paket belum tersedia.' }}
          </span>
          <span class="package-meta">
            <span v-if="packageItem.gradeLevel" class="meta-pill meta-pill--yellow">
              Kelas {{ packageItem.gradeLevel }}
            </span>
            <span class="meta-pill">{{ packageItem.questionCount }} soal</span>
          </span>
        </span>
        <svg class="card-arrow" viewBox="0 0 20 20" width="20" height="20" fill="none" aria-hidden="true">
          <path d="M4 10h12m-5-5 5 5-5 5" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" />
        </svg>
      </RouterLink>
    </div>
  </main>
</template>
