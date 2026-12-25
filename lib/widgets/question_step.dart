import 'package:flutter/material.dart';

/// Tek bir soru adımını (başlık + seçenek listesi) gösteren genel amaçlı widget.
class QuestionStep<T> extends StatelessWidget {
  final String title;
  final List<T> options;
  final String Function(T) labelOf;
  final String Function(T) emojiOf;
  final ValueChanged<T> onSelected;

  const QuestionStep({
    super.key,
    required this.title,
    required this.options,
    required this.labelOf,
    required this.emojiOf,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: options.map((option) {
            return InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => onSelected(option),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(emojiOf(option), style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: 8),
                    Text(labelOf(option), style: Theme.of(context).textTheme.bodyLarge),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
