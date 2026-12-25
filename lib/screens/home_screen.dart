import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/questionnaire_answers.dart';
import '../providers/recommendation_provider.dart';
import '../providers/weather_provider.dart';
import '../widgets/content_width.dart';
import '../widgets/question_step.dart';
import '../widgets/weather_card.dart';
import 'recommendation_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    final weatherProvider = context.read<WeatherProvider>();
    Future.microtask(weatherProvider.loadWeather);
  }

  void _submit(Company company) {
    final weather = context.read<WeatherProvider>().weather;
    final recommendations = context.read<RecommendationProvider>()
      ..setCompany(company);
    if (weather == null || !recommendations.hasAllAnswers) return;

    recommendations.fetchRecommendations(weather);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RecommendationScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final weather = context.watch<WeatherProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Weatherly Film Advisor')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ContentWidth(
          maxWidth: 760,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WeatherCard(provider: weather),
              const SizedBox(height: 28),
              if (weather.status == WeatherStatus.loaded)
                _buildQuestionnaire(context)
              else
                Text(
                  'Hava durumu gelince sorular burada görünecek. '
                  'Konum paylaşmak istemezsen şehrini elle seçebilirsin.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionnaire(BuildContext context) {
    final provider = context.watch<RecommendationProvider>();
    final colors = Theme.of(context).colorScheme;

    final question = switch (provider.step) {
      0 => QuestionStep<Mood>(
          key: const ValueKey(0),
          title: 'Bugün nasıl hissediyorsun?',
          options: Mood.values,
          selected: provider.mood,
          labelOf: (m) => m.label,
          emojiOf: (m) => m.emoji,
          onSelected: provider.setMood,
        ),
      1 => QuestionStep<GenrePreference>(
          key: const ValueKey(1),
          title: 'Ne tür bir film izlemek istersin?',
          options: GenrePreference.values,
          selected: provider.genrePreference,
          labelOf: (g) => g.label,
          emojiOf: (g) => g.emoji,
          onSelected: provider.setGenrePreference,
        ),
      _ => QuestionStep<Company>(
          key: const ValueKey(2),
          title: 'Kimlerle izleyeceksin?',
          options: Company.values,
          selected: provider.company,
          labelOf: (c) => c.label,
          emojiOf: (c) => c.emoji,
          onSelected: _submit,
        ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: (provider.step + 1) / RecommendationProvider.questionCount,
            minHeight: 6,
            backgroundColor: colors.surfaceContainerHighest,
          ),
        ),
        const SizedBox(height: 20),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: question,
        ),
        if (provider.step > 0) ...[
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: provider.previousStep,
            icon: const Icon(Icons.arrow_back),
            label: const Text('Geri'),
          ),
        ],
      ],
    );
  }
}
