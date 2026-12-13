# RITMA — Rencana dan Informasi Tugas Mahasiswa

RITMA (Rencana dan Informasi Tugas Mahasiswa) adalah aplikasi mobile untuk membantu mahasiswa mengelola mata kuliah dan aktivitas tugas akademik. Aplikasi dikembangkan menggunakan Flutter dengan penyimpanan data lokal SQLite sehingga fitur penyimpanan dan akses data dapat digunakan tanpa koneksi internet.

**Tagline:** Find Your Rhythm, Finish Your Tasks.

## Anggota Kelompok dan Pembagian Tugas

| Anggota | Tanggung Jawab |
|---|---|
| Afifa | Course Management |
| Bunga | Task Management |
| Dela | Dashboard dan Deadline |
| Juwita | Task Explorer |

## Teknologi yang Digunakan

- Flutter
- Dart
- SQLite sebagai database lokal
- sqflite untuk pengelolaan database
- Provider untuk state management
- ChangeNotifier
- Arsitektur MVVM dan Repository Pattern

## Fitur Aplikasi

### 1. Course Management
- Menampilkan daftar mata kuliah.
- Menambahkan mata kuliah.
- Mengedit informasi mata kuliah.
- Menghapus mata kuliah.
- Menampilkan nama dosen dan jumlah tugas pada setiap mata kuliah.
- Mencegah penghapusan mata kuliah yang masih memiliki tugas terkait.

### 2. Task Management
- Menggunakan data tugas yang terhubung dengan mata kuliah.
- Menyimpan informasi judul, deskripsi, deadline, dan status tugas.
- Mendukung pengelolaan data tugas melalui repository dan ViewModel.

### 3. Dashboard dan Deadline
Bagian dashboard dikembangkan untuk menampilkan ringkasan aktivitas akademik mahasiswa.

### 4. Task Explorer
Bagian Task Explorer dikembangkan untuk membantu mahasiswa menjelajahi informasi tugas.

*Catatan: Detail fitur dan tampilan akhir bagian Dashboard, Deadline, Task Management, dan Task Explorer perlu disesuaikan kembali setelah seluruh pekerjaan anggota kelompok selesai diintegrasikan.*

## Offline Functionality

RITMA menggunakan SQLite untuk menyimpan data secara lokal pada perangkat.

Dengan penyimpanan lokal:
- Data dapat ditambahkan tanpa koneksi internet.
- Data yang tersimpan dapat ditampilkan kembali tanpa koneksi internet.
- Data tetap tersedia setelah aplikasi ditutup dan dibuka kembali.

## Arsitektur Aplikasi

Aplikasi menggunakan kombinasi **MVVM (Model-View-ViewModel)** dan **Repository Pattern**.

Alur pengelolaan data:

```text
View
  |
  v
ViewModel
  |
  v
Repository
  |
  v
SQLite Database
```

Penjelasan:
- **Model:** Merepresentasikan struktur data aplikasi.
- **View:** Menampilkan antarmuka dan menerima interaksi pengguna.
- **ViewModel:** Mengelola state dan menghubungkan View dengan Repository.
- **Repository:** Menangani proses pengambilan, penambahan, perubahan, dan penghapusan data.
- **SQLite:** Menyimpan data secara lokal pada perangkat.

Provider digunakan untuk menyediakan ViewModel dan memperbarui tampilan ketika terjadi perubahan data.

## Database Schema

Database yang digunakan bernama `ritma.db` dengan versi skema 1.

### Tabel `courses`

| Kolom | Tipe Data | Keterangan |
|---|---|---|
| id | INTEGER | Primary Key, Auto Increment |
| name | TEXT | Nama mata kuliah, wajib diisi |
| lecturer | TEXT | Nama dosen |
| created_at | TEXT | Waktu pembuatan data |

### Tabel `tasks`

| Kolom | Tipe Data | Keterangan |
|---|---|---|
| id | INTEGER | Primary Key, Auto Increment |
| course_id | INTEGER | Foreign Key ke `courses.id` |
| title | TEXT | Judul tugas, wajib diisi |
| description | TEXT | Deskripsi tugas |
| deadline | TEXT | Tenggat waktu tugas |
| status | TEXT | Status tugas |
| created_at | TEXT | Waktu pembuatan data |

### Relasi Database

Satu mata kuliah dapat memiliki banyak tugas (one-to-many).

```text
courses
-------
id (PK)
name
lecturer
created_at
    |
    | 1
    |
    | N
    v
tasks
-----
id (PK)
course_id (FK)
title
description
deadline
status
created_at
```

Foreign key `tasks.course_id` mengacu pada `courses.id`. Penghapusan mata kuliah yang masih memiliki tugas terkait dicegah oleh aplikasi.

## Persyaratan Sistem

Sebelum menjalankan aplikasi, pastikan perangkat telah memiliki:

- Flutter SDK.
- Dart SDK.
- Android Studio dan Android SDK untuk menjalankan aplikasi pada Android.
- Emulator Android atau perangkat Android fisik.
- Git (jika mengambil proyek melalui repository).

## Cara Menjalankan Aplikasi

1. Clone repository:

```bash
git clone <URL_REPOSITORY>
```

2. Masuk ke direktori proyek:

```bash
cd RITMA
```

3. Instal seluruh dependencies:

```bash
flutter pub get
```

4. Periksa perangkat yang tersedia:

```bash
flutter devices
```

5. Jalankan aplikasi:

```bash
flutter run
```

Database SQLite akan dibuat secara lokal ketika aplikasi pertama kali mengakses database.

## Menjalankan Pengujian

Untuk menjalankan seluruh automated test:

```bash
flutter test
```

Untuk memeriksa kualitas dan kemungkinan kesalahan kode:

```bash
flutter analyze
```

## Hasil Pengujian

Berdasarkan pengujian terakhir pada pengembangan aplikasi:

| Pengujian | Hasil |
|---|---|
| Flutter Analyze | No issues found |
| Automated Tests | 9 tests passed |
| Menambahkan mata kuliah saat offline | Berhasil |
| Menampilkan data mata kuliah saat offline | Berhasil |
| Menutup dan membuka kembali aplikasi | Data tetap tersimpan |

Pengujian manual dilakukan pada perangkat Android dalam kondisi tanpa koneksi internet.

## Struktur Direktori

```text
lib/
├── main.dart
├── core/
│   ├── constants/
│   │   └── app_constants.dart
│   ├── database/
│   │   └── database_helper.dart
│   ├── theme/
│   │   └── app_theme.dart
│   └── widgets/
│       └── main_navigation.dart
└── features/
    ├── courses/
    │   ├── models/
    │   ├── repositories/
    │   ├── viewmodels/
    │   └── views/
    ├── dashboard/
    │   └── views/
    ├── tasks/
    │   ├── models/
    │   ├── repositories/
    │   ├── viewmodels/
    │   └── views/
    └── task_explorer/
        └── views/

test/
```

## Catatan Pengembangan

RITMA dikembangkan sebagai proyek kelompok untuk memenuhi tugas Flutter Offline. Setiap anggota bertanggung jawab terhadap bagian fitur masing-masing dan melakukan integrasi serta pengujian bersama.

Dokumentasi ini perlu diperbarui setelah seluruh fitur kelompok selesai diintegrasikan agar sesuai dengan versi akhir aplikasi.