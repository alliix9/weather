import 'dart:convert';

class CityLocation {
  final String name;
  final String country;
  final String? region;
  final double lat;
  final double lon;
  final bool isFavorite;
  final double? currentTempC;
  final String? conditionText;

  CityLocation({
    required this.name,
    required this.country,
    this.region,
    required this.lat,
    required this.lon,
    this.isFavorite = false,
    this.currentTempC,
    this.conditionText,
  });

  CityLocation copyWith({
    String? name,
    String? country,
    String? region,
    double? lat,
    double? lon,
    bool? isFavorite,
    double? currentTempC,
    String? conditionText,
  }) {
    return CityLocation(
      name: name ?? this.name,
      country: country ?? this.country,
      region: region ?? this.region,
      lat: lat ?? this.lat,
      lon: lon ?? this.lon,
      isFavorite: isFavorite ?? this.isFavorite,
      currentTempC: currentTempC ?? this.currentTempC,
      conditionText: conditionText ?? this.conditionText,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'country': country,
      'region': region,
      'lat': lat,
      'lon': lon,
      'isFavorite': isFavorite,
      'currentTempC': currentTempC,
      'conditionText': conditionText,
    };
  }

  factory CityLocation.fromMap(Map<String, dynamic> map) {
    return CityLocation(
      name: map['name'] ?? '',
      country: map['country'] ?? '',
      region: map['region'],
      lat: (map['lat'] as num).toDouble(),
      lon: (map['lon'] as num).toDouble(),
      isFavorite: map['isFavorite'] ?? false,
      currentTempC: (map['currentTempC'] as num?)?.toDouble(),
      conditionText: map['conditionText'],
    );
  }

  String toJson() => json.encode(toMap());

  factory CityLocation.fromJson(String source) =>
      CityLocation.fromMap(json.decode(source));
}
