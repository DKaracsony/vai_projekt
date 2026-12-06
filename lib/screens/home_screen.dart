import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/weather_provider.dart';
import '../utils/weather_utils.dart';
import '../widgets/current_weather_card.dart';
import '../widgets/forecast_card.dart';
import 'activity_planner_screen.dart';
import 'locations_screen.dart';
import 'weather_details_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();
    final weather = provider.weather;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'DayPlanner',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Aktualizovať počasie',
            onPressed: provider.isLoading ? null : provider.refreshWeather,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Lokality',
            onPressed: provider.isLoading
                ? null
                : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LocationsScreen(),
                      ),
                    );
                  },
            icon: const Icon(Icons.location_city),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: provider.refreshWeather,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Text(
              'Naplánujte si svoj deň',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Počasie a odporúčania pre vaše aktivity.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),

            if (provider.isLoading)
              const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: LinearProgressIndicator(),
              ),

            if (provider.errorMessage != null)
              Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    provider.errorMessage!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ),

            if (provider.isCached)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    Icon(Icons.history),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Zobrazuje sa posledná uložená '
                        'predpoveď. Údaje nemusia byť aktuálne.',
                      ),
                    ),
                  ],
                ),
              ),

            if (weather != null)
              CurrentWeatherCard(
                weather: weather,
                location: provider.selectedLocation,
              )
            else if (!provider.isLoading)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    children: [
                      const Icon(Icons.cloud_off, size: 54),
                      const SizedBox(height: 12),
                      const Text('Počasie nie je dostupné.'),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: provider.refreshWeather,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Skúsiť znova'),
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: provider.isLoading
                        ? null
                        : provider.useCurrentLocation,
                    icon: const Icon(Icons.my_location),
                    label: const Text('Moja poloha'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: provider.isLoading
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LocationsScreen(),
                              ),
                            );
                          },
                    icon: const Icon(Icons.search),
                    label: const Text('Zmeniť mesto'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: provider.forecasts.isEmpty
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ActivityPlannerScreen(),
                          ),
                        );
                      },
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      const Icon(Icons.event_available, size: 36),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Plánovač aktivít',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Nájdite vhodný deň '
                              'pre svoju aktivitu.',
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            Text(
              'Predpoveď na 7 dní',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            for (final forecast in provider.forecasts)
              ForecastCard(
                forecast: forecast,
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
              ),

            if (provider.forecasts.isEmpty && !provider.isLoading)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Predpoveď zatiaľ nie je dostupná.',
                  textAlign: TextAlign.center,
                ),
              ),

            const SizedBox(height: 16),

            if (provider.lastUpdated != null)
              Text(
                'Posledná aktualizácia: '
                '${formatDate(provider.lastUpdated!)} '
                '${formatTime(provider.lastUpdated!)}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),

            const SizedBox(height: 5),

            Text(
              'Zdroj údajov: Open-Meteo',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
