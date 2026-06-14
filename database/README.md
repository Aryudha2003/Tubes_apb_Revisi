# Database MySQL Tubes APB

File utama:

```bash
database/tubes_apb_mysql.sql
```

Cara import lewat MySQL CLI:

```bash
mysql -u root -p < database/tubes_apb_mysql.sql
```

Cara import lewat phpMyAdmin:

1. Buka phpMyAdmin.
2. Pilih menu Import.
3. Pilih file `database/tubes_apb_mysql.sql`.
4. Klik Go/Jalankan.

Database yang dibuat bernama `tubes_apb`.

## Tabel

- `users`: data akun mahasiswa.
- `rooms`: data ruangan seperti di `RoomData`.
- `facilities`: master fasilitas ruangan.
- `room_facilities`: relasi ruangan dan fasilitas.
- `room_schedules`: jadwal tersedia setiap ruangan.
- `loan_requests`: data pengajuan peminjaman ruangan.
- `notifications`: notifikasi status peminjaman.

## Catatan Integrasi Flutter

Aplikasi Flutter saat ini masih memakai data lokal dari `AppState` dan `RoomData`.
Untuk memakai MySQL di aplikasi mobile, sebaiknya Flutter memanggil backend/API
seperti PHP, Laravel, Node.js, atau Express. Jangan hubungkan Flutter langsung ke
MySQL karena credential database bisa terbaca dari aplikasi.

Alur endpoint yang disarankan:

- `POST /login`: validasi `users.username` dan `users.password_hash`.
- `GET /rooms`: ambil data dari `rooms`.
- `GET /rooms/{id}/schedules`: ambil data dari `room_schedules`.
- `POST /loans`: simpan pengajuan ke `loan_requests`.
- `GET /loans?user_id=...`: ambil riwayat dari `loan_requests`.
- `GET /notifications?user_id=...`: ambil notifikasi dari `notifications`.

