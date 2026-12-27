<script setup>
import { ref } from 'vue'
import { RouterLink } from 'vue-router'
import { requestPasswordReset } from '../services/profileService'

const email = ref('')
const submitting = ref(false)
const errorMessage = ref('')
const sent = ref(false)

async function submitRequest() {
  errorMessage.value = ''
  sent.value = false
  submitting.value = true

  try {
    await requestPasswordReset(email.value.trim().toLowerCase())
    sent.value = true
  } catch (error) {
    console.error('Gagal mengirim tautan reset password:', error)
    errorMessage.value = error.message || 'Tautan reset belum berhasil dikirim. Coba lagi.'
  } finally {
    submitting.value = false
  }
}
</script>

<template>
  <main class="auth-page">
    <section class="auth-card" aria-labelledby="forgot-title">
      <p class="eyebrow">Pemulihan akun</p>
      <h1 id="forgot-title" class="page-title">Lupa password?</h1>
      <p class="auth-intro">
        Masukkan email akunmu. Kami akan mengirim tautan untuk membuat password baru.
      </p>

      <form class="auth-form" @submit.prevent="submitRequest">
        <label class="form-field">
          <span>Email</span>
          <input v-model="email" type="email" autocomplete="email" required>
        </label>
        <p v-if="errorMessage" class="form-error" role="alert">
          {{ errorMessage }}
        </p>
        <p v-if="sent" class="form-success" role="status">
          Jika email terdaftar, tautan reset password telah dikirim.
        </p>
        <button class="primary-button form-submit" type="submit" :disabled="submitting">
          {{ submitting ? 'Mengirim...' : 'Kirim tautan' }}
        </button>
      </form>

      <RouterLink class="back-link" :to="{ name: 'profile-login' }">
        Kembali ke Masuk
      </RouterLink>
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

.form-submit {
  width: 100%;
}

.form-submit:disabled {
  cursor: wait;
  opacity: 0.7;
}

.form-error,
.form-success {
  margin: 0;
  font-size: 0.9rem;
  line-height: 1.5;
}

.form-error {
  color: #a32637;
}

.form-success {
  color: #256d46;
}

.back-link {
  width: 100%;
  margin-top: 1rem;
}

@media (min-width: 40rem) {
  .auth-card {
    padding: 2rem;
  }
}
</style>
