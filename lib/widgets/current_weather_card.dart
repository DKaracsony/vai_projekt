import 'package:flutter/material.dart';

import '../models/location_model.dart';
import '../models/weather.dart';
import '../utils/weather_utils.dart';

class CurrentWeatherCard extends StatelessWidget {
  final Weather weather;
  final LocationModel location;

  const CurrentWeatherCard({
    super.key,
    required this.weather,
    required this.location,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          colors: [Color(0xFF145C8E), Color(0xFF2386B8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on_outlined, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  location.displayName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${weather.temperature.round()}°C',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 62,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                weatherIcon(weather.weatherCode),
                size: 78,
                color: Colors.white,
              ),
            ],
          ),
          Text(
            weatherDescription(weather.weatherCode),
            style: const TextStyle(color: Colors.white, fontSize: 20),
          ),
          const SizedBox(height: 24),
          const Divider(color: Colors.white38),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildMetric(
                  Icons.thermostat,
                  '${weather.feelsLike.round()} °C',
                  'Pocitovo',
                ),
              ),
              Expanded(
                child: _buildMetric(
                  Icons.water_drop_outlined,
                  '${weather.humidity} %',
                  'Vlhkosť',
                ),
              ),
              Expanded(
                child: _buildMetric(
                  Icons.air,
                  '${weather.windSpeed.round()} km/h',
                  'Vietor',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetric(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 25),
        const SizedBox(height: 8),
        Text(
          value,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }
}
