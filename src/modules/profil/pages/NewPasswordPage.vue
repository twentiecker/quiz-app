<script setup>
import { onMounted, ref } from 'vue'
import { RouterLink } from 'vue-router'
import { getSupabaseClient } from '../../../shared/supabase'
import { updatePassword } from '../services/profileService'

const password = ref('')
const confirmPassword = ref('')
const submitting = ref(false)
const errorMessage = ref('')
const linkInvalid = ref(false)
const updated = ref(false)

function hasAuthErrorInUrl() {
  const hashParams = new URLSearchParams(window.location.hash.replace(/^#/, ''))
  const searchParams = new URLSearchParams(window.location.search)
  return Boolean(
    hashParams.get('error')
    || hashParams.get('error_code')
    || searchParams.get('error')
    || searchParams.get('error_code'),
  )
}

onMounted(async () => {
  if (hasAuthErrorInUrl()) {
    linkInvalid.value = true
    return
  }

  try {
    const { data, error } = await getSupabaseClient().auth.getSession()
    if (error) {
      throw error
    }
    linkInvalid.value = !data.session
  } catch (error) {
    console.error('Gagal memeriksa tautan reset password:', error)
    errorMessage.value = 'Tautan reset belum dapat diperiksa. Coba buka tautan dari email lagi.'
  }
})

async function submitNewPassword() {
  errorMessage.value = ''
  if (password.value.length < 8) {
    errorMessage.value = 'Password minimal 8 karakter.'
    return
  }
  if (password.value !== confirmPassword.value) {
    errorMessage.value = 'Konfirmasi password harus sama.'
    return
  }

  submitting.value = true
  try {
    await updatePassword(password.value)
    updated.value = true
  } catch (error) {
    console.error('Gagal memperbarui password:', error)
    errorMessage.value = error.message || 'Password baru belum berhasil disimpan. Coba lagi.'
  } finally {
    submitting.value = false
  }
}
</script>

<template>
  <main class="auth-page">
    <section class="auth-card" aria-labelledby="new-password-title">
      <p class="eyebrow">Pemulihan akun</p>
      <h1 id="new-password-title" class="page-title">Buat password baru</h1>

      <p v-if="linkInvalid" class="form-error" role="alert">
        Tautan reset tidak valid atau sudah kedaluwarsa.
        <RouterLink :to="{ name: 'profile-forgot-password' }">Minta tautan baru</RouterLink>.
      </p>
      <template v-else-if="updated">
        <p class="form-success" role="status">
          Password berhasil diperbarui. Silakan masuk dengan password baru.
        </p>
        <RouterLink class="primary-button form-submit" :to="{ name: 'profile-login', query: { passwordUpdated: '1' } }">
          Masuk
        </RouterLink>
      </template>
      <form v-else class="auth-form" @submit.prevent="submitNewPassword">
        <label class="form-field">
          <span>Password baru</span>
          <input
            v-model="password"
            type="password"
            minlength="8"
            autocomplete="new-password"
            required
          >
        </label>
        <label class="form-field">
          <span>Konfirmasi password baru</span>
          <input
            v-model="confirmPassword"
            type="password"
            minlength="8"
            autocomplete="new-password"
            required
          >
        </label>
        <p v-if="errorMessage" class="form-error" role="alert">
          {{ errorMessage }}
        </p>
        <button class="primary-button form-submit" type="submit" :disabled="submitting || linkInvalid">
          {{ submitting ? 'Menyimpan...' : 'Simpan password baru' }}
        </button>
      </form>
    </section>
  </main>
</template>

<style scoped>
.auth-page {
  width: min(100% - 2rem, 34rem);
  margin: 0 auto;
  padding-block: 2rem 4rem;
}

.auth-card {
  padding: 1.5rem;
  border: 1px solid #e7e9f8;
  border-radius: 1.5rem;
  background: white;
  box-shadow: 0 0.8rem 2rem rgb(51 57 112 / 8%);
}

.auth-form {
  display: grid;
  gap: 1rem;
  margin-top: 1.4rem;
}

.form-field {
  display: grid;
  gap: 0.45rem;
  color: #292a50;
  font-size: 0.92rem;
  font-weight: 750;
}

.form-field input {
  width: 100%;
  min-height: 3rem;
  padding: 0.7rem 0.8rem;
  border: 1px solid #dfe1f2;
  border-radius: 0.75rem;
  color: #292a50;
  font: inherit;
}

.form-field input:focus {
  border-color: #625bd2;
  outline: 3px solid rgb(98 91 210 / 16%);
}

.form-submit {
  width: 100%;
}

.form-submit:disabled {
  cursor: wait;
  opacity: 0.7;
}

.form-error,
.form-success {
  margin: 1rem 0 0;
  font-size: 0.9rem;
  line-height: 1.5;
}

.form-error {
  color: #a32637;
}

.form-error a {
  color: #514bb9;
  font-weight: 750;
}

.form-success {
  margin-bottom: 1rem;
  color: #256d46;
}

@media (min-width: 40rem) {
  .auth-card {
    padding: 2rem;
  }
}
</style>
