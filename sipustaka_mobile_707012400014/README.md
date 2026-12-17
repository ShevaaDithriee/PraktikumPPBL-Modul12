# Bagian F – Tugas Praktikum (Modul 12): SiPustaka Mobile

Aplikasi Flutter yang mengonsumsi REST API **SiPustaka** (Laravel, Tugas Praktikum Modul 11),
dibuat dengan cara yang sama seperti aplikasi Blog Post pada Bagian E.

> **Ganti `nim` pada nama folder dan nama project dengan NIM Anda**, mis. `sipustaka_mobile_2310123`.
> Jika diganti: ubah `name:` di `pubspec.yaml` dan `package:sipustaka_mobile_nim/...` di `test/widget_test.dart`.

## Cara menjalankan

```bash
flutter create --project-name sipustaka_mobile_nim .   # buat folder android/, ios/, dst.
python tools/patch_android_manifest.py                 # izin INTERNET + usesCleartextTraffic
flutter pub get
# atur IP laptop di lib/config/api_config.dart (Android Emulator: 10.0.2.2)
# jalankan Laravel SiPustaka:  php artisan serve --host=0.0.0.0 --port=8000
flutter run
```

## Pemetaan ketentuan tugas → kode

| Ketentuan | Berkas |
|---|---|
| Project, alamat API | `lib/config/api_config.dart`, `tools/patch_android_manifest.py` |
| Model `User`, `Book`, `Loan` + `fromJson()` | `lib/models/` |
| Satu `ApiService` (auth, books, loans; error 401/403/404/409/422) | `lib/services/api_service.dart` |
| `AuthCubit`, `BookCubit`, `LoanCubit` + state (pola loading → try → emit) | `lib/cubits/` |
| Registrasi, login, logout, token `shared_preferences` | `lib/pages/login_page.dart`, `register_page.dart`, `auth_cubit.dart` |
| Daftar & detail buku tanpa login; tambah/ubah/hapus setelah login | `home_page.dart`, `book_detail_page.dart`, `book_form_page.dart` |
| Upload sampul (jpg/jpeg/png, maks. 2 MB, pratinjau, `_method=PATCH`, tampil dari `/books/{id}/cover`) | `book_form_page.dart`, `api_service.dart`, `widgets/cover_image.dart` |
| Peminjaman: pinjam, daftar milik sendiri, status "Dikembalikan", hapus | `book_detail_page.dart`, `loans_page.dart`, `loan_cubit.dart` |

## Kontrak API yang diasumsikan (sesuaikan jika API Modul 11 Anda berbeda)

Soal hanya memberi nama field secara garis besar, sehingga saya mengasumsikan:

| Fungsi | Method & endpoint | Body / field |
|---|---|---|
| Registrasi | `POST /auth/register` | JSON `name`, `email`, `password` |
| Login | `POST /auth/login` | JSON `email`, `password` → `{access_token, user}` |
| Profil / logout | `GET /auth/me`, `POST /auth/logout` | Bearer token |
| Daftar / detail buku | `GET /books`, `GET /books/{id}` | tanpa token |
| Tambah buku | `POST /books` | multipart: `judul`, `penulis`, `penerbit`, `tahun_terbit`, `stok`, file `cover` |
| Ubah buku | `POST /books/{id}` | multipart + `_method=PATCH` (+ file `cover` jika diganti) |
| Hapus buku | `DELETE /books/{id}` | |
| Sampul | `GET /books/{id}/cover` | alamatnya dibaca dari `cover_url` |
| Peminjaman | `GET /loans` | milik user yang login |
| Pinjam | `POST /loans` | JSON `book_id`, `tanggal_pinjam` (yyyy-MM-dd) |
| Kembalikan | `PATCH /loans/{id}` | JSON `status: "Dikembalikan"`, `tanggal_kembali` |
| Hapus pinjaman | `DELETE /loans/{id}` | |

Nama field JSON yang dibaca model: `Book` → `judul, penulis, penerbit, tahun_terbit, stok, cover_url, updated_at`;
`Loan` → `book_id, user_id, tanggal_pinjam, tanggal_kembali, status` (relasi `book.judul` bersifat opsional;
jika tidak ada, judul dicari dari daftar buku). Respons yang dibungkus `{"data": ...}` juga dikenali.

Jika nama field/endpoint berbeda, cukup ubah `lib/models/*.dart` dan `lib/services/api_service.dart`.

## Panduan pengujian (sertakan tangkapan layar tiap skenario)

| No | Skenario | Cara | Hasil yang diharapkan |
|---|---|---|---|
| 1 | Login gagal | Password salah | 401 → SnackBar merah |
| 2 | Registrasi email sama | Daftar dengan email terpakai | 409 → SnackBar merah |
| 3 | Validasi 422 | Isi form buku dengan nilai yang ditolak Laravel (mis. tahun terbit 99999 atau stok negatif) | 422 → SnackBar merah berisi pesan field |
| 4 | Sampul berhasil | Pilih jpg/png ≤ 2 MB → Simpan | Pratinjau tampil di form, sampul tampil di detail |
| 5 | Sampul terlalu besar | Pilih gambar > 2 MB | SnackBar "Ukuran sampul maksimal 2 MB" |
| 6 | Sampul format salah | Ubah sementara `type: FileType.any` di `_pickCover()`, lalu pilih pdf | SnackBar "Format sampul harus jpg, jpeg, atau png" |
| 7 | Hak akses peminjaman | Login sebagai user lain, ubah/hapus peminjaman milik user pertama (mis. lewat Postman atau ID yang sama) | 403 → pesan dari Laravel di SnackBar |
| 8 | Logout | Ketuk foto profil → Logout | Kembali "Halo, Tamu", tab Peminjaman meminta login |
| 9 | Server mati | Hentikan `php artisan serve`, tarik layar | "Oops, gagal terhubung" + tombol Coba Lagi |
| 10 | Tetap login | Tutup & buka ulang aplikasi | `GET /auth/me` → tetap login |

Catatan: validasi di sisi aplikasi untuk judul/penulis/penerbit hanya memeriksa "wajib diisi", dan
tahun/stok hanya memeriksa "berupa angka", sehingga aturan rentang tetap ditegakkan Laravel (skenario 3).

## Soal nomor 2 (Tugas Akhir)

Belum dikerjakan: soal ini bergantung pada REST API Tugas Akhir milik Anda dari Modul 11 yang tidak ada pada
berkas yang diunggah. Struktur proyek ini (model → `ApiService` → Cubit → halaman) bisa dipakai sebagai
kerangka; kirimkan daftar endpoint & field API Tugas Akhir Anda bila ingin saya buatkan.
