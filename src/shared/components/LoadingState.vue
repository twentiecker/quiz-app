<script setup>
defineProps({
  title: {
    type: String,
    default: 'Sedang menyiapkan kuis...',
  },
  description: {
    type: String,
    default: 'Sebentar ya, kami sedang mengambil data untukmu.',
  },
})
</script>

<template>
  <section class="state-card" role="status" aria-live="polite">
    <span class="loading-sparkle" aria-hidden="true">
      <svg viewBox="0 0 32 32" width="28" height="28" fill="none">
        <path d="m16 3 2.6 8.4L27 14l-8.4 2.6L16 25l-2.6-8.4L5 14l8.4-2.6L16 3Z" fill="currentColor" />
        <circle cx="25" cy="25" r="3" fill="#F5BD35" />
      </svg>
    </span>
    <h2 class="state-title">{{ title }}</h2>
    <p class="state-description">{{ description }}</p>
  </section>
</template>
