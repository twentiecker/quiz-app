<script setup>
import { ref } from 'vue'
import { RouterLink, useRouter } from 'vue-router'
import { refreshAuthState } from '../../../shared/auth'
import { registerAccount } from '../services/profileService'

const router = useRouter()
const nickname = ref('')
const email = ref('')
const confirmEmail = ref('')
const password = ref('')
const showPassword = ref(false)
const submitting = ref(false)
const errorMessage = ref('')

async function submitRegistration() {
  errorMessage.value = ''
  const cleanNickname = nickname.value.trim()
  const cleanEmail = email.value.trim().toLowerCase()
  const cleanConfirmation = confirmEmail.value.trim().toLowerCase()

  if (!cleanNickname || cleanNickname.length > 20) {
    errorMessage.value = 'Nama panggilan wajib diisi dan maksimal 20 karakter.'
    return
  }
  if (cleanEmail !== cleanConfirmation) {
    errorMessage.value = 'Email dan konfirmasi email harus sama.'
    return
  }
  if (password.value.length < 8) {
    errorMessage.value = 'Password minimal 8 karakter.'
    return
  }

  submitting.value = true
  try {
    await registerAccount({
      nickname: cleanNickname,
      email: cleanEmail,
      password: password.value,
    })
    await refreshAuthState()
    await router.replace('/')
  } catch (error) {
    console.error('Gagal mendaftarkan akun:', error)
    errorMessage.value = error.message || 'Pendaftaran belum berhasil. Coba lagi.'
  } finally {
    submitting.value = false
  }
}
</script>

<template>
  <main class="auth-page">
    <section class="auth-card" aria-labelledby="register-title">
      <p class="eyebrow">Buat akun</p>
      <h1 id="register-title" class="page-title">Daftar</h1>
      <p class="auth-intro">Simpan profil belajarmu dan lanjutkan latihan kapan saja.</p>

      <form class="auth-form" @submit.prevent="submitRegistration">
        <label class="form-field">
          <span>Nama panggilan</span>
          <input
            v-model="nickname"
            type="text"
            maxlength="20"
            autocomplete="nickname"
            required
          >
          <small>Gunakan nama panggilan, jangan nama lengkap. Maksimal 20 karakter.</small>
        </label>

        <label class="form-field">
          <span>Email</span>
          <input v-model="email" type="email" autocomplete="email" required>
        </label>

        <label class="form-field">
          <span>Konfirmasi email</span>
          <input v-model="confirmEmail" type="email" autocomplete="email" required>
        </label>

        <label class="form-field">
          <span>Password</span>
          <input
            v-model="password"
            :type="showPassword ? 'text' : 'password'"
            minlength="8"
            autocomplete="new-password"
            required
          >
        </label>
        <label class="password-toggle">
          <input v-model="showPassword" type="checkbox">
          Lihat password
        </label>

        <p v-if="errorMessage" class="form-error" role="alert">
          {{ errorMessage }}
        </p>
        <button class="primary-button form-submit" type="submit" :disabled="submitting">
          {{ submitting ? 'Mendaftarkan...' : 'Daftar' }}
        </button>
      </form>

      <p class="auth-switch">
        Sudah punya akun?
        <RouterLink :to="{ name: 'profile-login' }">Masuk</RouterLink>
      </p>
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

.auth-intro {
  margin: 0.7rem 0 0;
  color: #686d89;
  line-height: 1.6;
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

.form-field small {
  color: #686d89;
  font-size: 0.82rem;
  font-weight: 500;
  line-height: 1.5;
}

.password-toggle {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  color: #555a78;
  font-size: 0.9rem;
}

.form-submit {
  width: 100%;
}

.form-submit:disabled {
  cursor: wait;
  opacity: 0.7;
}

.form-error {
  margin: 0;
  color: #a32637;
  font-size: 0.9rem;
  line-height: 1.5;
}

.auth-switch {
  margin: 1.2rem 0 0;
  color: #686d89;
  text-align: center;
}

.auth-switch a {
  color: #514bb9;
  font-weight: 800;
}

@media (min-width: 40rem) {
  .auth-card {
    padding: 2rem;
  }
}
</style>
