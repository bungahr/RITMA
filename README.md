# RITMA — Rencana dan Informasi Tugas Mahasiswa

**Tagline:** Find Your Rhythm, Finish Your Tasks.

RITMA adalah aplikasi mobile untuk membantu mahasiswa mengelola mata kuliah dan tugas akademik. Aplikasi ini dikembangkan menggunakan Flutter dengan database SQLite lokal agar pengelolaan data dapat dilakukan langsung melalui perangkat.

## 1. Anggota Kelompok dan Pembagian Tugas

| Nama | NIM | Kontribusi |
|---|---|---|
| Afifa Nur Fitria | 362558302034 | Course Management |
| Bunga Hendryanda Ramadhani | 362558302031 | Task Management dan integrasi fitur |
| Dela Kartika | 362558302099 | Dashboard dan Deadline |
| Juwita Sri Wahyu Ningsih | 362558302035 | Task Explorer |

**Produk:** RITMA — Pengelola Tugas Kuliah
**Pilihan produk:** B
**Kelas:** 2C TRPL

## 2. Teknologi yang Digunakan

- Flutter dan Dart
- SQLite sebagai database lokal
- `sqflite` untuk pengelolaan database
- Provider untuk state management
- ChangeNotifier
- Arsitektur MVVM dan Repository Pattern

## 3. Fitur Aplikasi

### 3.1 Course Management
- Menampilkan daftar mata kuliah.
- Menambahkan mata kuliah.
- Mengedit informasi mata kuliah.
- Menghapus mata kuliah.
- Menampilkan nama dosen dan jumlah tugas.
- Mencegah penghapusan mata kuliah yang masih memiliki tugas terkait.

### 3.2 Task Management
- Menambahkan tugas dan menghubungkannya dengan mata kuliah.
- Menampilkan daftar tugas.
- Mengedit dan menghapus tugas.
- Menyimpan judul, deskripsi, deadline, dan status tugas.
- Mengubah status tugas menjadi belum dikerjakan, dikerjakan, atau selesai.
- Mencari dan memfilter tugas.

### 3.3 Dashboard dan Deadline
- Menampilkan ringkasan total tugas.
- Menampilkan jumlah tugas selesai dan belum selesai.
- Menampilkan jumlah tugas terlambat.
- Menampilkan deadline terdekat.
- Menampilkan daftar tugas yang terlambat.

### 3.4 Task Explorer
- Menampilkan daftar tugas secara lebih lengkap.
- Mencari tugas berdasarkan judul atau deskripsi.
- Memfilter tugas berdasarkan mata kuliah.
- Memfilter berdasarkan status dan keterlambatan.
- Menampilkan detail tugas.

## 4. Offline Functionality

RITMA menggunakan SQLite untuk menyimpan data secara lokal pada perangkat.

Data mata kuliah dan tugas dikelola melalui database lokal. Aplikasi tidak membutuhkan server eksternal untuk proses penyimpanan dan pengambilan data tersebut.

## 5. Arsitektur Aplikasi

RITMA menggunakan kombinasi **MVVM (Model-View-ViewModel)** dan **Repository Pattern**.

```text
              VIEW
        (Tampilan Aplikasi)
                |
                v
            VIEWMODEL
       (Mengelola State)
                |
                v
           REPOSITORY
      (Pengelolaan Data)
                |
                v
          SQLITE DATABASE
          (Penyimpanan)
```

### Penjelasan Arsitektur

- **Model:** Merepresentasikan struktur data mata kuliah dan tugas.
- **View:** Menampilkan tampilan aplikasi dan menerima interaksi pengguna.
- **ViewModel:** Mengelola state dan menghubungkan View dengan Repository.
- **Repository:** Menangani proses pengambilan, penambahan, perubahan, dan penghapusan data.
- **SQLite:** Menyimpan data secara lokal pada perangkat.

Provider digunakan untuk menyediakan ViewModel kepada tampilan aplikasi. ViewModel menggunakan ChangeNotifier untuk memberi tahu tampilan ketika terjadi perubahan state.

### Alur Perubahan State

1. Pengguna melakukan tindakan melalui View, misalnya menambahkan tugas.
2. View memanggil fungsi pada ViewModel.
3. ViewModel menjalankan proses penyimpanan melalui Repository.
4. Repository menyimpan data ke SQLite.
5. Setelah proses berhasil, ViewModel memperbarui data dan memanggil `notifyListeners()`.
6. View menerima pemberitahuan perubahan melalui Provider dan menampilkan data terbaru.

## 6. Database Schema

Database yang digunakan bernama `ritma.db` dengan versi skema 1.

### 6.1 Tabel `courses`

| Kolom | Tipe Data | Keterangan |
|---|---|---|
| id | INTEGER | Primary Key, Auto Increment |
| name | TEXT | Nama mata kuliah |
| lecturer | TEXT | Nama dosen |
| created_at | TEXT | Waktu pembuatan data |

