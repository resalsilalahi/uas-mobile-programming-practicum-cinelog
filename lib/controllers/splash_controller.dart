import 'dart:async';

import 'package:get/get.dart';

import '../views/main_shell.dart';
import 'movie_controller.dart';
import 'review_controller.dart';
import 'beranda_controller.dart';

class SplashController extends GetxController {
  static const _minDuration = Duration(milliseconds: 1500);
  static const _maxWait = Duration(seconds: 6);

  @override
  void onReady() {
    super.onReady();
    _start();
  }

  Future<void> _start() async {
    final stopwatch = Stopwatch()..start();

    final movies = Get.find<MovieController>();
    final reviews = Get.find<ReviewController>();
    final beranda = Get.find<BerandaController>();

    // Tunggu data awal selesai dimuat (berhasil atau gagal), dengan batas waktu.
    await Future.wait([
      _waitUntilDone(movies.isLoading),
      _waitUntilDone(reviews.isLoading),
      _waitUntilDone(beranda.isTrendingLoading),
    ]).timeout(_maxWait, onTimeout: () => <void>[]);

    // Splash tampil minimal 1,5 detik agar animasinya sempat terlihat.
    final remaining = _minDuration - stopwatch.elapsed;
    if (!remaining.isNegative) await Future.delayed(remaining);

    // Get.off (bukan Get.to): splash dibuang dari tumpukan halaman, sehingga
    // MainShell menjadi halaman pertama dan tombol Back tidak kembali ke splash.
    Get.off(
          () => const MainShell(),
      transition: Transition.fadeIn,
      duration: const Duration(milliseconds: 400),
    );
  }

  Future<void> _waitUntilDone(RxBool loading) async {
    if (!loading.value) return;
    final done = Completer<void>();
    final worker = ever<bool>(loading, (isLoading) {
      if (!isLoading && !done.isCompleted) done.complete();
    });
    await done.future;
    worker.dispose();
  }
}