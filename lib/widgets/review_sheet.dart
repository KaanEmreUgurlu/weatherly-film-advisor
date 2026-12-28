import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/validators.dart';
import '../models/movie.dart';
import '../models/movie_review.dart';
import '../providers/review_provider.dart';

/// Puan ve not formunu açar. Kaydedilince veya silinince gösterilecek mesajı
/// döndürür; vazgeçilirse null döner.
Future<String?> showReviewSheet(BuildContext context, Movie movie) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ReviewSheet(movie: movie),
    );

class ReviewSheet extends StatefulWidget {
  final Movie movie;

  const ReviewSheet({super.key, required this.movie});

  @override
  State<ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<ReviewSheet> {
  final _formKey = GlobalKey<FormState>();
  final _note = TextEditingController();
  MovieReview? _existing;
  int? _rating;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _existing = context.read<ReviewProvider>().reviewOf(widget.movie);
    _rating = _existing?.rating;
    _note.text = _existing?.note ?? '';
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final review = MovieReview(
      movie: widget.movie,
      rating: _rating!,
      note: _note.text.trim(),
    );
    _run(
      () => context.read<ReviewProvider>().save(review),
      'Puanın kaydedildi.',
    );
  }

  void _delete() => _run(
    () => context.read<ReviewProvider>().delete(widget.movie),
    'Puanın silindi.',
  );

  /// İşlem başarılıysa formu kapatır, değilse hatayı formda gösterir.
  Future<void> _run(Future<void> Function() action, String message) async {
    setState(() => _saving = true);
    try {
      await action();
      if (mounted) Navigator.of(context).pop(message);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = '$e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Klavye açılınca form onun üstünde kalsın.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + keyboard),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            DropdownButtonFormField<int>(
              initialValue: _rating,
              validator: Validators.rating,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration: const InputDecoration(labelText: 'Puanın'),
              items: [
                for (var i = 10; i >= 1; i--)
                  DropdownMenuItem(value: i, child: Text('$i / 10')),
              ],
              onChanged: (value) => _rating = value,
            ),
            TextFormField(
              controller: _note,
              maxLength: 500,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notun (isteğe bağlı)',
              ),
            ),
            if (_error != null) Text(_error!),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_existing == null ? 'Kaydet' : 'Güncelle'),
            ),
            if (_existing != null)
              TextButton(
                onPressed: _saving ? null : _delete,
                child: const Text('Puanımı sil'),
              ),
          ],
        ),
      ),
    );
  }
}
