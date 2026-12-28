<script setup>
import { computed, onMounted, ref } from 'vue'
import { authState } from '../../../shared/auth'
import LoadError from '../../../shared/components/LoadError.vue'
import LoadingState from '../../../shared/components/LoadingState.vue'
import { getLeaderboard, getLeaderboardFilters } from '../services/leaderboardService'

const subjects = ref([])
const classes = ref([])
const subjectId = ref('')
const classId = ref('')
const rows = ref([])
const loadingFilters = ref(true)
const filtersFailed = ref(false)
const loading = ref(false)
const failed = ref(false)
let requestSequence = 0

const isOptedIn = computed(
  () => authState.profile?.leaderboard_opt_in === true,
)
const hasCurrentUserRow = computed(
  () => rows.value.some((row) => row.is_me),
)

async function loadFilters() {
  loadingFilters.value = true
  filtersFailed.value = false

  try {
    const filters = await getLeaderboardFilters()
    subjects.value = filters.subjects
    classes.value = filters.classes
  } catch (error) {
    console.error('Gagal memuat filter leaderboard:', error)
    filtersFailed.value = true
  } finally {
    loadingFilters.value = false
  }
}

async function loadLeaderboard() {
  const currentRequest = ++requestSequence
  failed.value = false

  if (!subjectId.value) {
    rows.value = []
    loading.value = false
    return
  }

  loading.value = true
  try {
    const leaderboardRows = await getLeaderboard(subjectId.value, classId.value)
    if (currentRequest === requestSequence) {
      rows.value = leaderboardRows
    }
  } catch (error) {
    if (currentRequest !== requestSequence) {
      return
    }
    console.error('Gagal memuat leaderboard:', error)
    failed.value = true
  } finally {
    if (currentRequest === requestSequence) {
      loading.value = false
    }
  }
}

onMounted(loadFilters)
</script>

<template>
  <main class="page-shell leaderboard-page">
    <section class="page-heading" aria-labelledby="leaderboard-title">
      <p class="eyebrow">Belajar bersama</p>
      <h1 id="leaderboard-title" class="page-title">Leaderboard</h1>
      <p class="page-description">
        Lihat poin dari skor terbaik tiap paket. Hanya peserta yang memilih ikut yang tampil.
      </p>
    </section>

    <LoadingState
      v-if="loadingFilters"
      title="Menyiapkan leaderboard..."
      description="Sebentar, kami sedang memuat pilihan filter."
    />
    <LoadError
      v-else-if="filtersFailed"
      title="Leaderboard belum berhasil dimuat"
      description="Periksa koneksi internetmu, lalu coba lagi."
      @retry="loadFilters"
    />
    <template v-else>
      <section class="leaderboard-filters" aria-label="Filter leaderboard">
        <label class="leaderboard-filter">
          <span>Mata pelajaran <strong>(wajib)</strong></span>
          <select v-model="subjectId" required @change="loadLeaderboard">
            <option value="">Pilih mata pelajaran</option>
            <option
              v-for="subject in subjects"
              :key="subject.id"
              :value="subject.id"
            >
              {{ subject.name }}
            </option>
          </select>
        </label>

        <label class="leaderboard-filter">
          <span>Kelas paket</span>
          <select v-model="classId" :disabled="!subjectId" @change="loadLeaderboard">
            <option value="">Semua kelas</option>
            <option
              v-for="classOption in classes"
              :key="classOption.id"
              :value="classOption.id"
            >
              {{ classOption.label }}
            </option>
          </select>
        </label>
      </section>

      <LoadingState
        v-if="loading"
        title="Memuat peringkat..."
        description="Kami sedang menghitung poin peserta."
      />
      <LoadError
        v-else-if="failed"
        title="Peringkat belum berhasil dimuat"
        description="Coba periksa koneksi internetmu, lalu muat ulang leaderboard."
        @retry="loadLeaderboard"
      />
      <p v-else-if="!subjectId" class="leaderboard-state" role="status">
        Pilih mata pelajaran untuk melihat peringkat.
      </p>
      <section v-else-if="rows.length === 0" class="leaderboard-state">
        <h2>Belum ada poin pada filter ini</h2>
        <p v-if="isOptedIn">
          Kamu sudah ikut leaderboard. Coba selesaikan latihan pada mata pelajaran dan kelas
          paket yang dipilih untuk mulai mengumpulkan poin.
        </p>
        <p v-else>
          Belum ada peserta yang memiliki poin pada pilihan ini. Kamu tetap bisa melihat
          leaderboard tanpa ikut serta.
        </p>
      </section>
      <section v-else class="leaderboard-results" aria-label="Peringkat peserta">
        <p
          v-if="isOptedIn && !hasCurrentUserRow"
          class="leaderboard-invitation"
          role="status"
        >
          Kamu sudah ikut leaderboard, tetapi belum punya poin pada filter ini. Coba mulai
          latihan untuk mengumpulkan poin.
        </p>
        <div class="leaderboard-table-wrap">
          <table class="leaderboard-table">
            <thead>
              <tr>
                <th scope="col">Peringkat</th>
                <th scope="col">Peserta</th>
                <th scope="col">Kelas profil</th>
                <th scope="col">Poin</th>
              </tr>
            </thead>
            <tbody>
              <tr
                v-for="row in rows"
                :key="row.rank"
                :class="{ 'leaderboard-row--me': row.is_me }"
              >
                <td>{{ row.rank }}</td>
                <td>
                  <span class="leaderboard-participant">
                    <span class="leaderboard-avatar" aria-hidden="true">{{ row.avatar }}</span>
                    <span>{{ row.nickname }}</span>
                    <span v-if="row.is_me" class="leaderboard-me-label">Kamu</span>
                  </span>
                </td>
                <td>{{ row.class_label || '—' }}</td>
                <td class="leaderboard-points">{{ row.points }}</td>
              </tr>
            </tbody>
          </table>
        </div>
      </section>
    </template>
  </main>
