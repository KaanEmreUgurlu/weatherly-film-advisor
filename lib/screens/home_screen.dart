import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/answers.dart';
import '../providers/auth_provider.dart';
import '../providers/weather_provider.dart';
import '../services/recommendation_query.dart';
import '../widgets/content_width.dart';
import '../widgets/question.dart';
import '../widgets/weather_card.dart';
import 'recommendation_screen.dart';

/// Hava durumunu gösterir ve üç soruyu sırayla sorar.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Mood? _mood;
  GenreChoice? _genre;

  /// Son cevapla öneri ekranını açar; geri dönülünce sorular baştan başlar.
  Future<void> _showRecommendations(Company company) async {
    final query = RecommendationQuery(
      mood: _mood!,
      genre: _genre!,
      company: company,
      weather: context.read<WeatherProvider>().weather!.condition,
    );
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => RecommendationScreen(query: query)),
    );
    if (!mounted) return;
    setState(() {
      _mood = null;
      _genre = null;
    });
  }

  void _goBack() => setState(() {
    if (_genre == null) _mood = null;
    _genre = null;
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final weather = context.watch<WeatherProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Merhaba ${auth.user?.name ?? ''}'),
        actions: [
          IconButton(
            tooltip: 'Çıkış yap',
            icon: const Icon(Icons.logout),
            onPressed: auth.signOut,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ContentWidth(
          maxWidth: 760,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 24,
            children: [
              const WeatherCard(),
              if (weather.weather != null) _buildQuestion(),
              if (_mood != null)
                TextButton.icon(
                  onPressed: _goBack,
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Önceki soru'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Henüz cevaplanmamış ilk soru.
  Widget _buildQuestion() {
    if (_mood == null) {
      return Question(
        title: 'Bugün nasıl hissediyorsun?',
        options: Mood.values,
        onSelected: (mood) => setState(() => _mood = mood),
      );
    }
    if (_genre == null) {
      return Question(
        title: 'Ne tür bir film izlemek istersin?',
        options: GenreChoice.values,
        onSelected: (genre) => setState(() => _genre = genre),
      );
    }
    return Question(
      title: 'Kimlerle izleyeceksin?',
      options: Company.values,
      onSelected: _showRecommendations,
    );
  }
}
