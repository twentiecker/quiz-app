<script setup>
import { ref } from 'vue'
import { RouterLink, useRoute, useRouter } from 'vue-router'
import { refreshAuthState } from '../../../shared/auth'
import { loginAccount } from '../services/profileService'

const route = useRoute()
const router = useRouter()
const email = ref('')
const password = ref('')
const submitting = ref(false)
const errorMessage = ref('')

function getRedirectPath() {
  const redirect = route.query.redirect
  return typeof redirect === 'string' && redirect.startsWith('/') && !redirect.startsWith('//')
    ? redirect
    : '/'
}

async function submitLogin() {
  errorMessage.value = ''
  submitting.value = true

  try {
    await loginAccount({
      email: email.value.trim().toLowerCase(),
      password: password.value,
    })
    await refreshAuthState()
    await router.replace(getRedirectPath())
  } catch (error) {
    console.error('Gagal masuk:', error)
    errorMessage.value = error.message || 'Belum berhasil masuk. Coba lagi.'
  } finally {
    submitting.value = false
  }
}
</script>

<template>
  <main class="auth-page">
    <section class="auth-card" aria-labelledby="login-title">
      <p class="eyebrow">Selamat datang kembali</p>
      <h1 id="login-title" class="page-title">Masuk</h1>

      <p v-if="route.query.authCheckFailed" class="form-error" role="alert">
        Status login belum dapat diperiksa. Coba masuk kembali.
      </p>
      <p v-if="route.query.passwordUpdated" class="form-success" role="status">
        Password berhasil diperbarui. Silakan masuk dengan password baru.
      </p>

      <form class="auth-form" @submit.prevent="submitLogin">
        <label class="form-field">
          <span>Email</span>
          <input v-model="email" type="email" autocomplete="email" required>
        </label>
        <label class="form-field">
          <span>Password</span>
          <input v-model="password" type="password" autocomplete="current-password" required>
        </label>

        <p v-if="errorMessage" class="form-error" role="alert">
          {{ errorMessage }}
        </p>
        <button class="primary-button form-submit" type="submit" :disabled="submitting">
          {{ submitting ? 'Memeriksa...' : 'Masuk' }}
        </button>
      </form>

      <RouterLink class="forgot-link" :to="{ name: 'profile-forgot-password' }">
        Lupa password?
      </RouterLink>
      <p class="auth-switch">
        Belum punya akun?
        <RouterLink :to="{ name: 'profile-register' }">Daftar</RouterLink>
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
  margin-top: 1rem;
  color: #256d46;
}

.forgot-link {
  display: block;
  margin-top: 1rem;
  color: #514bb9;
  font-weight: 750;
  text-align: center;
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
