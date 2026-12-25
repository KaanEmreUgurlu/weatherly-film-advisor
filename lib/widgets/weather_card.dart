import 'package:flutter/material.dart';

import '../models/weather_info.dart';
import '../providers/weather_provider.dart';

class WeatherCard extends StatelessWidget {
  final WeatherProvider provider;

  const WeatherCard({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: _buildContent(context),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    switch (provider.status) {
      case WeatherStatus.idle:
      case WeatherStatus.loading:
        return const Row(
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            SizedBox(width: 16),
            Text('Bugünkü hava durumu alınıyor...'),
          ],
        );
      case WeatherStatus.error:
        return Row(
          children: [
            const Icon(Icons.cloud_off, color: Colors.redAccent),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                provider.errorMessage ?? 'Hava durumu alınamadı.',
                style: const TextStyle(color: Colors.redAccent),
              ),
            ),
            TextButton(
              onPressed: () => provider.loadWeather(),
              child: const Text('Tekrar dene'),
            ),
          ],
        );
      case WeatherStatus.loaded:
        final weather = provider.weather!;
        return Row(
          children: [
            Text(weather.condition.emoji, style: const TextStyle(fontSize: 40)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${weather.temperatureC.round()}°C · ${weather.condition.label}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Bugünün havasına göre sana özel film önerileri hazırlayacağız.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        );
    }
  }
}
