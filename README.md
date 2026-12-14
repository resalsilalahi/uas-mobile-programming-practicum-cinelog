# CineLog

Aplikasi katalog film dan jurnal tontonan pribadi berbasis Flutter.
Proyek UAS Praktikum Mobile Programming.

Cari film dari TMDB, lihat detailnya, lalu tulis rating dan review pribadi
yang tersimpan di Diary.

## Fitur

**Halaman**
- **Beranda**: sapaan, ringkasan Diary (film ditonton, rata-rata rating, film bulan ini), "Terakhir kamu tonton", "Trending minggu ini", dan rekomendasi personal ("Karena kamu suka ...")
- **Jelajah**: film populer, pencarian judul, filter genre, chip Trending, dan infinite scroll
- **Detail film**: poster, sinopsis, durasi, genre, rating
- **Diary**: tambah, lihat, ubah, dan hapus review (CRUD), dengan pengurutan terbaru atau rating tertinggi
- **Splash screen**: layar pembuka native dan Flutter

**Teknis**
- REST API dengan TMDB (hanya baca) dan MockAPI (CRUD penuh)
- Pencarian dengan debounce 0,5 detik
- Form review dengan validasi: rating wajib, tanggal tidak boleh melewati hari ini, review minimal 10 karakter
- Penanganan loading, error (dengan tombol "Coba Lagi"), dan kondisi kosong
- Sinopsis berbahasa Inggris sebagai cadangan bila sinopsis Indonesia kosong

## Teknologi

| Kebutuhan | Yang dipakai |
|---|---|
| Framework | Flutter (Dart SDK ^3.13.2) |
| State management | GetX |
| HTTP | paket `http` |
| Konfigurasi rahasia | `flutter_dotenv` (file `.env`) |
| Gambar | `cached_network_image` |
| Format tanggal | `intl` |
| Rating bintang | `flutter_rating_bar` |
| Data film | TMDB API |
| Data review | MockAPI |

## Arsitektur

Kode dipisah menjadi empat lapisan: **View -> Controller -> Service -> API**.

```
lib/
├── core/          # konfigurasi API, tema, error, pembaca .env, format, helper UI
├── models/        # Movie, Genre, Review (fromJson / toJson)
├── services/      # TmdbService, ReviewService (pemanggilan HTTP)
├── controllers/   # Movie, Review, Beranda, Nav, Splash (GetX)
├── views/         # halaman dan widgets/ (komponen bersama)
└── main.dart
```

## Persyaratan

- Flutter SDK terpasang (`flutter doctor` tanpa masalah berarti)
- Emulator Android atau perangkat fisik
- Akun [TMDB](https://www.themoviedb.org/) dan [MockAPI](https://mockapi.io/)

## Cara menjalankan

1. Clone repo ini dan masuk ke foldernya
   ```
   git clone https://github.com/resalsilalahi/uas-mobile-programming-practicum-cinelog.git
   cd uas-mobile-programming-practicum-cinelog
   ```
2. Pasang dependensi
   ```
   flutter pub get
   ```
3. Buat file `.env` dari contoh, lalu isi nilainya
   ```
   copy .env.example .env
   ```
   Isi file `.env`:
   ```
   TMDB_TOKEN=isi_dengan_read_access_token_tmdb
   MOCKAPI_BASE_URL=https://isi-id-project-anda.mockapi.io/api/v1
   ```
    - `TMDB_TOKEN`: **API Read Access Token** dari TMDB (Settings -> API).
    - `MOCKAPI_BASE_URL`: alamat dasar project MockAPI, tanpa `/reviews` di ujungnya.
4. Di MockAPI, buat resource `reviews` dengan field berikut (`id` dibuat otomatis):

   | Field | Tipe |
      |---|---|
   | movieId | Number |
   | title | String |
   | posterPath | String |
   | rating | Number |
   | review | String |
   | watchedDate | String |

5. Jalankan aplikasi
   ```
   flutter run
   ```

> File `.env` berisi data rahasia dan tidak ikut di-commit (sudah ada di `.gitignore`).
> File `.env` wajib ada karena terdaftar sebagai aset di `pubspec.yaml`.

## Endpoint yang digunakan

**TMDB (GET)**: `/movie/popular`, `/trending/movie/week`, `/search/movie`, `/movie/{id}`, `/genre/movie/list`, `/discover/movie`, `/movie/{id}/recommendations`

**MockAPI (CRUD)**: `GET /reviews`, `POST /reviews`, `PUT /reviews/{id}`, `DELETE /reviews/{id}`

## Project By
- Reisyal Pandapotan Silalahi
- Gmail : resalsilalahi@gmail.com

This product uses the TMDB API but is not endorsed or certified by TMDB.