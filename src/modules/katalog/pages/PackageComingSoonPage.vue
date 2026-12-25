<script setup>
import { ref, watch } from 'vue'
import { RouterLink, useRoute } from 'vue-router'
import LoadError from '../../../shared/components/LoadError.vue'
import LoadingState from '../../../shared/components/LoadingState.vue'
import { getPackage } from '../services/catalogService'

const route = useRoute()
const packageItem = ref(null)
const loading = ref(true)
const failed = ref(false)

async function loadPackage() {
  loading.value = true
  failed.value = false

  try {
    packageItem.value = await getPackage(route.params.subjectId, route.params.packageId)
  } catch (error) {
    console.error('Gagal memuat paket:', error)
    failed.value = true
  } finally {
    loading.value = false
  }
}

watch(
  () => [route.params.subjectId, route.params.packageId],
  loadPackage,
  { immediate: true },
)
</script>

<template>
  <main class="page-shell">
    <RouterLink
      class="back-link"
      :to="{ name: 'catalog-subject-packages', params: { subjectId: route.params.subjectId } }"
    >
      <svg viewBox="0 0 20 20" width="18" height="18" fill="none" aria-hidden="true">
        <path d="M16 10H4m5 5-5-5 5-5" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" />
      </svg>
      Kembali ke daftar paket
    </RouterLink>

    <LoadingState
      v-if="loading"
      title="Menyiapkan paket..."
      description="Sebentar ya, kami sedang membuka paket pilihanmu."
    />
    <LoadError
      v-else-if="failed"
      title="Paket belum berhasil dibuka"
      description="Coba periksa koneksi internetmu, lalu coba lagi."
      @retry="loadPackage"
    />
    <section v-else class="coming-soon-panel">
      <svg class="state-illustration" viewBox="0 0 160 140" fill="none" role="img" aria-label="Ilustrasi paket belajar">
        <ellipse cx="80" cy="123" rx="55" ry="8" fill="#DEDDF6" />
        <rect x="34" y="28" width="78" height="82" rx="15" fill="#E8E6FF" />
        <rect x="42" y="21" width="78" height="82" rx="15" fill="white" stroke="#C9C5FF" stroke-width="3" />
        <path d="M57 44h47M57 57h38M57 70h43" stroke="#9993E5" stroke-width="5" stroke-linecap="round" />
        <circle cx="111" cy="96" r="21" fill="#FFD76A" />
        <path d="m104 96 5 5 10-12" stroke="#514BB9" stroke-width="4" stroke-linecap="round" stroke-linejoin="round" />
        <path d="m34 22 4-8m-13 18 8-1m100-7 3-7m4 16 7-2" stroke="#8A83EE" stroke-width="3" stroke-linecap="round" />
      </svg>
      <p class="eyebrow">Satu langkah lagi!</p>
      <h1 class="coming-soon-title">{{ packageItem.name }} segera hadir</h1>
      <p class="coming-soon-copy">
        Paket ini belum siap dimainkan, tapi kami sedang menyiapkannya untukmu.
        Yuk, lihat paket lainnya dulu!
      </p>
    </section>
  </main>
</template>
