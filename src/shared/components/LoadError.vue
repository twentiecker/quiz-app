<script setup>
defineProps({
  title: {
    type: String,
    default: 'Yah, belum berhasil dimuat',
  },
  description: {
    type: String,
    default: 'Koneksi sedang kurang bersahabat. Coba lagi, ya!',
  },
})

defineEmits(['retry'])
</script>

<template>
  <section class="state-card" role="alert">
    <svg class="state-illustration" viewBox="0 0 128 112" fill="none" aria-hidden="true">
      <path d="M22 89h84" stroke="#D8D7F3" stroke-width="5" stroke-linecap="round" />
      <path d="M40 77V50a24 24 0 0 1 48 0v27" fill="#EEEFFF" />
      <path d="M40 77V50a24 24 0 0 1 48 0v27" stroke="#7771D9" stroke-width="5" stroke-linecap="round" />
      <rect x="31" y="68" width="66" height="25" rx="12.5" fill="#FFD76A" />
      <circle cx="53" cy="80" r="2.5" fill="#514BB9" />
      <circle cx="75" cy="80" r="2.5" fill="#514BB9" />
      <path d="M57 87c4-4 10-4 14 0" stroke="#514BB9" stroke-width="2.5" stroke-linecap="round" />
      <path d="m99 28 3-5m4 14 5-2" stroke="#8A83EE" stroke-width="3" stroke-linecap="round" />
    </svg>
    <h2 class="state-title">{{ title }}</h2>
    <p class="state-description">{{ description }}</p>
    <button class="primary-button" type="button" @click="$emit('retry')">
      <svg viewBox="0 0 20 20" width="18" height="18" fill="none" aria-hidden="true">
        <path d="M16 8a6 6 0 0 0-10-3L4 7m0-4v4h4m-4 5a6 6 0 0 0 10 3l2-2m0 4v-4h-4" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" />
      </svg>
      Coba lagi
    </button>
  </section>
</template>
