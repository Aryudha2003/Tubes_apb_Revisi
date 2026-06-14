CREATE DATABASE IF NOT EXISTS tubes_apb
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE tubes_apb;

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS notifications;
DROP TABLE IF EXISTS loan_requests;
DROP TABLE IF EXISTS room_schedules;
DROP TABLE IF EXISTS room_facilities;
DROP TABLE IF EXISTS facilities;
DROP TABLE IF EXISTS rooms;
DROP TABLE IF EXISTS users;

SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE users (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(120) NOT NULL,
  username VARCHAR(60) NOT NULL UNIQUE,
  email VARCHAR(160) NOT NULL UNIQUE,
  nim VARCHAR(30) NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  verification_status ENUM('Belum Terverifikasi', 'Terverifikasi') NOT NULL DEFAULT 'Belum Terverifikasi',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE rooms (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL UNIQUE,
  capacity INT NOT NULL,
  status ENUM('Tersedia', 'Cleaning', 'Terpakai') NOT NULL DEFAULT 'Tersedia',
  time_note VARCHAR(160) NOT NULL DEFAULT 'Menyesuaikan jadwal akademik',
  location VARCHAR(160) NOT NULL,
  image_url TEXT NOT NULL,
  description TEXT NOT NULL,
  sort_order INT NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT chk_rooms_capacity_positive CHECK (capacity > 0)
) ENGINE=InnoDB;

CREATE TABLE facilities (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE room_facilities (
  room_id BIGINT UNSIGNED NOT NULL,
  facility_id BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (room_id, facility_id),
  CONSTRAINT fk_room_facilities_room
    FOREIGN KEY (room_id) REFERENCES rooms(id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_room_facilities_facility
    FOREIGN KEY (facility_id) REFERENCES facilities(id)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE room_schedules (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  room_id BIGINT UNSIGNED NOT NULL,
  day_name ENUM('Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu') NOT NULL,
  start_time TIME NOT NULL,
  end_time TIME NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_room_schedules_room
    FOREIGN KEY (room_id) REFERENCES rooms(id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT chk_room_schedules_time CHECK (start_time < end_time),
  INDEX idx_room_schedules_room_day (room_id, day_name)
) ENGINE=InnoDB;

CREATE TABLE loan_requests (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  code VARCHAR(30) NOT NULL UNIQUE,
  user_id BIGINT UNSIGNED NOT NULL,
  room_id BIGINT UNSIGNED NOT NULL,
  borrow_date DATE NOT NULL,
  start_time TIME NOT NULL,
  end_time TIME NOT NULL,
  participant_count INT NOT NULL,
  purpose TEXT NOT NULL,
  note TEXT NULL,
  student_card_file VARCHAR(255) NOT NULL,
  status ENUM('Menunggu', 'Dikonfirmasi', 'Selesai', 'Ditolak', 'Dibatalkan') NOT NULL DEFAULT 'Menunggu',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_loan_requests_user
    FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_loan_requests_room
    FOREIGN KEY (room_id) REFERENCES rooms(id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_loan_requests_participant_positive CHECK (participant_count > 0),
  CONSTRAINT chk_loan_requests_time CHECK (start_time < end_time),
  INDEX idx_loan_requests_user_status (user_id, status),
  INDEX idx_loan_requests_room_date_time (room_id, borrow_date, start_time, end_time)
) ENGINE=InnoDB;

CREATE TABLE notifications (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT UNSIGNED NOT NULL,
  loan_request_id BIGINT UNSIGNED NULL,
  title VARCHAR(160) NOT NULL,
  subtitle TEXT NOT NULL,
  type ENUM('success', 'warning', 'info') NOT NULL DEFAULT 'info',
  is_read TINYINT(1) NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_notifications_user
    FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_notifications_loan_request
    FOREIGN KEY (loan_request_id) REFERENCES loan_requests(id)
    ON DELETE SET NULL ON UPDATE CASCADE,
  INDEX idx_notifications_user_read (user_id, is_read, created_at)
) ENGINE=InnoDB;

INSERT INTO users (
  full_name,
  username,
  email,
  nim,
  password_hash,
  verification_status
) VALUES (
  'Dewa Mahasiswa',
  'ahmaddewa',
  'dewa@telkomuniversity.ac.id',
  '1202230049',
  SHA2('dewa123', 256),
  'Belum Terverifikasi'
);

INSERT INTO facilities (name) VALUES
  ('TV'),
  ('Proyektor'),
  ('Papan Tulis Putih'),
  ('AC'),
  ('WiFi'),
  ('Kursi & Meja'),
  ('Kabel Olor');

INSERT INTO rooms (
  name,
  capacity,
  status,
  time_note,
  location,
  image_url,
  description,
  sort_order
) VALUES
  ('Kelas 1.02', 40, 'Tersedia', 'Menyesuaikan jadwal akademik', 'Gedung Kuliah Lantai 1', 'https://images.unsplash.com/photo-1509062522246-3755977927d7?q=80&w=1200&auto=format&fit=crop', 'Ruang kelas 1.02 digunakan untuk kegiatan akademik, diskusi, presentasi, dan peminjaman di luar jadwal mata kuliah.', 1),
  ('Kelas 1.03', 40, 'Tersedia', 'Menyesuaikan jadwal akademik', 'Gedung Kuliah Lantai 1', 'https://images.unsplash.com/photo-1497366811353-6870744d04b2?q=80&w=1200&auto=format&fit=crop', 'Ruang kelas 1.03 digunakan untuk kegiatan akademik, diskusi, presentasi, dan peminjaman di luar jadwal mata kuliah.', 2),
  ('Kelas 1.04', 40, 'Cleaning', 'Menyesuaikan jadwal akademik', 'Gedung Kuliah Lantai 1', 'https://images.unsplash.com/photo-1517502884422-41eaead166d4?q=80&w=1200&auto=format&fit=crop', 'Ruang kelas 1.04 digunakan untuk kegiatan akademik, diskusi, presentasi, dan peminjaman di luar jadwal mata kuliah.', 3),
  ('Kelas 1.05', 40, 'Terpakai', 'Menyesuaikan jadwal akademik', 'Gedung Kuliah Lantai 1', 'https://images.unsplash.com/photo-1497633762265-9d179a990aa6?q=80&w=1200&auto=format&fit=crop', 'Ruang kelas 1.05 digunakan untuk kegiatan akademik, diskusi, presentasi, dan peminjaman di luar jadwal mata kuliah.', 4),
  ('Kelas 1.06', 40, 'Tersedia', 'Menyesuaikan jadwal akademik', 'Gedung Kuliah Lantai 1', 'https://images.unsplash.com/photo-1509062522246-3755977927d7?q=80&w=1200&auto=format&fit=crop', 'Ruang kelas 1.06 digunakan untuk kegiatan akademik, diskusi, presentasi, dan peminjaman di luar jadwal mata kuliah.', 5),
  ('Kelas 1.07', 40, 'Tersedia', 'Menyesuaikan jadwal akademik', 'Gedung Kuliah Lantai 1', 'https://images.unsplash.com/photo-1497366811353-6870744d04b2?q=80&w=1200&auto=format&fit=crop', 'Ruang kelas 1.07 digunakan untuk kegiatan akademik, diskusi, presentasi, dan peminjaman di luar jadwal mata kuliah.', 6),
  ('Kelas 1.09', 40, 'Cleaning', 'Menyesuaikan jadwal akademik', 'Gedung Kuliah Lantai 1', 'https://images.unsplash.com/photo-1517502884422-41eaead166d4?q=80&w=1200&auto=format&fit=crop', 'Ruang kelas 1.09 digunakan untuk kegiatan akademik, diskusi, presentasi, dan peminjaman di luar jadwal mata kuliah.', 7),
  ('Kelas 1.15', 40, 'Terpakai', 'Menyesuaikan jadwal akademik', 'Gedung Kuliah Lantai 1', 'https://images.unsplash.com/photo-1497633762265-9d179a990aa6?q=80&w=1200&auto=format&fit=crop', 'Ruang kelas 1.15 digunakan untuk kegiatan akademik, diskusi, presentasi, dan peminjaman di luar jadwal mata kuliah.', 8),
  ('Kelas 1.16', 40, 'Tersedia', 'Menyesuaikan jadwal akademik', 'Gedung Kuliah Lantai 1', 'https://images.unsplash.com/photo-1509062522246-3755977927d7?q=80&w=1200&auto=format&fit=crop', 'Ruang kelas 1.16 digunakan untuk kegiatan akademik, diskusi, presentasi, dan peminjaman di luar jadwal mata kuliah.', 9),
  ('Kelas 1.17', 40, 'Tersedia', 'Menyesuaikan jadwal akademik', 'Gedung Kuliah Lantai 1', 'https://images.unsplash.com/photo-1497366811353-6870744d04b2?q=80&w=1200&auto=format&fit=crop', 'Ruang kelas 1.17 digunakan untuk kegiatan akademik, diskusi, presentasi, dan peminjaman di luar jadwal mata kuliah.', 10),
  ('Kelas 1.18', 40, 'Cleaning', 'Menyesuaikan jadwal akademik', 'Gedung Kuliah Lantai 1', 'https://images.unsplash.com/photo-1517502884422-41eaead166d4?q=80&w=1200&auto=format&fit=crop', 'Ruang kelas 1.18 digunakan untuk kegiatan akademik, diskusi, presentasi, dan peminjaman di luar jadwal mata kuliah.', 11),
  ('Kelas 1.19', 40, 'Terpakai', 'Menyesuaikan jadwal akademik', 'Gedung Kuliah Lantai 1', 'https://images.unsplash.com/photo-1497633762265-9d179a990aa6?q=80&w=1200&auto=format&fit=crop', 'Ruang kelas 1.19 digunakan untuk kegiatan akademik, diskusi, presentasi, dan peminjaman di luar jadwal mata kuliah.', 12),
  ('Kelas 1.20', 40, 'Tersedia', 'Menyesuaikan jadwal akademik', 'Gedung Kuliah Lantai 1', 'https://images.unsplash.com/photo-1509062522246-3755977927d7?q=80&w=1200&auto=format&fit=crop', 'Ruang kelas 1.20 digunakan untuk kegiatan akademik, diskusi, presentasi, dan peminjaman di luar jadwal mata kuliah.', 13),
  ('Kelas 2.02', 40, 'Tersedia', 'Menyesuaikan jadwal akademik', 'Gedung Kuliah Lantai 2', 'https://images.unsplash.com/photo-1497366811353-6870744d04b2?q=80&w=1200&auto=format&fit=crop', 'Ruang kelas 2.02 digunakan untuk kegiatan akademik, diskusi, presentasi, dan peminjaman di luar jadwal mata kuliah.', 14),
  ('Kelas 2.03', 40, 'Cleaning', 'Menyesuaikan jadwal akademik', 'Gedung Kuliah Lantai 2', 'https://images.unsplash.com/photo-1517502884422-41eaead166d4?q=80&w=1200&auto=format&fit=crop', 'Ruang kelas 2.03 digunakan untuk kegiatan akademik, diskusi, presentasi, dan peminjaman di luar jadwal mata kuliah.', 15),
  ('Kelas 2.04', 40, 'Terpakai', 'Menyesuaikan jadwal akademik', 'Gedung Kuliah Lantai 2', 'https://images.unsplash.com/photo-1497633762265-9d179a990aa6?q=80&w=1200&auto=format&fit=crop', 'Ruang kelas 2.04 digunakan untuk kegiatan akademik, diskusi, presentasi, dan peminjaman di luar jadwal mata kuliah.', 16),
  ('Kelas 2.05', 40, 'Tersedia', 'Menyesuaikan jadwal akademik', 'Gedung Kuliah Lantai 2', 'https://images.unsplash.com/photo-1509062522246-3755977927d7?q=80&w=1200&auto=format&fit=crop', 'Ruang kelas 2.05 digunakan untuk kegiatan akademik, diskusi, presentasi, dan peminjaman di luar jadwal mata kuliah.', 17),
  ('Kelas 2.06', 40, 'Tersedia', 'Menyesuaikan jadwal akademik', 'Gedung Kuliah Lantai 2', 'https://images.unsplash.com/photo-1497366811353-6870744d04b2?q=80&w=1200&auto=format&fit=crop', 'Ruang kelas 2.06 digunakan untuk kegiatan akademik, diskusi, presentasi, dan peminjaman di luar jadwal mata kuliah.', 18),
  ('Kelas 2.07', 40, 'Cleaning', 'Menyesuaikan jadwal akademik', 'Gedung Kuliah Lantai 2', 'https://images.unsplash.com/photo-1517502884422-41eaead166d4?q=80&w=1200&auto=format&fit=crop', 'Ruang kelas 2.07 digunakan untuk kegiatan akademik, diskusi, presentasi, dan peminjaman di luar jadwal mata kuliah.', 19),
  ('Kelas 2.09', 40, 'Terpakai', 'Menyesuaikan jadwal akademik', 'Gedung Kuliah Lantai 2', 'https://images.unsplash.com/photo-1497633762265-9d179a990aa6?q=80&w=1200&auto=format&fit=crop', 'Ruang kelas 2.09 digunakan untuk kegiatan akademik, diskusi, presentasi, dan peminjaman di luar jadwal mata kuliah.', 20),
  ('Kelas 2.15', 40, 'Tersedia', 'Menyesuaikan jadwal akademik', 'Gedung Kuliah Lantai 2', 'https://images.unsplash.com/photo-1509062522246-3755977927d7?q=80&w=1200&auto=format&fit=crop', 'Ruang kelas 2.15 digunakan untuk kegiatan akademik, diskusi, presentasi, dan peminjaman di luar jadwal mata kuliah.', 21),
  ('Kelas 2.16', 40, 'Tersedia', 'Menyesuaikan jadwal akademik', 'Gedung Kuliah Lantai 2', 'https://images.unsplash.com/photo-1497366811353-6870744d04b2?q=80&w=1200&auto=format&fit=crop', 'Ruang kelas 2.16 digunakan untuk kegiatan akademik, diskusi, presentasi, dan peminjaman di luar jadwal mata kuliah.', 22),
  ('Kelas 2.17', 40, 'Cleaning', 'Menyesuaikan jadwal akademik', 'Gedung Kuliah Lantai 2', 'https://images.unsplash.com/photo-1517502884422-41eaead166d4?q=80&w=1200&auto=format&fit=crop', 'Ruang kelas 2.17 digunakan untuk kegiatan akademik, diskusi, presentasi, dan peminjaman di luar jadwal mata kuliah.', 23),
  ('Kelas 2.18', 40, 'Terpakai', 'Menyesuaikan jadwal akademik', 'Gedung Kuliah Lantai 2', 'https://images.unsplash.com/photo-1497633762265-9d179a990aa6?q=80&w=1200&auto=format&fit=crop', 'Ruang kelas 2.18 digunakan untuk kegiatan akademik, diskusi, presentasi, dan peminjaman di luar jadwal mata kuliah.', 24),
  ('Kelas 2.19', 40, 'Tersedia', 'Menyesuaikan jadwal akademik', 'Gedung Kuliah Lantai 2', 'https://images.unsplash.com/photo-1509062522246-3755977927d7?q=80&w=1200&auto=format&fit=crop', 'Ruang kelas 2.19 digunakan untuk kegiatan akademik, diskusi, presentasi, dan peminjaman di luar jadwal mata kuliah.', 25),
  ('Kelas 2.20', 40, 'Tersedia', 'Menyesuaikan jadwal akademik', 'Gedung Kuliah Lantai 2', 'https://images.unsplash.com/photo-1497366811353-6870744d04b2?q=80&w=1200&auto=format&fit=crop', 'Ruang kelas 2.20 digunakan untuk kegiatan akademik, diskusi, presentasi, dan peminjaman di luar jadwal mata kuliah.', 26);

INSERT INTO room_facilities (room_id, facility_id)
SELECT rooms.id, facilities.id
FROM rooms
CROSS JOIN facilities;

CREATE TEMPORARY TABLE schedule_templates (
  template_no INT NOT NULL,
  day_name ENUM('Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu') NOT NULL,
  start_time TIME NOT NULL,
  end_time TIME NOT NULL
);

INSERT INTO schedule_templates (template_no, day_name, start_time, end_time) VALUES
  (1, 'Senin', '07:00:00', '08:30:00'),
  (1, 'Senin', '10:30:00', '12:00:00'),
  (1, 'Senin', '15:30:00', '17:00:00'),
  (1, 'Selasa', '08:30:00', '10:00:00'),
  (1, 'Selasa', '13:00:00', '14:30:00'),
  (1, 'Rabu', '07:00:00', '08:30:00'),
  (1, 'Rabu', '12:30:00', '14:00:00'),
  (1, 'Rabu', '14:00:00', '15:30:00'),
  (1, 'Kamis', '10:30:00', '12:00:00'),
  (1, 'Kamis', '13:00:00', '14:30:00'),
  (1, 'Kamis', '15:30:00', '17:00:00'),
  (1, 'Jumat', '08:00:00', '09:30:00'),
  (1, 'Jumat', '13:30:00', '15:00:00'),
  (2, 'Senin', '08:30:00', '10:00:00'),
  (2, 'Senin', '13:00:00', '14:30:00'),
  (2, 'Selasa', '07:00:00', '08:30:00'),
  (2, 'Selasa', '10:30:00', '12:00:00'),
  (2, 'Selasa', '15:30:00', '17:00:00'),
  (2, 'Rabu', '09:00:00', '10:30:00'),
  (2, 'Rabu', '13:00:00', '14:30:00'),
  (2, 'Kamis', '07:00:00', '08:30:00'),
  (2, 'Kamis', '12:30:00', '14:00:00'),
  (2, 'Jumat', '10:00:00', '11:30:00'),
  (2, 'Jumat', '14:00:00', '15:30:00'),
  (3, 'Senin', '09:00:00', '10:30:00'),
  (3, 'Senin', '14:00:00', '15:30:00'),
  (3, 'Selasa', '08:00:00', '09:30:00'),
  (3, 'Selasa', '11:00:00', '12:30:00'),
  (3, 'Rabu', '07:00:00', '08:30:00'),
  (3, 'Rabu', '10:30:00', '12:00:00'),
  (3, 'Rabu', '15:30:00', '17:00:00'),
  (3, 'Kamis', '09:30:00', '11:00:00'),
  (3, 'Kamis', '13:30:00', '15:00:00'),
  (3, 'Jumat', '07:00:00', '08:30:00'),
  (3, 'Jumat', '10:00:00', '11:30:00'),
  (4, 'Senin', '07:30:00', '09:00:00'),
  (4, 'Senin', '12:30:00', '14:00:00'),
  (4, 'Selasa', '09:00:00', '10:30:00'),
  (4, 'Selasa', '13:00:00', '14:30:00'),
  (4, 'Rabu', '08:30:00', '10:00:00'),
  (4, 'Rabu', '14:30:00', '16:00:00'),
  (4, 'Kamis', '07:00:00', '08:30:00'),
  (4, 'Kamis', '10:30:00', '12:00:00'),
  (4, 'Kamis', '15:00:00', '16:30:00'),
  (4, 'Jumat', '09:30:00', '11:00:00'),
  (4, 'Jumat', '13:00:00', '14:30:00');

INSERT INTO room_schedules (room_id, day_name, start_time, end_time)
SELECT
  rooms.id,
  schedule_templates.day_name,
  schedule_templates.start_time,
  schedule_templates.end_time
FROM rooms
JOIN schedule_templates
  ON schedule_templates.template_no = (((rooms.sort_order - 1) % 4) + 1);

DROP TEMPORARY TABLE schedule_templates;

INSERT INTO loan_requests (
  code,
  user_id,
  room_id,
  borrow_date,
  start_time,
  end_time,
  participant_count,
  purpose,
  note,
  student_card_file,
  status
) VALUES (
  '#PNJ2405001',
  (SELECT id FROM users WHERE username = 'ahmaddewa'),
  (SELECT id FROM rooms WHERE name = 'Kelas 1.02'),
  '2026-05-27',
  '07:00:00',
  '09:00:00',
  25,
  'Diskusi kelompok dan presentasi tugas akhir.',
  NULL,
  'KTM_1202230049.png',
  'Menunggu'
);

INSERT INTO notifications (
  user_id,
  loan_request_id,
  title,
  subtitle,
  type
) VALUES (
  (SELECT id FROM users WHERE username = 'ahmaddewa'),
  (SELECT id FROM loan_requests WHERE code = '#PNJ2405001'),
  'Peminjaman Menunggu Konfirmasi',
  'Peminjaman Kelas 1.02 sedang menunggu persetujuan admin.',
  'warning'
);

