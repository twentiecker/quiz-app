# Tentang proyek
Aplikasi quiz yang interaktif, menyenangkan, dan berguna untuk belajar.
Ketentuan fitur ada di docs/PRD.md. Ikuti dokumen itu.

# Stack dan versi (jangan diubah)
Vue 3.5.48 (<script setup>, JavaScript), Vite 8.4.6, vue-router 5.7.7,
Tailwind CSS 4.3.5 lewat @tailwindcss/vite (tanpa tailwind.config.js),
@supabase/supabase-js 2.121.0.

# Arsitektur: vertical slice
- Satu fitur = satu folder di src/modules/<nama>/ berisi pages,
  components, services, dan routes.js.
- Modul tidak boleh import dari modul lain.
- Kode bersama ada di src/shared/.
- Router memuat routes.js tiap modul secara otomatis.
- Perubahan database: file baru di supabase/migrations/, jangan edit yang lama.

# Aturan kerja
Sebelum menulis kode:
- Jelaskan rencana dan daftar file yang akan diubah, lalu tunggu persetujuan.
Sesudah menulis kode:
- Jalankan npm run build, laporkan hasil dan file yang berubah.

# Larangan
- Jangan membuat fitur atau kode di luar yang diminta dan PRD.
- Jangan mengarang. Kalau tidak tahu atau tidak yakin, tanya.
- Saran penting: sampaikan dulu, jangan dikerjakan tanpa persetujuan.
- Jangan ubah src/shared/, package.json, atau modul lain tanpa izin.
- Jangan pakai secret key atau commit file .env.