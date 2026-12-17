// ============================================================
// MODEL LOAN (PEMINJAMAN)
// ============================================================
// Contoh JSON dari API (tabel loans di Laravel):
// {
//   "id": 1,
//   "book_id": 3,
//   "user_id": 2,
//   "tanggal_pinjam": "2026-11-14",
//   "tanggal_kembali": null,                 <- boleh null
//   "status": "Dipinjam",                    <- "Dipinjam" / "Dikembalikan"
//   "book": { "id": 3, "judul": "..." }      <- boleh tidak ada
// }

class Loan {
  /// Nilai status yang dipakai di API
  static const String statusDipinjam = 'Dipinjam';
  static const String statusDikembalikan = 'Dikembalikan';

  final int id;
  final int bookId;
  final int? userId; // peminjam
  final DateTime? tanggalPinjam;
  final DateTime? tanggalKembali;
  final String status;
  final String? bookTitle; // judul buku (jika API menyertakan relasi book)

  Loan({
    required this.id,
    required this.bookId,
    required this.userId,
    required this.status,
    this.tanggalPinjam,
    this.tanggalKembali,
    this.bookTitle,
  });

  factory Loan.fromJson(Map<String, dynamic> json) {
    // Relasi book (opsional) -> ambil judulnya
    String? title;
    final book = json['book'];
    if (book is Map && book['judul'] != null) {
      title = book['judul'].toString();
    } else if (json['judul'] != null) {
      title = json['judul'].toString();
    }

    return Loan(
      id: int.parse(json['id'].toString()),
      bookId: int.parse(json['book_id'].toString()),
      userId: int.tryParse(json['user_id'].toString()),
      status: (json['status'] ?? statusDipinjam).toString(),
      tanggalPinjam: _parseDate(json['tanggal_pinjam']),
      tanggalKembali: _parseDate(json['tanggal_kembali']),
      bookTitle: title,
    );
  }

  /// Apakah buku sudah dikembalikan?
  bool get isReturned => status.toLowerCase() == statusDikembalikan.toLowerCase();

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    final date = DateTime.tryParse(value.toString());
    return date != null && date.isUtc ? date.toLocal() : date;
  }
}
