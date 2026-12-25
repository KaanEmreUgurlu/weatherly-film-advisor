import 'package:flutter/foundation.dart';

import '../models/weather_info.dart';
import '../services/location_service.dart';
import '../services/weather_service.dart';

enum WeatherStatus { idle, loading, loaded, error }

class WeatherProvider extends ChangeNotifier {
  final LocationService _locationService;
  final WeatherService _weatherService;

  WeatherProvider({
    required LocationService locationService,
    required WeatherService weatherService,
  })  : _locationService = locationService,
        _weatherService = weatherService;

  WeatherStatus status = WeatherStatus.idle;
  WeatherInfo? weather;
  String? errorMessage;

  Future<void> loadWeather() async {
    status = WeatherStatus.loading;
    errorMessage = null;
    notifyListeners();

    try {
      final position = await _locationService.getCurrentPosition();
      final result = await _weatherService.fetchCurrentWeather(
        latitude: position.latitude,
        longitude: position.longitude,
      );
      weather = result;
      status = WeatherStatus.loaded;
    } catch (e) {
      errorMessage = e.toString();
      status = WeatherStatus.error;
    }
    notifyListeners();
  }
}
