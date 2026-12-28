<template>
  <section class="hero">
    <div
      class="hero-copy"
      :class="{ 'hero-copy--authenticated': authState.user }"
    >
      <p class="hero-kicker">
        <template v-if="authState.user">
          Halo, {{ authState.profile?.nickname || 'Teman' }}!
        </template>
        <template v-else>
          <svg viewBox="0 0 20 20" width="18" height="18" fill="none" aria-hidden="true">
            <path d="m10 2 1.6 5.2L17 9l-5.4 1.8L10 16l-1.6-5.2L3 9l5.4-1.8L10 2Z" fill="#FFD76A" />
          </svg>
          Belajar bisa seseru ini!
        </template>
      </p>
      <h1 class="hero-title">Siap tambah pintar hari ini?</h1>
      <p class="hero-description">
        Pilih mata pelajaran favoritmu, lalu mulai latihan dengan cara yang menyenangkan.
        Kamu pasti bisa!
      </p>
      <AccountMenu v-if="!authState.user" />
      <RouterLink
        v-if="authState.user && authState.profile && !authState.error"
        class="leaderboard-status-pill"
        :to="{ name: 'profile-home' }"
      >
        <span aria-hidden="true">🏆</span>
        <span>
          {{ authState.profile.leaderboard_opt_in ? 'Ikut leaderboard' : 'Belum ikut leaderboard' }}
        </span>
        <span aria-hidden="true">›</span>
      </RouterLink>
    </div>
    <AccountMenu
      v-if="authState.user"
      class="account-menu--banner"
    />
    <svg class="hero-art" viewBox="0 0 240 210" fill="none" role="img" aria-label="Ilustrasi buku dan bintang">
      <ellipse cx="120" cy="184" rx="82" ry="12" fill="#4945B5" opacity=".22" />
      <path d="M38 52c0-7 6-12 13-12h63c12 0 22 10 22 22v97c0-10-8-18-18-18H52c-8 0-14 6-14 14V52Z" fill="#FFF9E8" />
      <path d="M202 52c0-7-6-12-13-12h-63c-12 0-22 10-22 22v97c0-10 8-18 18-18h66c8 0 14 6 14 14V52Z" fill="#F4F2FF" />
      <path d="M120 62v99" stroke="#D6D1FF" stroke-width="5" stroke-linecap="round" />
      <path d="M57 72h47M57 87h39M57 102h45M145 72h38M145 87h42M145 102h32" stroke="#AAA5E8" stroke-width="5" stroke-linecap="round" />
      <path d="m181 21 5 12 13 1-10 8 3 13-11-7-11 7 3-13-10-8 13-1 5-12Z" fill="#FFD76A" />
      <circle cx="45" cy="29" r="8" fill="#FFD76A" />
      <path d="m205 119 4 8 9 1-7 6 2 9-8-5-8 5 2-9-7-6 9-1 4-8Z" fill="#BFB9FF" />
      <path d="M89 169c6 7 14 11 23 11h20" stroke="#FFD76A" stroke-width="5" stroke-linecap="round" />
      <circle cx="138" cy="180" r="5" fill="#FFD76A" />
    </svg>
  </section>
</template>

<script setup>
import { RouterLink } from 'vue-router'
import { authState } from '../../../shared/auth'
import AccountMenu from '../../../shared/components/AccountMenu.vue'
</script>

<style scoped>
.hero-copy--authenticated {
  padding-top: 2.5rem;
}

.leaderboard-status-pill {
  display: inline-flex;
  max-width: 100%;
  align-items: center;
  flex-wrap: wrap;
  gap: 0.4rem;
  width: fit-content;
  margin-top: 0.8rem;
  padding: 0.55rem 0.8rem;
  border: 1px solid rgb(255 255 255 / 55%);
  border-radius: 999px;
  background: rgb(255 255 255 / 14%);
  color: #fff;
  font-size: 0.84rem;
  font-weight: 850;
  line-height: 1.3;
}

.leaderboard-status-pill span:first-child,
.leaderboard-status-pill span:last-child {
  flex: 0 0 auto;
}

@media (min-width: 40rem) {
  .hero-copy--authenticated {
    padding-top: 0;
  }
}
</style>
