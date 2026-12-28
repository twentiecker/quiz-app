<script setup>
import { onMounted, ref } from 'vue'
import { RouterLink } from 'vue-router'
import { authState, refreshProfile } from '../../../shared/auth'
import {
  getClasses,
  getProfile,
  PROFILE_AVATARS,
  updateProfile,
} from '../services/profileService'

const profile = ref(null)
const classes = ref([])
const loading = ref(true)
const saving = ref(false)
const errorMessage = ref('')
const successMessage = ref('')

onMounted(async () => {
  try {
    const [profileData, classOptions] = await Promise.all([
      getProfile(authState.user.id),
      getClasses(),
    ])
    profile.value = {
      ...profileData,
      class_id: profileData.class_id ?? '',
      leaderboard_opt_in: profileData.leaderboard_opt_in === true,
    }
    classes.value = classOptions
  } catch (error) {
    console.error('Gagal memuat profil:', error)
    errorMessage.value = 'Profil belum berhasil dimuat. Coba muat ulang halaman.'
  } finally {
    loading.value = false
  }
})

async function saveProfile() {
  if (!profile.value) {
    return
  }

  const nickname = profile.value.nickname.trim()
  if (!nickname || nickname.length > 20) {
    errorMessage.value = 'Nama panggilan wajib diisi dan maksimal 20 karakter.'
    return
  }

  errorMessage.value = ''
  successMessage.value = ''
  saving.value = true
  try {
    const updatedProfile = await updateProfile(authState.user.id, {
      nickname,
      avatar: profile.value.avatar,
      classId: profile.value.class_id || null,
      leaderboardOptIn: profile.value.leaderboard_opt_in,
    })
    profile.value = {
      ...updatedProfile,
      class_id: updatedProfile.class_id ?? '',
      leaderboard_opt_in: updatedProfile.leaderboard_opt_in === true,
    }
    await refreshProfile()
    successMessage.value = 'Profil berhasil disimpan.'
  } catch (error) {
    console.error('Gagal menyimpan profil:', error)
    errorMessage.value = error.message || 'Profil belum berhasil disimpan. Coba lagi.'
  } finally {
    saving.value = false
  }
}
</script>

<template>
  <main class="profile-page">
    <RouterLink class="back-link" to="/">Kembali ke beranda</RouterLink>
    <section class="profile-card" aria-labelledby="profile-title">
      <p class="eyebrow">Akunmu</p>
      <h1 id="profile-title" class="page-title">Profil</h1>

      <p v-if="loading" class="profile-status" role="status">Memuat profil...</p>
      <form v-else-if="profile" class="profile-form" @submit.prevent="saveProfile">
        <fieldset class="avatar-field">
          <legend>Avatar emoji</legend>
          <div class="avatar-options">
            <label
              v-for="avatar in PROFILE_AVATARS"
              :key="avatar"
              class="avatar-option"
              :class="{ 'avatar-option--selected': profile.avatar === avatar }"
            >
              <input v-model="profile.avatar" type="radio" name="avatar" :value="avatar">
              <span aria-hidden="true">{{ avatar }}</span>
              <span class="visually-hidden">{{ avatar }}</span>
            </label>
          </div>
        </fieldset>

        <label class="form-field">
          <span>Nama panggilan</span>
          <input v-model="profile.nickname" type="text" maxlength="20" autocomplete="nickname" required>
          <small>Jangan gunakan nama lengkap. Maksimal 20 karakter.</small>
        </label>

        <label class="form-field">
          <span>Kelas (opsional)</span>
          <select v-model="profile.class_id">
            <option value="">Tidak memilih</option>
            <option
              v-for="classOption in classes"
              :key="classOption.id"
              :value="classOption.id"
            >
              {{ classOption.label }}
            </option>
          </select>
        </label>

        <label class="leaderboard-opt-in">
          <input v-model="profile.leaderboard_opt_in" type="checkbox">
          <span>
            <strong>Ikut di leaderboard</strong>
            <small>
              Jika ikut, nama panggilan, avatar, kelas profil (jika diisi), dan poinmu akan terlihat.
            </small>
          </span>
        </label>

        <label class="form-field">
          <span>Email</span>
          <input :value="authState.user.email" type="email" readonly>
          <small>Email hanya ditampilkan dan tidak dapat diubah di profil.</small>
        </label>

        <p v-if="errorMessage" class="form-error" role="alert">{{ errorMessage }}</p>
        <p v-if="successMessage" class="form-success" role="status">{{ successMessage }}</p>
        <button class="primary-button form-submit" type="submit" :disabled="saving">
          {{ saving ? 'Menyimpan...' : 'Simpan profil' }}
        </button>
      </form>
      <p v-else class="form-error" role="alert">
        {{ errorMessage }}
      </p>
    </section>
  </main>
