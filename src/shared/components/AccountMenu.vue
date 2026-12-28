<script setup>
import { onBeforeUnmount, onMounted, ref } from 'vue'
import { RouterLink } from 'vue-router'
import { authState, initializeAuthState, signOut } from '../auth'

const menuOpen = ref(false)
const signOutError = ref('')
const menuElement = ref(null)

function closeOnOutsideClick(event) {
  if (menuElement.value && !menuElement.value.contains(event.target)) {
    menuOpen.value = false
  }
}

function closeOnEscape(event) {
  if (event.key === 'Escape') {
    menuOpen.value = false
  }
}

async function handleSignOut() {
  signOutError.value = ''

  try {
    await signOut()
    menuOpen.value = false
  } catch (error) {
    console.error('Gagal keluar dari akun:', error)
    signOutError.value = 'Belum berhasil keluar. Coba lagi.'
  }
}

onMounted(() => {
  initializeAuthState().catch((error) => {
    console.error('Gagal memuat status login:', error)
  })
  document.addEventListener('click', closeOnOutsideClick)
  document.addEventListener('keydown', closeOnEscape)
})

onBeforeUnmount(() => {
  document.removeEventListener('click', closeOnOutsideClick)
  document.removeEventListener('keydown', closeOnEscape)
})
</script>

<template>
  <div ref="menuElement" class="account-menu">
    <div v-if="authState.loading" class="account-loading" aria-live="polite">
      Memeriksa akun...
    </div>
    <p v-else-if="authState.error && !authState.user" class="account-error" role="alert">
      Status akun belum berhasil dimuat.
    </p>
    <template v-else-if="authState.user">
      <p v-if="authState.error" class="account-profile-error" role="alert">
        Profil akun belum berhasil dimuat.
      </p>
      <div class="account-avatar-wrap">
        <button
          class="account-avatar"
          type="button"
          aria-label="Buka menu akun"
          :aria-expanded="menuOpen"
          @click="menuOpen = !menuOpen"
        >
          {{ authState.profile?.avatar || '🐼' }}
        </button>
        <div v-if="menuOpen" class="account-dropdown">
          <RouterLink
            class="account-dropdown-link"
            :to="{ name: 'profile-home' }"
            @click="menuOpen = false"
          >
            Profil
          </RouterLink>
          <RouterLink
            class="account-dropdown-link"
            :to="{ name: 'history-list' }"
            @click="menuOpen = false"
          >
            Riwayat
          </RouterLink>
          <RouterLink
            class="account-dropdown-link"
            :to="{ name: 'leaderboard-home' }"
            @click="menuOpen = false"
          >
            Leaderboard
          </RouterLink>
          <button
            class="account-dropdown-link account-sign-out"
            type="button"
            @click="handleSignOut"
          >
            Keluar
          </button>
          <p v-if="signOutError" class="account-error" role="alert">
            {{ signOutError }}
          </p>
        </div>
      </div>
    </template>
    <div v-else class="account-actions">
      <RouterLink class="account-button account-button--quiet" :to="{ name: 'profile-login' }">
        Masuk
      </RouterLink>
      <RouterLink class="account-button" :to="{ name: 'profile-register' }">
        Daftar
      </RouterLink>
    </div>
  </div>
</template>

<style scoped>
.account-actions {
  display: flex;
  flex-wrap: wrap;
  gap: 0.65rem;
  margin-top: 1rem;
}

.account-button {
  display: inline-flex;
  min-height: 2.8rem;
  align-items: center;
  justify-content: center;
  padding: 0.65rem 1rem;
  border: 1px solid rgb(255 255 255 / 55%);
  border-radius: 0.9rem;
  background: white;
  color: #514bb9;
  font-weight: 800;
}

.account-button--quiet {
  background: rgb(255 255 255 / 12%);
  color: white;
}

.account-loading {
  min-height: 2rem;
  margin-top: 1rem;
  color: rgb(255 255 255 / 90%);
  font-size: 0.9rem;
}

.account-avatar-wrap {
  position: absolute;
  z-index: 3;
  top: 0.85rem;
  right: 0.85rem;
}

.account-menu--banner {
  position: absolute;
  z-index: 3;
  top: 0.85rem;
  right: 0.85rem;
}

.account-menu--banner .account-avatar-wrap {
  position: relative;
  top: auto;
  right: auto;
}

.account-avatar {
  display: grid;
  width: 3rem;
  height: 3rem;
  place-items: center;
  border: 2px solid white;
  border-radius: 50%;
  background: #fff3c8;
  cursor: pointer;
  font-size: 1.45rem;
  box-shadow: 0 0.3rem 1rem rgb(35 33 92 / 20%);
}

.account-dropdown {
  position: absolute;
  top: calc(100% + 0.55rem);
  right: 0;
  display: grid;
  min-width: 9rem;
  gap: 0.25rem;
  padding: 0.45rem;
  border: 1px solid #e7e9f8;
  border-radius: 0.9rem;
  background: white;
  box-shadow: 0 0.7rem 1.8rem rgb(35 33 92 / 18%);
}

.account-dropdown-link {
  display: block;
  width: 100%;
  padding: 0.65rem 0.75rem;
  border: 0;
  border-radius: 0.6rem;
  background: transparent;
  color: #292a50;
  cursor: pointer;
  font: inherit;
  font-weight: 750;
  text-align: left;
}

.account-dropdown-link:hover {
  background: #f0efff;
}

.account-error {
  margin: 0;
  padding: 0.35rem 0.65rem;
  color: #a32637;
  font-size: 0.82rem;
}

.account-profile-error {
  margin: 0.4rem 0 0;
  color: #fff3bb;
  font-size: 0.82rem;
}
</style>
