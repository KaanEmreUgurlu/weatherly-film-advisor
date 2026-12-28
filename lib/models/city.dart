class City {
  final String name;
  final String region;
  final double latitude;
  final double longitude;

  const City(this.name, this.region, this.latitude, this.longitude);

  factory City.fromJson(Map<String, dynamic> json) => City(
    json['name'] as String,
    [json['admin1'], json['country']].whereType<String>().join(', '),
    (json['latitude'] as num).toDouble(),
    (json['longitude'] as num).toDouble(),
  );
}
