<script setup>
defineProps({
  title: {
    type: String,
    default: 'Belum ada data',
  },
  description: {
    type: String,
    default: 'Belum ada yang bisa ditampilkan. Coba cek lagi nanti, ya!',
  },
})
</script>

<template>
  <section class="state-card">
    <svg class="state-illustration" viewBox="0 0 128 112" fill="none" aria-hidden="true">
      <path d="M22 89h84" stroke="#D8D7F3" stroke-width="5" stroke-linecap="round" />
      <rect x="28" y="21" width="66" height="66" rx="14" fill="#EEEFFF" />
      <rect x="37" y="31" width="48" height="48" rx="9" fill="white" />
      <path d="M48 45h26M48 54h20M48 63h13" stroke="#7771D9" stroke-width="4" stroke-linecap="round" />
      <circle cx="96" cy="29" r="12" fill="#FFD76A" />
      <path d="m92 29 3 3 6-7" stroke="#705600" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" />
      <path d="m20 38 3-5m-8 12 6-1" stroke="#8A83EE" stroke-width="3" stroke-linecap="round" />
    </svg>
    <h2 class="state-title">{{ title }}</h2>
    <p class="state-description">{{ description }}</p>
  </section>
</template>
