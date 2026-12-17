// ============================================================
// MODEL BOOK (BUKU)
// ============================================================
// Contoh JSON dari API (tabel books di Laravel):
// {
//   "id": 1,
//   "judul": "Laravel untuk Pemula",
//   "penulis": "Budi Santoso",
//   "penerbit": "Informatika",
//   "tahun_terbit": 2024,
//   "stok": 5,
//   "cover_url": "http://192.168.1.15:8000/api/books/1/cover",  <- boleh null
//   "updated_at": "2026-11-14T10:00:00.000000Z"
// }

class Book {
  final int id;
  final String judul;
  final String penulis;
  final String penerbit;
  final int tahunTerbit;
  final int stok;
  final String? coverUrl; // alamat GET /api/books/{id}/cover
  final DateTime? updatedAt;

  Book({
    required this.id,
    required this.judul,
    required this.penulis,
    required this.penerbit,
    required this.tahunTerbit,
    required this.stok,
    this.coverUrl,
    this.updatedAt,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: int.parse(json['id'].toString()),
      judul: json['judul'] ?? '',
      penulis: json['penulis'] ?? '',
      penerbit: json['penerbit'] ?? '',
      tahunTerbit: int.tryParse(json['tahun_terbit'].toString()) ?? 0,
      stok: int.tryParse(json['stok'].toString()) ?? 0,
      coverUrl: json['cover_url'],
      // tryParse: kalau gagal hasilnya null (tidak error)
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '')?.toLocal(),
    );
  }

  /// Apakah buku punya sampul?
  bool get hasCover => coverUrl != null && coverUrl!.isNotEmpty;

  /// Apakah buku masih bisa dipinjam?
  bool get isAvailable => stok > 0;

  /// URL sampul + versi, agar sampul lama tidak tertahan di cache
  /// setelah sampul diganti.
  String get coverImageUrl => '$coverUrl?v=${updatedAt?.millisecondsSinceEpoch}';
}
