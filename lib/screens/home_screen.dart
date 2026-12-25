import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/questionnaire_answers.dart';
import '../providers/recommendation_provider.dart';
import '../providers/weather_provider.dart';
import '../widgets/question_step.dart';
import '../widgets/weather_card.dart';
import 'recommendation_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _questionIndex = 0;

  @override
  void initState() {
    super.initState();
    final weatherProvider = context.read<WeatherProvider>();
    Future.microtask(() => weatherProvider.loadWeather());
  }

  void _goToStep(int index) => setState(() => _questionIndex = index);

  void _submit() {
    final weatherProvider = context.read<WeatherProvider>();
    final recommendationProvider = context.read<RecommendationProvider>();
    if (weatherProvider.weather == null) return;

    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RecommendationScreen()),
    );
    recommendationProvider.fetchRecommendations(weatherProvider.weather!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Weatherly Film Advisor')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Consumer<WeatherProvider>(
                builder: (context, weatherProvider, _) =>
                    WeatherCard(provider: weatherProvider),
              ),
              const SizedBox(height: 24),
              Consumer<WeatherProvider>(
                builder: (context, weatherProvider, _) {
                  if (weatherProvider.status != WeatherStatus.loaded) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        'Sorulara geçmek için hava durumunun yüklenmesini bekliyoruz...',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    );
                  }
                  return _buildQuestionnaire(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionnaire(BuildContext context) {
    final recommendationProvider = context.watch<RecommendationProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(3, (i) {
            final active = i == _questionIndex;
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: CircleAvatar(
                radius: 5,
                backgroundColor: active
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
            );
          }),
        ),
        const SizedBox(height: 16),
        if (_questionIndex == 0)
          QuestionStep<Mood>(
            title: 'Bugün nasıl hissediyorsun?',
            options: Mood.values,
            labelOf: (m) => m.label,
            emojiOf: (m) => m.emoji,
            onSelected: (m) {
              recommendationProvider.setMood(m);
              _goToStep(1);
            },
          )
        else if (_questionIndex == 1)
          QuestionStep<GenrePreference>(
            title: 'Ne tür bir film izlemek istersin?',
            options: GenrePreference.values,
            labelOf: (g) => g.label,
            emojiOf: (_) => '🎬',
            onSelected: (g) {
              recommendationProvider.setGenrePreference(g);
              _goToStep(2);
            },
          )
        else
          QuestionStep<Company>(
            title: 'Kimlerle izleyeceksin?',
            options: Company.values,
            labelOf: (c) => c.label,
            emojiOf: (c) => c.emoji,
            onSelected: (c) {
              recommendationProvider.setCompany(c);
              _submit();
            },
          ),
        if (_questionIndex > 0) ...[
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: () => _goToStep(_questionIndex - 1),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Geri'),
          ),
        ],
      ],
    );
  }
}
