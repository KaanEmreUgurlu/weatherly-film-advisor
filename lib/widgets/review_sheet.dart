import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/utils/validators.dart';
import '../models/movie.dart';
import '../models/movie_review.dart';
import '../providers/review_provider.dart';

/// Puan ve not formunu açar. Kaydedildiğinde veya silindiğinde gösterilecek
/// mesajı döndürür; vazgeçilirse null döner.
Future<String?> showReviewSheet(BuildContext context, Movie movie) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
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
  late final MovieReview? _existing;
  late final TextEditingController _note;
  int? _rating;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _existing = context.read<ReviewProvider>().reviewOf(widget.movie.id);
    _rating = _existing?.rating;
    _note = TextEditingController(text: _existing?.note);
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final reviews = context.read<ReviewProvider>();
    await _run(
      () => reviews.save(
        MovieReview(
          movie: widget.movie,
          rating: _rating!,
          note: _note.text.trim(),
        ),
      ),
      _existing == null ? 'Puanın kaydedildi.' : 'Puanın güncellendi.',
    );
  }

  Future<void> _delete() async {
    final reviews = context.read<ReviewProvider>();
    await _run(() => reviews.delete(widget.movie.id), 'Puanın silindi.');
  }

  /// İşlem başarılıysa formu kapatır, değilse hatayı formda gösterir.
  Future<void> _run(Future<void> Function() action, String message) async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await action();
      if (mounted) Navigator.of(context).pop(message);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.movie.title, style: text.titleLarge),
            const SizedBox(height: 16),
            FormField<int>(
              initialValue: _rating,
              validator: Validators.rating,
              // Puan seçilince hata yazısı hemen kalksın.
              autovalidateMode: AutovalidateMode.onUserInteraction,
              builder: (field) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Puanın'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (var i = 1; i <= MovieReview.maxRating; i++)
                        ChoiceChip(
                          label: Text('$i'),
                          showCheckmark: false,
                          selected: field.value == i,
                          onSelected: (_) {
                            _rating = i;
                            field.didChange(i);
                          },
                        ),
                    ],
                  ),
                  if (field.hasError)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        field.errorText!,
                        style: text.bodySmall?.copyWith(color: colors.error),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _note,
              validator: Validators.note,
              maxLength: Validators.maxNoteLength,
              minLines: 3,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Notun (isteğe bağlı)',
                alignLabelWithHint: true,
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!, style: TextStyle(color: colors.error)),
              ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_existing == null ? 'Kaydet' : 'Güncelle'),
            ),
            if (_existing != null)
              TextButton.icon(
                onPressed: _saving ? null : _delete,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Puanımı sil'),
                style: TextButton.styleFrom(foregroundColor: colors.error),
              ),
          ],
        ),
      ),
    );
  }
}
