# CineLog

Aplikasi katalog film dan jurnal tontonan pribadi berbasis Flutter.
Proyek UAS Praktikum Mobile Programming.

## Fitur
- Jelajah film populer dan trending, pencarian judul, filter genre
- Detail film (sinopsis, durasi, genre, rating)
- Diary: tambah, lihat, ubah, hapus review (CRUD), dengan sorting

## Teknologi
Flutter, GetX, TMDB API (data film), MockAPI (data review)

## Cara menjalankan
1. `flutter pub get`
2. Salin `.env.example` menjadi `.env`, lalu isi token TMDB dan URL MockAPI
3. Di MockAPI buat resource `reviews` dengan field: movieId (Number), title, posterPath, review, watchedDate (String), rating (Number)
4. `flutter run`

Project By
- Reisyal Pandapotan Silalahi
- Gmail : resalsilalahi@gmail.com

This product uses the TMDB API but is not endorsed or certified by TMDB.