# RumahKita — Aplikasi Flutter (Android)

**Rumah yang Hangat, Hati yang Dekat.**

Ini adalah hasil port native Flutter dari prototipe web RumahKita (HTML/React satu file) ke aplikasi Android. Penyimpanan sepenuhnya **lokal/offline** memakai **Hive** — tidak butuh Firebase untuk versi ini.

---

## 1. Prasyarat

- **Flutter SDK** 3.19 atau lebih baru (`flutter --version`)
- **Android SDK** + satu perangkat/emulator Android (API 21+)
- Sudah menjalankan `flutter doctor` tanpa error fatal

## 2. Menyiapkan proyek

Dari folder proyek ini:

```bash
# 1) Ambil dependency
flutter pub get

# 2) (opsional) buat file konfigurasi lokal Android
#    Salin contoh lalu sesuaikan path SDK Anda:
cp android/local.properties.example android/local.properties
#    Edit isinya: flutter.sdk=... dan sdk.dir=...
```

> **Catatan penting soal `android/`:** folder Android di sini sudah disiapkan
> minimal namun **belum berisi Gradle wrapper JAR**. Jika `flutter run`
> mengeluh soal Gradle/wrapper, cara paling mulus adalah **membiarkan Flutter
> membuat ulang lapisan Android** dari root proyek:
>
> ```bash
> flutter create . --platforms=android --project-name rumahkita --org app
> ```
>
> Perintah itu **tidak** menimpa folder `lib/` Anda; ia hanya melengkapi berkas
> Android/Gradle yang belum ada. Setelah itu jalankan `flutter run` seperti biasa.

## 3. Font (Plus Jakarta Sans)

`pubspec.yaml` mereferensikan font **Plus Jakarta Sans** di `assets/fonts/`.
Unduh 5 berkas berikut dari Google Fonts lalu letakkan di `assets/fonts/`:

- `PlusJakartaSans-Regular.ttf`
- `PlusJakartaSans-Medium.ttf`
- `PlusJakartaSans-SemiBold.ttf`
- `PlusJakartaSans-Bold.ttf`
- `PlusJakartaSans-ExtraBold.ttf`

Kalau belum sempat, **hapus blok `fonts:`** di bagian bawah `pubspec.yaml`
agar build tidak error (aplikasi akan memakai font sistem).

## 4. Menjalankan

```bash
flutter run            # ke perangkat/emulator yang terhubung
# atau build APK rilis:
flutter build apk --release
# hasil: build/app/outputs/flutter-apk/app-release.apk
```

**Login demo:** pilih akun (Suami/Istri) → kata sandi **`123456`**.

---

## 5. Struktur kode

```
lib/
├── main.dart                 # Entry point, init Hive, daftar adapter, tema
├── theme/
│   ├── tokens.dart           # Warna & radius (dipetakan 1:1 dari CSS)
│   └── app_theme.dart        # ThemeData + RkTheme (akses via context.rk)
├── models/                   # Model + Hive TypeAdapter manual (tanpa code-gen)
│   ├── finance.dart          # Kategori, Transaksi, MatrixItem, Goal
│   ├── schedule.dart         # Event, Maintenance, kategori jadwal
│   ├── together.dart         # Jurnal, Refleksi
│   ├── travel.dart           # Trip, Segmen, Estimasi, Bawaan
│   └── settings.dart         # AppSettings, Account, konstanta kuadran/mood
├── data/
│   ├── seed.dart             # Data awal (dummy) — dari seed* sumber asli
│   └── store.dart            # StoreNotifier (Riverpod) + persistensi Hive
├── logic/
│   ├── finance_logic.dart    # Periode berbasis gajian, kalkulasi, jatuh tempo, pengingat
│   └── today.dart            # Referensi "hari ini"
├── widgets/                  # Komponen UI dapat dipakai ulang
├── sheets/                   # Bottom sheet (tambah/edit entitas)
└── screens/                  # Beranda, Anggaran, Kalender, Matrix, Setting,
                              # Goal, Laporan, Kebersamaan, Traveling, AI Asisten
```

### Arsitektur singkat

- **State**: `flutter_riverpod`. `storeProvider` memegang `AppState` immutable;
  `StoreNotifier` punya method CRUD untuk tiap entitas dan menulis ke Hive.
- **Penyimpanan**: `hive` + `hive_flutter`. Setiap entitas punya `TypeAdapter`
  manual (ditulis tangan, jadi **tidak perlu** menjalankan `build_runner`).
- **Kalkulasi keuangan**: `FinanceLogic` mereproduksi logika periode berbasis
  **tanggal gajian** dari prototipe (prioritas: override manual → deteksi
  transaksi gaji → `paydayDefault`), termasuk "Cukup ~X hari", jatuh tempo
  perawatan, dan pengingat turunan.

## 6. Data & reset

Semua data tersimpan lokal di perangkat (Hive). Saat pertama dijalankan,
aplikasi mengisi data contoh. Untuk mengosongkan & mengembalikan ke bawaan:
**Setting → Reset data contoh**.

## 7. Yang belum termasuk (dibanding prototipe web)

Agar port tetap ringkas namun berjalan, beberapa fitur pinggiran sengaja
disederhanakan: sinkronisasi Firebase, cuaca daring, ganti foto sampul, PIN/kunci
layar, ekspor JSON/PDF, log aktivitas, dan editor periode manual lanjutan.
Fondasi model + logika + penyimpanannya sudah ada, sehingga fitur-fitur ini
tinggal ditambahkan di atasnya.

---

© 2026 — RumahKita.
