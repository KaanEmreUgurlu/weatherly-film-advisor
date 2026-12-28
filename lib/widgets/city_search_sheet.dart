import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/city.dart';
import '../providers/weather_provider.dart';

/// Şehir arama penceresini açar, seçilen şehrin havasını yükler.
Future<void> showCitySearch(BuildContext context) async {
  final provider = context.read<WeatherProvider>();
  final city = await showModalBottomSheet<City>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _CitySearchSheet(provider.searchCities),
  );
  if (city != null) await provider.selectCity(city);
}

class _CitySearchSheet extends StatefulWidget {
  final Future<List<City>> Function(String name) search;

  const _CitySearchSheet(this.search);

  @override
  State<_CitySearchSheet> createState() => _CitySearchSheetState();
}

class _CitySearchSheetState extends State<_CitySearchSheet> {
  List<City> _cities = [];
  String _message = 'Şehir adını yazıp klavyeden ara.';

  Future<void> _search(String name) async {
    var cities = <City>[];
    var message = '';
    try {
      cities = await widget.search(name.trim());
      if (cities.isEmpty) message = 'Şehir bulunamadı.';
    } catch (e) {
      message = '$e';
    }
    if (!mounted) return;
    setState(() {
      _cities = cities;
      _message = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          TextField(
            autofocus: true,
            textInputAction: TextInputAction.search,
            onSubmitted: _search,
            decoration: const InputDecoration(
              labelText: 'Şehir ara',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 12),
          Text(_message),
          Expanded(
            child: ListView(
              children: [
                for (final city in _cities)
                  ListTile(
                    title: Text(city.name),
                    subtitle: Text(city.region),
                    onTap: () => Navigator.of(context).pop(city),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
