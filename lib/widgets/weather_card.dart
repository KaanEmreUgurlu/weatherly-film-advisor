import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../providers/weather_provider.dart';
import 'city_search_sheet.dart';

/// Seçili şehrin hava durumu; yüklenirken ve hata olunca da bilgi verir.
class WeatherCard extends StatelessWidget {
  const WeatherCard({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();
    final weather = provider.weather;
    final style = TextButton.styleFrom(foregroundColor: Colors.white);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: panelDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(
            weather == null
                ? provider.error ?? 'Hava durumu alınıyor...'
                : '${weather.condition.emoji} ${weather.temperature.round()}°C '
                      '· ${weather.condition.label}',
            style: const TextStyle(color: Colors.white, fontSize: 24),
          ),
          Wrap(
            children: [
              TextButton.icon(
                style: style,
                onPressed: () => showCitySearch(context),
                icon: const Icon(Icons.place),
                label: Text('${provider.city.name} (değiştir)'),
              ),
              if (provider.error != null)
                TextButton(
                  style: style,
                  onPressed: provider.load,
                  child: const Text('Tekrar dene'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
