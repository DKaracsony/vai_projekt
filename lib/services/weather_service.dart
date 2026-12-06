import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/daily_forecast.dart';
import '../models/location_model.dart';

class WeatherService {
  Future<Map<String, dynamic>> fetchWeather(LocationModel location) async {
    final url = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': location.latitude.toString(),
      'longitude': location.longitude.toString(),
      'current':
          'temperature_2m,apparent_temperature,'
          'relative_humidity_2m,weather_code,wind_speed_10m',
      'daily':
          'weather_code,temperature_2m_max,'
          'temperature_2m_min,precipitation_probability_max,'
          'wind_speed_10m_max,sunrise,sunset',
      'hourly':
          'temperature_2m,precipitation_probability,'
          'wind_speed_10m,weather_code',
      'timezone': 'auto',
      'forecast_days': '7',
      'temperature_unit': 'celsius',
      'wind_speed_unit': 'kmh',
    });

    final response = await http.get(url).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Nepodarilo sa načítať počasie.');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<List<LocationModel>> searchLocations(String query) async {
    final url = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': query,
      'count': '10',
      'language': 'sk',
      'format': 'json',
    });

    final response = await http.get(url).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Vyhľadávanie lokalít zlyhalo.');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    final results = data['results'] as List? ?? [];

    return results.map((item) {
      return LocationModel.fromJson(item as Map<String, dynamic>);
    }).toList();
  }

  List<DailyForecast> parseForecast(Map<String, dynamic> data) {
    final daily = data['daily'] as Map<String, dynamic>;
    final hourly = data['hourly'] as Map<String, dynamic>;

    final hourlyForecasts = <HourlyForecast>[];

    final hourlyTimes = hourly['time'] as List;

    for (int i = 0; i < hourlyTimes.length; i++) {
      hourlyForecasts.add(
        HourlyForecast(
          time: DateTime.parse(hourlyTimes[i]),
          temperature: (hourly['temperature_2m'][i] as num).toDouble(),
          rainProbability: (hourly['precipitation_probability'][i] as num)
              .toInt(),
          windSpeed: (hourly['wind_speed_10m'][i] as num).toDouble(),
          weatherCode: (hourly['weather_code'][i] as num).toInt(),
        ),
      );
    }

    final forecasts = <DailyForecast>[];
    final dailyTimes = daily['time'] as List;

    for (int i = 0; i < dailyTimes.length; i++) {
      final date = DateTime.parse(dailyTimes[i]);

      final hours = hourlyForecasts.where((hour) {
        return hour.time.year == date.year &&
            hour.time.month == date.month &&
            hour.time.day == date.day;
      }).toList();

      forecasts.add(
        DailyForecast(
          date: date,
          minTemperature: (daily['temperature_2m_min'][i] as num).toDouble(),
          maxTemperature: (daily['temperature_2m_max'][i] as num).toDouble(),
          rainProbability: (daily['precipitation_probability_max'][i] as num)
              .toInt(),
          windSpeed: (daily['wind_speed_10m_max'][i] as num).toDouble(),
          weatherCode: (daily['weather_code'][i] as num).toInt(),
          sunrise: DateTime.parse(daily['sunrise'][i]),
          sunset: DateTime.parse(daily['sunset'][i]),
          hourlyForecasts: hours,
        ),
      );
    }

    return forecasts;
  }
}
