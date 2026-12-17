# Bagian E – Materi Praktikum (Modul 12): Aplikasi Blog Post `mobile11`

Aplikasi Flutter yang mengonsumsi REST API Laravel Blog Post dari Modul 11
(auth Sanctum, CRUD artikel, upload lampiran, state management Cubit).

Folder ini berisi seluruh kode Langkah 7–28 (`lib/`, `pubspec.yaml`).
Folder platform (`android/`, `ios/`, dst.) dibuat oleh Flutter di langkah 1 di bawah.

## Cara menjalankan

```bash
# 1. Buat folder platform di dalam folder ini (file yang sudah ada tidak ditimpa)
flutter create --project-name mobile11 .

# 2. Izin INTERNET + usesCleartextTraffic (Langkah 6)
python tools/patch_android_manifest.py

# 3. Pasang dependensi (Langkah 5)
flutter pub get

# 4. Atur IP laptop di lib/config/api_config.dart (Langkah 3 & 8)
#    Android Emulator: gunakan 10.0.2.2

# 5. Jalankan Laravel Modul 11 di laptop
#    php artisan serve --host=0.0.0.0 --port=8000

# 6. Jalankan aplikasi (Langkah 29)
flutter run
```

Catatan: `?trailing` di `attachment_tile.dart` memerlukan Dart 3.8+, dan
`FilePicker.pickFile(...)` mengikuti `file_picker ^13` seperti pada modul.

## Struktur `lib/`

| Folder / Berkas | Kegunaan |
|---|---|
| `main.dart` | Titik awal, mendaftarkan Cubit dan listener SnackBar |
| `config/` | `api_config.dart` (IP & port), `app_theme.dart` (warna & tema) |
| `models/` | `User`, `Post`, `UploadFile` |
| `services/api_service.dart` | Semua request HTTP ke Laravel |
| `cubits/` | `AuthCubit`, `PostCubit` beserta state |
| `pages/` | Home, Login, Register, Detail, Form artikel |
| `widgets/` | Komponen tampilan yang dipakai ulang |
| `utils/helpers.dart` | SnackBar, helper file, format tanggal |

## Pengujian (Langkah 30–32)

Ada 14 skenario pada modul (registrasi, login gagal/berhasil, tambah/ubah/hapus
artikel, upload gambar, file > 5 MB, hak akses Budi vs Andi, sesi login,
logout, server mati). Ambil tangkapan layar tiap skenario untuk laporan.
