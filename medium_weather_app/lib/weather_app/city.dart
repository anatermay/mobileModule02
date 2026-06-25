class City {
  final String name;
  final String? region;
  final String country;
  final double latitude;
  final double longitude;

  City({
    required this.name,
    this.region,
    required this.country,
    required this.latitude,
    required this.longitude,
  });

  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      name: json['name'] ?? '',
      region: json['admin1'],
      country: json['country'] ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
    );
  }

  String get fullName => '$name${region != null ? ", $region" : ""}, $country';
}
