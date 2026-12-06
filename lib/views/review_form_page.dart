import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';

import '../controllers/nav_controller.dart';
import '../controllers/review_controller.dart';
import '../core/api_config.dart';
import '../core/app_theme.dart';
import '../core/format.dart';
import '../models/review.dart';
import 'widgets/movie_poster.dart';

/// Dipakai untuk menambah review baru (existing == null) maupun mengubah.
class ReviewFormPage extends StatefulWidget {
  final int movieId;
  final String title;
  final String? posterPath;
  final String? year;
  final Review? existing;

  const ReviewFormPage({
    super.key,
    required this.movieId,
    required this.title,
    this.posterPath,
    this.year,
    this.existing,
  });

  @override
  State<ReviewFormPage> createState() => _ReviewFormPageState();
}

class _ReviewFormPageState extends State<ReviewFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _textCtrl = TextEditingController();
  final ReviewController rc = Get.find<ReviewController>();

  double _rating = 0;
  late DateTime _date;

  bool get _isEdit => widget.existing != null;

  DateTime get _today {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _rating = (e?.rating ?? 0).clamp(0, 5).toDouble();
    _date = e?.watchedDate ?? _today;
    _textCtrl.text = e?.review ?? '';
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  InputDecoration _dec({String? hint, Widget? suffix}) {
    const errorBorder = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
      borderSide: BorderSide(color: AppColors.error, width: 1.5),
    );
    return InputDecoration(
      hintText: hint,
      suffixIcon: suffix,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      errorBorder: errorBorder,
      focusedErrorBorder: errorBorder,
      errorStyle: const TextStyle(color: AppColors.error, fontSize: 14),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final review = Review(
      id: widget.existing?.id,
      movieId: widget.movieId,
      title: widget.title,
      posterPath: widget.posterPath ?? widget.existing?.posterPath,
      rating: _rating,
      review: _textCtrl.text.trim(),
      watchedDate: _date,
    );

    final ok = _isEdit
        ? await rc.updateReview(review)
        : await rc.addReview(review);

    if (ok && mounted) {
      // Kembali ke halaman utama, lalu buka tab Diary.
      Get.until((route) => route.isFirst);
      Get.find<NavController>().goTo(1);
    }
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text,
        style: const TextStyle(color: AppColors.textMuted, fontSize: 15)),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Review' : 'Tulis Review',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.translucent,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Kartu info film
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 56,
                              height: 80,
                              child: PosterImage(
                                url: ApiConfig.posterUrl(widget.posterPath),
                                radius: 8,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  if (widget.year != null &&
                                      widget.year != '-')
                                    Text(widget.year!,
                                        style: const TextStyle(
                                            color: AppColors.textMuted,
                                            fontSize: 15)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Rating (kelipatan 0,5)
                      _label('Rating'),
                      FormField<double>(
                        initialValue: _rating,
                        validator: (v) =>
                        (v == null || v < 0.5) ? 'Rating wajib diisi' : null,
                        builder: (state) {
                          final value = state.value ?? 0;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  RatingBar.builder(
                                    initialRating: value,
                                    minRating: 0.5,
                                    allowHalfRating: true,
                                    itemCount: 5,
                                    itemSize: 40,
                                    glow: false,
                                    unratedColor: const Color(0xFF3A4252),
                                    itemBuilder: (context, _) => const Icon(
                                      Icons.star_rounded,
                                      color: AppColors.accent,
                                    ),
                                    onRatingUpdate: (r) {
                                      _rating = r;
                                      state.didChange(r);
                                    },
                                  ),
                                  const SizedBox(width: 12),
                                  if (value > 0)
                                    Text(
                                      formatRating(value),
                                      style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold),
                                    ),
                                ],
                              ),
                              if (state.hasError)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    state.errorText!,
                                    style: const TextStyle(
                                        color: AppColors.error, fontSize: 14),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 24),

                      // Tanggal tonton
                      _label('Tanggal tonton'),
                      FormField<DateTime>(
                        initialValue: _date,
                        validator: (v) => (v == null || v.isAfter(_today))
                            ? 'Pilih tanggal tonton yang valid'
                            : null,
                        builder: (state) => InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () async {
                            final current = state.value;
                            final picked = await showDatePicker(
                              context: context,
                              initialDate:
                              (current == null || current.isAfter(_today))
                                  ? _today
                                  : current,
                              firstDate: DateTime(1900),
                              lastDate: _today, // tidak boleh melebihi hari ini
                            );
                            if (picked != null) {
                              _date = picked;
                              state.didChange(picked);
                            }
                          },
                          child: InputDecorator(
                            decoration: _dec(
                              suffix: const Icon(Icons.calendar_today_outlined,
                                  size: 20, color: AppColors.textMuted),
                            ).copyWith(errorText: state.errorText),
                            child: Text(
                              state.value == null
                                  ? 'Pilih tanggal'
                                  : formatDateLong(state.value!),
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Teks review
                      _label('Review'),
                      TextFormField(
                        controller: _textCtrl,
                        minLines: 6,
                        maxLines: 8,
                        textCapitalization: TextCapitalization.sentences,
                        decoration:
                        _dec(hint: 'Tulis kesanmu tentang film ini...'),
                        validator: (v) => (v == null || v.trim().length < 10)
                            ? 'Review minimal 10 karakter'
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Obx(() => ElevatedButton(
                  onPressed: rc.isSaving.value ? null : _submit,
                  child: rc.isSaving.value
                      ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.5, color: Colors.black),
                  )
                      : const Text('Simpan'),
                )),
              ),
            ),
          ],
        ),
      ),
    );
  }
}