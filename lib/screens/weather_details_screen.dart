import 'package:flutter/material.dart';

import '../models/daily_forecast.dart';
import '../models/location_model.dart';
import '../utils/weather_utils.dart';

class WeatherDetailsScreen extends StatelessWidget {
  final DailyForecast forecast;
  final LocationModel location;

  const WeatherDetailsScreen({
    super.key,
    required this.forecast,
    required this.location,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail predpovede'),
        leading: IconButton(
          tooltip: 'Späť',
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            weekdayName(forecast.date),
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            '${formatDate(forecast.date)} • '
            '${location.displayName}',
          ),
          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                Icon(
                  weatherIcon(forecast.weatherCode),
                  size: 80,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 12),
                Text(
                  weatherDescription(forecast.weatherCode),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${forecast.maxTemperature.round()} °C',
                  style: const TextStyle(
                    fontSize: 44,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Minimálna teplota: '
                  '${forecast.minTemperature.round()} °C',
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: _buildInfoCard(
                  context,
                  Icons.water_drop_outlined,
                  'Pravdepodobnosť zrážok',
                  '${forecast.rainProbability} %',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildInfoCard(
                  context,
                  Icons.air,
                  'Maximálny vietor',
                  '${forecast.windSpeed.round()} km/h',
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: _buildInfoCard(
                  context,
                  Icons.wb_twilight,
                  'Východ slnka',
                  formatTime(forecast.sunrise),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildInfoCard(
                  context,
                  Icons.nights_stay_outlined,
                  'Západ slnka',
                  formatTime(forecast.sunset),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          Text(
            'Hodinová predpoveď',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          for (final hour in forecast.hourlyForecasts)
            Card(
              margin: const EdgeInsets.only(bottom: 6),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        formatTime(hour.time),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Icon(
                      weatherIcon(hour.weatherCode),
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${hour.temperature.round()} °C',
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '${hour.rainProbability} %',
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '${hour.windSpeed.round()} km/h',
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 12),

          const Text(
            'Hodinové údaje: teplota, '
            'pravdepodobnosť zrážok a rýchlosť vetra.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12),
          ),

          const SizedBox(height: 12),

          OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: const Icon(Icons.arrow_back),
            label: const Text('Späť na predpoveď'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 30, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 8),
            Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
