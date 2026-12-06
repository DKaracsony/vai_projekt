import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/activity.dart';
import '../models/daily_forecast.dart';
import '../providers/weather_provider.dart';
import '../utils/weather_utils.dart';
import '../widgets/suitability_badge.dart';
import 'weather_details_screen.dart';

class ActivityPlannerScreen extends StatelessWidget {
  const ActivityPlannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();
    final activity = provider.selectedActivity;
    final forecasts = provider.forecasts;

    final excellentDays = forecasts.where((forecast) {
      return evaluateActivity(forecast, activity) == Suitability.excellent;
    }).toList();

    final moderateDays = forecasts.where((forecast) {
      return evaluateActivity(forecast, activity) == Suitability.moderate;
    }).toList();

    DailyForecast? bestDay;

    if (!provider.isCached) {
      if (excellentDays.isNotEmpty) {
        bestDay = excellentDays.first;
      } else if (moderateDays.isNotEmpty) {
        bestDay = moderateDays.first;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Plánovač aktivít'),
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
            'Čo máte v pláne?',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Vyberte aktivitu a zistite, '
            'ktoré dni majú najvhodnejšie počasie.',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: Activity.values.map((item) {
              return ChoiceChip(
                avatar: Icon(item.icon, size: 19),
                label: Text(item.title),
                selected: activity == item,
                onSelected: (selected) async {
                  if (!selected) {
                    return;
                  }

                  try {
                    await context.read<WeatherProvider>().selectActivity(item);
                  } catch (_) {
                    if (!context.mounted) {
                      return;
                    }

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Aktivitu sa nepodarilo uložiť.'),
                      ),
                    );
                  }
                },
              );
            }).toList(),
          ),

          const SizedBox(height: 24),

          if (provider.isCached)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Predpoveď je uložená z predchádzajúceho '
                  'načítania. Pred plánovaním ju aktualizujte.',
                ),
              ),
            )
          else if (bestDay != null)
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(activity.icon, size: 34),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Najbližší vhodný deň',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    weekdayName(bestDay.date),
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(formatDate(bestDay.date)),
                  const SizedBox(height: 12),
                  SuitabilityBadge(
                    suitability: evaluateActivity(bestDay, activity),
                  ),
                  const SizedBox(height: 12),
                  Text(activityExplanation(bestDay, activity)),
                ],
              ),
            )
          else
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'V najbližších dňoch nie sú '
                  'predpovedané vhodné podmienky '
                  'pre túto aktivitu.',
                ),
              ),
            ),

          const SizedBox(height: 24),

          Text(
            'Prehľad na 7 dní',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          for (final forecast in forecasts)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => WeatherDetailsScreen(
                        forecast: forecast,
                        location: provider.selectedLocation,
                      ),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              weekdayName(forecast.date),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          SuitabilityBadge(
                            suitability: evaluateActivity(forecast, activity),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(formatDate(forecast.date)),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 16,
                        runSpacing: 8,
                        children: [
                          _buildWeatherValue(
                            Icons.thermostat,
                            '${forecast.minTemperature.round()}°'
                            ' – '
                            '${forecast.maxTemperature.round()}°C',
                          ),
                          _buildWeatherValue(
                            Icons.water_drop_outlined,
                            '${forecast.rainProbability} %',
                          ),
                          _buildWeatherValue(
                            Icons.air,
                            '${forecast.windSpeed.round()} km/h',
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        activityExplanation(forecast, activity),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          const SizedBox(height: 16),

          const Text(
            'Odporúčania sú orientačné a vychádzajú '
            'z dennej predpovede počasia. '
            'Pred aktivitou si overte aktuálne podmienky '
            'a meteorologické výstrahy.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherValue(IconData icon, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [Icon(icon, size: 18), const SizedBox(width: 5), Text(value)],
    );
  }
}
