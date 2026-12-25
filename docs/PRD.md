# PRD Aplikasi Quiz

## Tujuan
1. Latihan soal jadi lebih interaktif.
2. Bisa latihan di mana saja lewat HP (perlu internet).
3. Paperless.

## Pengguna
- Peserta: semua umur, mengerjakan soal.
- Admin: satu-satunya yang menambah dan mengubah bank soal.

## Fitur MVP
1. Soal dikelompokkan per mata pelajaran dan paket; kelas/jenjang opsional.
2. Satu sesi berisi 10 soal yang diambil acak dari bank soal paket.
3. Pilihan ganda 4 opsi, posisi jawaban diacak tiap sesi.
4. Skor dan pembahasan tampil setelah selesai.
5. Tampilan nyaman di HP.
6. Tanpa login. Admin mengisi soal lewat dashboard Supabase.

## Tahap 2
1. Login dan profil (nama panggilan + avatar).
2. Riwayat latihan.
3. Leaderboard per kelas dan per mata pelajaran, dari skor terbaik per paket.
4. Halaman admin dan import CSV.

## Yang TIDAK dibuat dulu
Personalisasi, mode offline, soal audio/gambar, esai, pembayaran.

## Aturan penting
- Kunci jawaban tidak dikirim ke browser sebelum dijawab; penilaian di database.
- Tidak menampilkan nama lengkap, sekolah, atau foto peserta.

## Kriteria selesai MVP
- [ ] Di HP, bisa pilih paket, mengerjakan 10 soal, lihat skor dan pembahasan.
- [ ] Saat diulang, soal dan posisi jawaban benar bisa berubah.
- [ ] Menambah paket soal tidak perlu mengubah kode.