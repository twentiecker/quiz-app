# PRD Aplikasi Quiz

## Tujuan
1. Latihan soal jadi lebih interaktif.
2. Bisa latihan di mana saja lewat HP (perlu internet).
3. Paperless.

## Pengguna
- Peserta: semua umur, mengerjakan soal.
- Admin: satu-satunya yang menambah dan mengubah bank soal.

## Fitur MVP
1. Soal dikelompokkan per mata pelajaran dan paket; setiap paket punya kelas/jenjang.
2. Satu sesi berisi 10 soal yang diambil acak dari bank soal paket.
3. Pilihan ganda 4 opsi, posisi jawaban diacak tiap sesi.
4. Skor dan pembahasan tampil setelah selesai.
5. Tampilan nyaman di HP.
6. Latihan tidak wajib login. Admin mengisi soal lewat dashboard Supabase.

## Tahap 2
1. Login opsional (email + password) dan "Lupa password" lewat email.
   Saat daftar: nama panggilan, email (diketik dua kali), password.
   Profil: avatar emoji, nama panggilan, kelas (opsional), email (hanya tampil).
   Tidak menyimpan nama lengkap dan sekolah. Profil hanya bisa diakses pemiliknya,
   kecuali nama panggilan, avatar, dan kelas yang tampil di leaderboard kalau
   pemiliknya memilih ikut.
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

### Penilaian berbasis sesi dan leaderboard (5d)

Sesi latihan
- 10 soal dipilih acak oleh database saat latihan dimulai, lalu dicatat.
- Satu sesi hanya bisa dinilai sekali, dan semua soal harus dijawab.
- Latihan tanpa login tetap bisa.

Leaderboard
- Ikut serta atas pilihan sendiri di halaman profil, default mati, bisa diubah.
- Poin = jumlah skor terbaik tiap paket dalam satu mata pelajaran.
- Filter: mata pelajaran dan kelas paket. Semua boleh mencoba kelas mana pun.
- Yang tampil: nama panggilan, avatar, kelas profil (jika diisi), dan poin.
- Hanya skor dari sesi yang tercatat yang dihitung.
- Hanya bisa dilihat user yang login. Tampilkan 10 teratas dan posisiku sendiri.
- Kalau posisiku di luar 10 besar, tampilkan di baris paling bawah.
- Poin sama: yang lebih dulu mencapainya berada di atas.
- Dibuka lewat menu di dropdown avatar. Yang belum ikut tetap bisa melihat.
- Banner setelah login menampilkan status ikut, klik menuju halaman profil.

Data
- Daftar kelas disimpan di tabel tersendiri dan diisi admin
  (Kelas 1-12, Umum, S1, S2, S3, Magang, Karyawan, Profesi, dan seterusnya).
- Paket wajib punya kelas dari daftar itu.
- Kelas di profil opsional, dipilih dari daftar yang sama.

## Yang TIDAK dibuat dulu
Personalisasi, mode offline, soal audio/gambar, esai, pembayaran.

## Aturan penting
- Kunci jawaban tidak dikirim ke browser sebelum dijawab; penilaian di database.
- Tidak menampilkan nama lengkap, sekolah, atau foto peserta.

## Kriteria selesai MVP
- [ ] Di HP, bisa pilih paket, mengerjakan 10 soal, lihat skor dan pembahasan.
- [ ] Saat diulang, soal dan posisi jawaban benar bisa berubah.
- [ ] Menambah paket soal tidak perlu mengubah kode.