### 6.2 Tabel `tasks`

| Kolom | Tipe Data | Keterangan |
|---|---|---|
| id | INTEGER | Primary Key, Auto Increment |
| course_id | INTEGER | Foreign Key ke `courses.id` |
| title | TEXT | Judul tugas |
| description | TEXT | Deskripsi tugas |
| deadline | TEXT | Tenggat waktu tugas |
| status | TEXT | Status tugas |
| created_at | TEXT | Waktu pembuatan data |

### 6.3 Relasi Database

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

Kolom `tasks.course_id` menjadi foreign key yang mengacu pada `courses.id`.

Aturan khusus aplikasi: mata kuliah tidak dapat dihapus selama masih memiliki tugas yang terhubung.

## 7. Persyaratan Sistem

- Flutter SDK.
- Dart SDK.
- Android Studio dan Android SDK.
- Emulator Android atau perangkat Android fisik.
- Git untuk mengambil proyek melalui repository.

## 8. Cara Menjalankan Aplikasi

Clone repository:

```bash
git clone https://github.com/bungahr/RITMA.git
```

Masuk ke direktori proyek:

```bash
cd RITMA
```

Pindah ke branch integrasi:

```bash
git switch main
```

Instal dependencies:

```bash
flutter pub get
```

Periksa perangkat:

```bash
flutter devices
```

Jalankan aplikasi:

```bash
flutter run
```

## 9. Menjalankan Pengujian

Menjalankan seluruh automated test:

```bash
flutter test
```

Memeriksa kualitas kode:

```bash
flutter analyze
```

## 10. Hasil Pengujian

### 10.1 Automated Testing

Berdasarkan pengujian terakhir setelah integrasi fitur dan perbaikan tampilan:

| Pengujian | Hasil |
|---|---|
| Flutter Analyze | No issues found |
| Flutter Test | 26 tests passed |

### 10.2 Manual Testing

| Fitur atau Skenario | Hasil |
|---|---|
| Menambahkan mata kuliah | Berhasil |
| Mengedit mata kuliah | Berhasil |
| Menghapus mata kuliah | Berhasil |
| Menambahkan tugas | Berhasil |
| Mengedit tugas | Berhasil |
| Mengubah status tugas | Berhasil |
| Menghapus tugas | Berhasil |
| Mencegah penghapusan mata kuliah yang masih memiliki tugas | Berhasil |
| Pencarian dan filter tugas | Berhasil |
| Menampilkan ringkasan Dashboard | Berhasil |
| Menampilkan deadline dan tugas terlambat | Berhasil |
| Pencarian dan filter Task Explorer | Berhasil |
| Menampilkan detail tugas | Berhasil |
| Integrasi data antarf fitur | Berhasil |
| Penggunaan aplikasi dalam mode pesawat | Berhasil |
| Data tetap tersimpan setelah aplikasi ditutup paksa dan dibuka kembali | Berhasil |

Pengujian langsung pada perangkat Android menunjukkan bahwa aplikasi tetap dapat digunakan dalam mode pesawat. Data yang telah disimpan juga tetap tersedia setelah aplikasi ditutup paksa dan dibuka kembali.

## 11. Struktur Direktori

```text
lib/
├── main.dart
├── core/
│   ├── constants/
│   ├── database/
│   ├── theme/
│   └── widgets/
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

## 12. Penutup

RITMA dikembangkan sebagai aplikasi pengelola tugas kuliah untuk membantu mahasiswa mengatur mata kuliah, tugas, dan deadline dalam satu aplikasi. Pengembangan dilakukan secara berkelompok dengan pembagian tanggung jawab setiap anggota, kemudian seluruh fitur diintegrasikan dan diuji agar dapat digunakan secara bersama.

## Dokumentasi Pengujian

Dokumentasi pengujian aplikasi RITMA disimpan di folder `docs/verification/`.

### Hasil Pengujian Otomatis

| Pengujian | File |
|---|---|
| Flutter Analyze | `docs/verification/flutter_analyze.txt` |
| Flutter Test | `docs/verification/flutter_test.txt` |

### Bukti Pengujian Manual

Screenshot pengujian aplikasi disimpan di `docs/verification/screenshots/`, meliputi:

1. Dashboard
2. Daftar mata kuliah
3. Tambah dan edit mata kuliah
4. Daftar tugas
5. Tambah dan edit tugas
6. Perubahan status tugas
7. Task Explorer
8. Pencarian dan filter tugas
9. Detail tugas
10. Validasi penghapusan mata kuliah
11. Penghapusan tugas dan mata kuliah

Seluruh screenshot menggunakan nama file berurutan mulai dari `01-dashboard.jpeg` hingga `16-hapus-mata-kuliah.jpeg`.