</template>

<style scoped>
.leaderboard-page {
  display: grid;
  gap: 1rem;
}

.leaderboard-filters {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(min(100%, 15rem), 1fr));
  gap: 0.9rem;
  padding: 1rem;
  border: 1px solid #e7e9f8;
  border-radius: 1.1rem;
  background: #fff;
}

.leaderboard-filter {
  display: grid;
  gap: 0.45rem;
  color: #292a50;
  font-size: 0.9rem;
  font-weight: 750;
}

.leaderboard-filter strong {
  color: #686d89;
  font-size: 0.78rem;
}

.leaderboard-filter select {
  width: 100%;
  min-height: 2.9rem;
  padding: 0.65rem 0.75rem;
  border: 1px solid #dfe1f2;
  border-radius: 0.75rem;
  background: #fff;
  color: #292a50;
  font: inherit;
}

.leaderboard-filter select:focus {
  border-color: #625bd2;
  outline: 3px solid rgb(98 91 210 / 16%);
}

.leaderboard-filter select:disabled {
  background: #f5f6fc;
  color: #686d89;
}

.leaderboard-state,
.leaderboard-invitation {
  margin: 0;
  padding: 1.25rem;
  border: 1px solid #e7e9f8;
  border-radius: 1.1rem;
  background: #fff;
  color: #646987;
  line-height: 1.55;
  text-align: center;
}

.leaderboard-state h2 {
  margin: 0 0 0.5rem;
  color: #292a50;
  font-size: 1.15rem;
}

.leaderboard-state p {
  margin: 0;
}

.leaderboard-results {
  display: grid;
  gap: 0.8rem;
}

.leaderboard-invitation {
  border-color: #dedcf9;
  background: #f8f7ff;
  color: #514bb9;
  font-weight: 650;
  text-align: left;
}

.leaderboard-table-wrap {
  overflow-x: auto;
  border: 1px solid #e7e9f8;
  border-radius: 1.1rem;
  background: #fff;
  box-shadow: 0 0.5rem 1.4rem rgb(51 57 112 / 5%);
}

.leaderboard-table {
  width: 100%;
  border-collapse: collapse;
  text-align: left;
}

.leaderboard-table th,
.leaderboard-table td {
  padding: 0.85rem 1rem;
  border-bottom: 1px solid #ececf6;
  white-space: nowrap;
}

.leaderboard-table th {
  background: #f8f8ff;
  color: #686d89;
  font-size: 0.78rem;
  font-weight: 850;
  letter-spacing: 0.04em;
  text-transform: uppercase;
}

.leaderboard-table tbody tr:last-child td {
  border-bottom: 0;
}

.leaderboard-table tbody tr {
  color: #353653;
  font-size: 0.92rem;
}

.leaderboard-row--me {
  background: #f3f2ff;
  font-weight: 750;
}

.leaderboard-participant {
  display: inline-flex;
  align-items: center;
  gap: 0.55rem;
}

.leaderboard-avatar {
  font-size: 1.25rem;
}

.leaderboard-me-label {
  padding: 0.2rem 0.5rem;
  border-radius: 999px;
  background: #e7e5ff;
  color: #514bb9;
  font-size: 0.72rem;
  font-weight: 850;
}

.leaderboard-points {
  color: #514bb9;
  font-weight: 900;
}

@media (max-width: 40rem) {
  .leaderboard-table th,
  .leaderboard-table td {
    padding: 0.75rem;
  }
}
</style>
