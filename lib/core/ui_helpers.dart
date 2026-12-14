import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'api_exception.dart';
import 'app_theme.dart';

/// Mengubah error apa pun menjadi pesan yang aman ditampilkan ke pengguna.
String errorTextOf(Object e) {
  if (e is ApiException) return e.message;
  debugPrint('Error tak terduga: $e');
  return 'Terjadi kesalahan tak terduga.';
}

void showAppSnackbar(String title, String message, {bool isError = false}) {
  Get.snackbar(
    title,
    message,
    snackPosition: SnackPosition.BOTTOM,
    margin: const EdgeInsets.all(16),
    backgroundColor: isError ? AppColors.error : AppColors.surface,
    colorText: isError ? Colors.black : AppColors.textPrimary,
  );
}

void showAboutCineLog() {
  Get.dialog(
    AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Tentang CineLog'),
      content: const Text(
        'CineLog adalah katalog film dan jurnal tontonan pribadi.\n\n'
            'This product uses the TMDB API but is not endorsed or certified by TMDB.',
        style: TextStyle(color: AppColors.textMuted, height: 1.5),
      ),
      actions: [
        TextButton(onPressed: () => Get.back(), child: const Text('Tutup')),
      ],
    ),
  );
}