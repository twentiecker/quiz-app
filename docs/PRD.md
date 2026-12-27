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
6. Latihan tidak wajib login. Admin mengisi soal lewat dashboard Supabase.

## Tahap 2
1. Login opsional (email + password) dan "Lupa password" lewat email.
   Saat daftar: nama panggilan, email (diketik dua kali), password.
   Profil: avatar emoji, nama panggilan, kelas (opsional), email (hanya tampil).
   Tidak menyimpan nama lengkap dan sekolah. Profil hanya bisa diakses pemiliknya.
   Login hanya diperlukan untuk riwayat dan leaderboard. Anak yang belum punya
   email dibantu orang tua.
2. Riwayat latihan.
3. Leaderboard per kelas dan per mata pelajaran, dari skor terbaik per paket.
4. Halaman admin dan import CSV.
5. Paket dikelompokkan per bab (mapel > bab > paket), dengan filter di daftar paket.

### Riwayat latihan (5c)
- Hanya untuk user yang login. Tanpa login tetap bisa latihan, tapi tidak disimpan.
- Skor dicatat oleh database saat penilaian, bukan dikirim dari browser.
- Daftar: tanggal, paket, jumlah benar, skor (terbaru di atas).
- Detail: teks soal, jawaban user, jawaban benar, pembahasan (salinan saat latihan).
- Riwayat hanya bisa dilihat pemiliknya, tidak bisa diubah dari browser.

## Yang TIDAK dibuat dulu
Personalisasi, mode offline, soal audio/gambar, esai, pembayaran.

## Aturan penting
- Kunci jawaban tidak dikirim ke browser sebelum dijawab; penilaian di database.
- Tidak menampilkan nama lengkap, sekolah, atau foto peserta.

## Kriteria selesai MVP
- [ ] Di HP, bisa pilih paket, mengerjakan 10 soal, lihat skor dan pembahasan.
- [ ] Saat diulang, soal dan posisi jawaban benar bisa berubah.
- [ ] Menambah paket soal tidak perlu mengubah kode.