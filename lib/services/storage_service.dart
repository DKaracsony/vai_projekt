import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/activity.dart';
import '../models/location_model.dart';

class StorageService {
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  Future<void> saveLocations(List<LocationModel> locations) async {
    final json = jsonEncode(
      locations.map((location) {
        return location.toJson();
      }).toList(),
    );

    await _preferences.setString('saved_locations', json);
  }

  Future<List<LocationModel>> loadLocations() async {
    final json = await _preferences.getString('saved_locations');

    if (json == null) {
      return [];
    }

    final data = jsonDecode(json) as List;

    return data.map((item) {
      return LocationModel.fromJson(item as Map<String, dynamic>);
    }).toList();
  }

  Future<void> saveSelectedLocation(LocationModel location) async {
    await _preferences.setString(
      'selected_location',
      jsonEncode(location.toJson()),
    );
  }

  Future<LocationModel?> loadSelectedLocation() async {
    final json = await _preferences.getString('selected_location');

    if (json == null) {
      return null;
    }

    return LocationModel.fromJson(jsonDecode(json) as Map<String, dynamic>);
  }

  Future<void> saveActivity(Activity activity) async {
    await _preferences.setString('selected_activity', activity.name);
  }

  Future<Activity> loadActivity() async {
    final name = await _preferences.getString('selected_activity');

    return Activity.values.firstWhere(
      (activity) => activity.name == name,
      orElse: () => Activity.walking,
    );
  }

  Future<void> saveWeather(
    LocationModel location,
    Map<String, dynamic> weather,
    DateTime updatedAt,
  ) async {
    await _preferences.setString(
      'cached_weather',
      jsonEncode({
        'location': location.toJson(),
        'weather': weather,
        'updatedAt': updatedAt.toIso8601String(),
      }),
    );
  }

  Future<Map<String, dynamic>?> loadWeather() async {
    final json = await _preferences.getString('cached_weather');

    if (json == null) {
      return null;
    }

    return jsonDecode(json) as Map<String, dynamic>;
  }
}
