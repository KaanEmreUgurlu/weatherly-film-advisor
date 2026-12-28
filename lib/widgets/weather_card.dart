import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/weather_info.dart';
import '../providers/weather_provider.dart';
import 'city_search_sheet.dart';

class WeatherCard extends StatelessWidget {
  final WeatherProvider provider;

  const WeatherCard({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final weather = provider.status == WeatherStatus.loaded
        ? provider.weather
        : null;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppTheme.weatherGradient(
            weather?.condition,
            weather?.isDay ?? true,
          ),
        ),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildContent(weather),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _action(
                  Icons.location_city,
                  'Şehir seç',
                  () => showCitySearch(context),
                ),
                if (provider.city != null)
                  _action(
                    Icons.my_location,
                    'Konumumu kullan',
                    provider.useDeviceLocation,
                  ),
                if (provider.status == WeatherStatus.error)
                  _action(Icons.refresh, 'Tekrar dene', provider.loadWeather),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _action(IconData icon, String label, VoidCallback onPressed) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: Colors.white54),
      ),
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
    );
  }

  Widget _buildContent(WeatherInfo? weather) {
    if (weather != null) {
      return Row(
        children: [
          Text(weather.condition.emoji, style: const TextStyle(fontSize: 56)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${weather.temperatureC.round()}°C · ${weather.condition.label}',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(provider.locationName),
              ],
            ),
          ),
        ],
      );
    }

    if (provider.status == WeatherStatus.error) {
      return Row(
        children: [
          const Icon(Icons.cloud_off, color: Colors.white),
          const SizedBox(width: 12),
          Expanded(
            child: Text(provider.errorMessage ?? 'Hava durumu alınamadı.'),
          ),
        ],
      );
    }

    return const Row(
      children: [
        SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: Colors.white,
          ),
        ),
        SizedBox(width: 16),
        Expanded(child: Text('Bugünkü hava durumu alınıyor...')),
      ],
    );
  }
}