</template>

<style scoped>
.profile-page {
  width: min(100% - 2rem, 42rem);
  margin: 0 auto;
  padding-block: 2rem 4rem;
}

.profile-card {
  margin-top: 1rem;
  padding: 1.5rem;
  border: 1px solid #e7e9f8;
  border-radius: 1.5rem;
  background: white;
  box-shadow: 0 0.8rem 2rem rgb(51 57 112 / 8%);
}

.profile-form {
  display: grid;
  gap: 1.2rem;
  margin-top: 1.5rem;
}

.avatar-field {
  min-width: 0;
  margin: 0;
  padding: 0;
  border: 0;
}

.avatar-field legend {
  margin-bottom: 0.65rem;
  color: #292a50;
  font-size: 0.92rem;
  font-weight: 750;
}

.avatar-options {
  display: flex;
  flex-wrap: wrap;
  gap: 0.55rem;
}

.avatar-option {
  position: relative;
  display: grid;
  width: 3rem;
  height: 3rem;
  place-items: center;
  border: 2px solid #e7e9f8;
  border-radius: 50%;
  background: #f7f7ff;
  cursor: pointer;
  font-size: 1.45rem;
}

.avatar-option--selected {
  border-color: #625bd2;
  background: #f0efff;
  box-shadow: 0 0 0 3px rgb(98 91 210 / 16%);
}

.avatar-option input {
  position: absolute;
  width: 1px;
  height: 1px;
  opacity: 0;
}

.avatar-option:focus-within {
  outline: 3px solid #f5bd35;
  outline-offset: 3px;
}

.visually-hidden {
  position: absolute;
  width: 1px;
  height: 1px;
  overflow: hidden;
  clip: rect(0, 0, 0, 0);
  white-space: nowrap;
  clip-path: inset(50%);
}

.form-field {
  display: grid;
  gap: 0.45rem;
  color: #292a50;
  font-size: 0.92rem;
  font-weight: 750;
}

.form-field input,
.form-field select {
  width: 100%;
  min-height: 3rem;
  padding: 0.7rem 0.8rem;
  border: 1px solid #dfe1f2;
  border-radius: 0.75rem;
  color: #292a50;
  font: inherit;
}

.form-field input:focus,
.form-field select:focus {
  border-color: #625bd2;
  outline: 3px solid rgb(98 91 210 / 16%);
}

.form-field input[readonly] {
  background: #f5f6fc;
  color: #686d89;
}

.form-field small {
  color: #686d89;
  font-size: 0.82rem;
  font-weight: 500;
  line-height: 1.5;
}

.leaderboard-opt-in {
  display: flex;
  align-items: flex-start;
  gap: 0.75rem;
  padding: 1rem;
  border: 1px solid #e7e9f8;
  border-radius: 0.9rem;
  background: #f9f9ff;
  color: #292a50;
  cursor: pointer;
}

.leaderboard-opt-in input {
  width: 1.2rem;
  height: 1.2rem;
  flex: 0 0 auto;
  margin: 0.12rem 0 0;
  accent-color: #625bd2;
}

.leaderboard-opt-in span {
  display: grid;
  gap: 0.35rem;
}

.leaderboard-opt-in strong {
  font-size: 0.92rem;
}

.leaderboard-opt-in small {
  color: #686d89;
  font-size: 0.82rem;
  font-weight: 500;
  line-height: 1.5;
}

.profile-status,
.form-error,
.form-success {
  margin: 1rem 0 0;
  font-size: 0.9rem;
  line-height: 1.5;
}

.profile-status {
  color: #686d89;
}

.form-error {
  color: #a32637;
}

.form-success {
  color: #256d46;
}

.form-submit {
  width: 100%;
}

.form-submit:disabled {
  cursor: wait;
  opacity: 0.7;
}

@media (min-width: 40rem) {
  .profile-card {
    padding: 2rem;
  }
}
</style>
