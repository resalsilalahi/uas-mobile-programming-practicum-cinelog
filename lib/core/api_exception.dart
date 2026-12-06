class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  /// Pesan yang ramah pengguna berdasarkan kode status HTTP.
  factory ApiException.fromStatus(int code) {
    String msg;
    if (code == 401) {
      msg = 'Akses ditolak (401). Periksa token API.';
    } else if (code == 404) {
      msg = 'Data tidak ditemukan (404).';
    } else if (code == 429) {
      msg = 'Terlalu banyak permintaan (429). Coba lagi nanti.';
    } else if (code >= 500) {
      msg = 'Server sedang bermasalah ($code).';
    } else {
      msg = 'Terjadi kesalahan (kode $code).';
    }
    return ApiException(msg, statusCode: code);
  }

  @override
  String toString() => message;
}