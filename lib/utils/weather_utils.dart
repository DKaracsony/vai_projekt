import 'package:flutter/material.dart';

import '../models/activity.dart';
import '../models/daily_forecast.dart';

String weatherDescription(int code) {
  switch (code) {
    case 0:
      return 'Jasno';
    case 1:
      return 'Prevažne jasno';
    case 2:
      return 'Polooblačno';
    case 3:
      return 'Zamračené';
    case 45:
    case 48:
      return 'Hmla';
    case 51:
    case 53:
    case 55:
      return 'Mrholenie';
    case 56:
    case 57:
      return 'Mrznúce mrholenie';
    case 61:
    case 63:
    case 65:
      return 'Dážď';
    case 66:
    case 67:
      return 'Mrznúci dážď';
    case 71:
    case 73:
    case 75:
    case 77:
      return 'Sneženie';
    case 80:
    case 81:
    case 82:
      return 'Dažďové prehánky';
    case 85:
    case 86:
      return 'Snehové prehánky';
    case 95:
      return 'Búrka';
    case 96:
    case 99:
      return 'Búrka s krúpami';
    default:
      return 'Neznáme počasie';
  }
}

IconData weatherIcon(int code) {
  if (code == 0 || code == 1) {
    return Icons.wb_sunny_rounded;
  }

  if (code == 2) {
    return Icons.wb_cloudy_outlined;
  }

  if (code == 3 || code == 45 || code == 48) {
    return Icons.cloud;
  }

  if ((code >= 71 && code <= 77) || code == 85 || code == 86) {
    return Icons.ac_unit;
  }

  if (code >= 95) {
    return Icons.thunderstorm;
  }

  if ((code >= 51 && code <= 67) || (code >= 80 && code <= 82)) {
    return Icons.water_drop;
  }

  return Icons.cloud_outlined;
}

String formatDate(DateTime date) {
  return '${date.day}. ${date.month}. ${date.year}';
}

String formatTime(DateTime date) {
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');

  return '$hour:$minute';
}

String weekdayName(DateTime date) {
  const days = [
    'Pondelok',
    'Utorok',
    'Streda',
    'Štvrtok',
    'Piatok',
    'Sobota',
    'Nedeľa',
  ];

  return days[date.weekday - 1];
}

String shortWeekdayName(DateTime date) {
  const days = ['Po', 'Ut', 'St', 'Št', 'Pi', 'So', 'Ne'];

  return days[date.weekday - 1];
}

Suitability evaluateActivity(DailyForecast forecast, Activity activity) {
  final temperature = forecast.averageTemperature;

  if (forecast.weatherCode >= 95 ||
      forecast.weatherCode == 56 ||
      forecast.weatherCode == 57 ||
      forecast.weatherCode == 66 ||
      forecast.weatherCode == 67 ||
      forecast.windSpeed > 60) {
    return Suitability.poor;
  }

  if (activity.isIndoor) {
    return Suitability.excellent;
  }

  if (forecast.weatherCode == 75 || forecast.weatherCode == 86) {
    return Suitability.poor;
  }

  if (temperature < activity.minTemperature - 5 ||
      temperature > activity.maxTemperature + 5 ||
      forecast.minTemperature < activity.minTemperature - 10 ||
      forecast.maxTemperature > 40 ||
      forecast.rainProbability > activity.maxRainProbability + 30 ||
      forecast.windSpeed > activity.maxWindSpeed + 15) {
    return Suitability.poor;
  }

  if (temperature < activity.minTemperature ||
      temperature > activity.maxTemperature ||
      forecast.rainProbability > activity.maxRainProbability ||
      forecast.windSpeed > activity.maxWindSpeed) {
    return Suitability.moderate;
  }

  return Suitability.excellent;
}

String activityExplanation(DailyForecast forecast, Activity activity) {
  final suitability = evaluateActivity(forecast, activity);
  final temperature = forecast.averageTemperature;

  if (forecast.weatherCode >= 95) {
    return 'Predpovedané búrky.';
  }

  if (forecast.weatherCode == 56 ||
      forecast.weatherCode == 57 ||
      forecast.weatherCode == 66 ||
      forecast.weatherCode == 67) {
    return 'Riziko mrznúcich zrážok.';
  }

  if (forecast.windSpeed > 60) {
    return 'Predpovedaný veľmi silný vietor.';
  }

  if (activity.isIndoor) {
    return 'Aktivita v interiéri, ktorá nie je výrazne '
        'ovplyvnená počasím.';
  }

  if (forecast.weatherCode == 75 || forecast.weatherCode == 86) {
    return 'Predpovedané intenzívne sneženie.';
  }

  if (forecast.minTemperature < activity.minTemperature - 10) {
    return 'Veľmi nízka minimálna teplota.';
  }

  if (forecast.maxTemperature > 40) {
    return 'Veľmi vysoká maximálna teplota.';
  }

  if (suitability == Suitability.excellent) {
    return 'Priaznivá teplota, vietor a nízke riziko zrážok.';
  }

  final reasons = <String>[];

  if (temperature < activity.minTemperature) {
    reasons.add('nízka teplota');
  }

  if (temperature > activity.maxTemperature) {
    reasons.add('vysoká teplota');
  }

  if (forecast.rainProbability > activity.maxRainProbability) {
    reasons.add('riziko zrážok');
  }

  if (forecast.windSpeed > activity.maxWindSpeed) {
    reasons.add('silnejší vietor');
  }

  return 'Dôvod: ${reasons.join(', ')}.';
}
