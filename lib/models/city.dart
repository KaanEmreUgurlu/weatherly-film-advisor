class City {
  final String name;
  final String region;
  final double latitude;
  final double longitude;

  const City({
    required this.name,
    required this.region,
    required this.latitude,
    required this.longitude,
  });

  factory City.fromJson(Map<String, dynamic> json) {
    final region = json['region'] as String? ??
        [json['admin1'], json['country']]
            .whereType<String>()
            .where((e) => e.isNotEmpty)
            .join(', ');
    return City(
      name: json['name'] as String,
      region: region,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'region': region,
        'latitude': latitude,
        'longitude': longitude,
      };
}
