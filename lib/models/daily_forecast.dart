class HourlyForecast {
  final DateTime time;
  final double temperature;
  final int rainProbability;
  final double windSpeed;
  final int weatherCode;

  const HourlyForecast({
    required this.time,
    required this.temperature,
    required this.rainProbability,
    required this.windSpeed,
    required this.weatherCode,
  });
}

class DailyForecast {
  final DateTime date;
  final double minTemperature;
  final double maxTemperature;
  final int rainProbability;
  final double windSpeed;
  final int weatherCode;
  final DateTime sunrise;
  final DateTime sunset;
  final List<HourlyForecast> hourlyForecasts;

  const DailyForecast({
    required this.date,
    required this.minTemperature,
    required this.maxTemperature,
    required this.rainProbability,
    required this.windSpeed,
    required this.weatherCode,
    required this.sunrise,
    required this.sunset,
    required this.hourlyForecasts,
  });

  double get averageTemperature {
    return (minTemperature + maxTemperature) / 2;
  }
}
