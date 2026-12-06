class LocationModel {
  final String name;
  final String country;
  final double latitude;
  final double longitude;
  final bool isCurrentLocation;

  const LocationModel({
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
    this.isCurrentLocation = false,
  });

  String get displayName {
    if (country.isEmpty) {
      return name;
    }

    return '$name, $country';
  }

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      name: json['name'] as String,
      country: json['country'] as String? ?? '',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      isCurrentLocation: json['isCurrentLocation'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'country': country,
      'latitude': latitude,
      'longitude': longitude,
      'isCurrentLocation': isCurrentLocation,
    };
  }

  bool isSameLocation(LocationModel other) {
    return latitude == other.latitude && longitude == other.longitude;
  }
}
