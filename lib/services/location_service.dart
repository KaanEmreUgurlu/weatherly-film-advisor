import 'package:geolocator/geolocator.dart';

class LocationServiceException implements Exception {
  final String message;
  const LocationServiceException(this.message);

  @override
  String toString() => message;
}

class LocationService {
  Future<Position> getCurrentPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationServiceException(
        'Konum servisleri kapalı. Lütfen cihazının konum ayarını aç.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw const LocationServiceException(
          'Konum izni reddedildi. Hava durumu için konum izni gerekiyor.',
        );
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationServiceException(
        'Konum izni kalıcı olarak reddedildi. Ayarlardan izin vermen gerekiyor.',
      );
    }

    try {
      // İzin penceresi cevapsız kalırsa sonsuza kadar beklememek için süre sınırı.
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
        ),
      ).timeout(const Duration(seconds: 20));
    } catch (_) {
      throw const LocationServiceException(
        'Konum alınamadı. İzin verip tekrar dene veya şehrini elle seç.',
      );
    }
  }
}
