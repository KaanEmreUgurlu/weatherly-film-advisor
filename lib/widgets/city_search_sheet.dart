import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/city.dart';
import '../providers/weather_provider.dart';

Future<void> showCitySearch(BuildContext context) async {
  final provider = context.read<WeatherProvider>();
  final city = await showModalBottomSheet<City>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _CitySearchSheet(provider: provider),
  );
  if (city != null) await provider.selectCity(city);
}

class _CitySearchSheet extends StatefulWidget {
  final WeatherProvider provider;

  const _CitySearchSheet({required this.provider});

  @override
  State<_CitySearchSheet> createState() => _CitySearchSheetState();
}

class _CitySearchSheetState extends State<_CitySearchSheet> {
  Timer? _debounce;
  List<City> _results = [];
  String? _message = 'En az 2 harf yaz.';
  int _request = 0;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    final request = ++_request;
    final name = text.trim();
    if (name.length < 2) {
      setState(() {
        _results = [];
        _message = 'En az 2 harf yaz.';
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      var results = <City>[];
      String? message;
      try {
        results = await widget.provider.searchCities(name);
        if (results.isEmpty) message = 'Şehir bulunamadı.';
      } catch (e) {
        message = e.toString();
      }
      if (!mounted || request != _request) return;
      setState(() {
        _results = results;
        _message = message;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, media.viewInsets.bottom),
      child: SizedBox(
        height: media.size.height * 0.6,
        child: Column(
          children: [
            TextField(
              autofocus: true,
              onChanged: _onChanged,
              decoration: const InputDecoration(
                labelText: 'Şehir ara',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
            if (_message != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(_message!),
              ),
            Expanded(
              child: ListView(
                children: [
                  for (final city in _results)
                    ListTile(
                      leading: const Icon(Icons.place_outlined),
                      title: Text(city.name),
                      subtitle: Text(city.region),
                      onTap: () => Navigator.of(context).pop(city),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
