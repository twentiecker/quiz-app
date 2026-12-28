---
name: tambah-paket-soal
description: Membuat paket soal pilihan ganda baru berupa file seed SQL. Pakai saat diminta menambah soal atau paket quiz.
---

# Tambah paket soal

## Tanyakan dulu jika belum disebut
Mata pelajaran, kelas (wajib dipilih dari daftar), level (dasar/menengah/mahir), topik.
Jika kelas yang diminta belum ada di daftar, minta admin menambahkannya dulu.

## Syarat soal
- Minimal 20 soal per paket.
- Tiap soal 4 opsi berbeda, tepat 1 benar.
- Jawaban benar disebar rata di sort_order 1-4.
- Bahasa Indonesia, sesuai usia, kelas, dan level.
- Pembahasan singkat, jelas, dan sederhana.
- Jangan mengarang fakta. Kalau ragu, tandai untuk dicek admin.
- Kelas paket wajib berasal dari `public.classes`.

## Hasil
- Satu file baru: supabase/seeds/<mapel>-<topik>-<level>.sql
- Ikuti struktur di supabase/migrations/ dan contoh supabase/seed.sql.
- Level ditulis di nama paket.
- `class_id` paket wajib diisi dengan UUID literal dari `public.classes`; jangan mencari ID berdasarkan label dalam seed.
- Pertahankan `grade_level` untuk kompatibilitas: isi angka teks untuk Kelas 1-12, atau `NULL` untuk kelas lainnya.
- Pakai ID baru, jangan menimpa data lama. Kalau mapel sudah ada, pakai yang ada.
- Tulis data dengan INSERT ... VALUES berisi nilai langsung (pola supabase/seed.sql).
- Soal, opsi, dan kunci pakai ON CONFLICT ... DO UPDATE.
- Saat merevisi, jangan menukar sort_order antar opsi. Tukar teksnya, lalu sesuaikan kunci.

## Sebelum selesai
- Hitung ulang semua kunci.
- Laporkan jumlah soal dan sebaran posisi jawaban.
- Tampilkan tabel: nomor, pertanyaan, dan TEKS jawaban benar (bukan ID).
- Ingatkan admin menjalankan: node scripts/cek-seed.js <file seed>

## Larangan
Jangan ubah file lain dan jangan jalankan apa pun ke database.