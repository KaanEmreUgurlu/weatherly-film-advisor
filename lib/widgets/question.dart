import 'package:flutter/material.dart';

import '../models/answers.dart';

/// Bir soruyu ve seçeneklerini gösterir. Seçilen cevabı `onSelected` ile
/// kendisini kullanan ekrana bildirir.
class Question<T extends AnswerOption> extends StatelessWidget {
  final String title;
  final List<T> options;
  final ValueChanged<T> onSelected;

  const Question({
    super.key,
    required this.title,
    required this.options,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final option in options)
              SizedBox(
                width: 150,
                height: 90,
                child: FilledButton.tonal(
                  onPressed: () => onSelected(option),
                  child: Text(
                    '${option.emoji}\n${option.label}',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
