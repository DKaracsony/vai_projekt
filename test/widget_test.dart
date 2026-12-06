import 'package:flutter_test/flutter_test.dart';

import 'package:vai_projekt/models/activity.dart';
import 'package:vai_projekt/models/daily_forecast.dart';
import 'package:vai_projekt/utils/weather_utils.dart';

DailyForecast createForecast({
  required double minTemperature,
  required double maxTemperature,
  required int rainProbability,
  required double windSpeed,
  int weatherCode = 0,
}) {
  return DailyForecast(
    date: DateTime(2026, 12, 6),
    minTemperature: minTemperature,
    maxTemperature: maxTemperature,
    rainProbability: rainProbability,
    windSpeed: windSpeed,
    weatherCode: weatherCode,
    sunrise: DateTime(2026, 12, 6, 7),
    sunset: DateTime(2026, 12, 6, 16),
    hourlyForecasts: [],
  );
}

void main() {
  test('Priaznivé podmienky pre zimnú prechádzku', () {
    final forecast = createForecast(
      minTemperature: -5,
      maxTemperature: 2,
      rainProbability: 10,
      windSpeed: 10,
    );

    expect(
      evaluateActivity(forecast, Activity.winterWalking),
      Suitability.excellent,
    );
  });

  test('Nakupovanie je vhodné aj počas dažďa', () {
    final forecast = createForecast(
      minTemperature: -3,
      maxTemperature: 4,
      rainProbability: 90,
      windSpeed: 15,
      weatherCode: 63,
    );

    expect(
      evaluateActivity(forecast, Activity.shopping),
      Suitability.excellent,
    );
  });

  test('Zimná turistika počas horúceho dňa je nevhodná', () {
    final forecast = createForecast(
      minTemperature: 20,
      maxTemperature: 30,
      rainProbability: 5,
      windSpeed: 10,
    );

    expect(evaluateActivity(forecast, Activity.winterHiking), Suitability.poor);
  });
}
