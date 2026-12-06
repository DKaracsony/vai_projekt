import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/location_model.dart';
import '../providers/weather_provider.dart';

class LocationsScreen extends StatefulWidget {
  const LocationsScreen({super.key});

  @override
  State<LocationsScreen> createState() => _LocationsScreenState();
}

class _LocationsScreenState extends State<LocationsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _searchController = TextEditingController();

  List<LocationModel> _results = [];

  bool _isSearching = false;
  bool _hasSearched = false;
  String? _searchError;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isSearching = true;
      _hasSearched = true;
      _searchError = null;
      _results = [];
    });

    try {
      final results = await context.read<WeatherProvider>().searchLocations(
        _searchController.text.trim(),
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _results = results;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _searchError =
            'Vyhľadávanie zlyhalo. '
            'Skontrolujte internetové pripojenie.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
      }
    }
  }

  void _selectLocation(LocationModel location) {
    final provider = context.read<WeatherProvider>();

    Navigator.pop(context);

    provider.selectLocation(location);
  }

  void _useCurrentLocation() {
    final provider = context.read<WeatherProvider>();

    Navigator.pop(context);

    provider.useCurrentLocation();
  }

  Future<void> _toggleFavorite(LocationModel location) async {
    final provider = context.read<WeatherProvider>();
    final wasSaved = provider.isSaved(location);

    try {
      await provider.toggleSavedLocation(location);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              wasSaved ? 'Lokalita bola odstránená.' : 'Lokalita bola uložená.',
            ),
          ),
        );
    } catch (_) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Zmenu sa nepodarilo uložiť.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lokality'),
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
            'Kde chcete plánovať?',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Vyhľadajte mesto alebo použite '
            'aktuálnu polohu zariadenia.',
          ),
          const SizedBox(height: 24),

          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  enabled: !_isSearching,
                  decoration: const InputDecoration(
                    labelText: 'Názov mesta alebo obce',
                    hintText: 'Napríklad Nitra',
                    prefixIcon: Icon(Icons.search),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().length < 2) {
                      return 'Zadajte aspoň dva znaky.';
                    }

                    return null;
                  },
                  onFieldSubmitted: (_) {
                    if (!_isSearching) {
                      _search();
                    }
                  },
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _isSearching ? null : _search,
                  icon: const Icon(Icons.search),
                  label: const Text('Vyhľadať'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          OutlinedButton.icon(
            onPressed: _useCurrentLocation,
            icon: const Icon(Icons.my_location),
            label: const Text('Použiť aktuálnu polohu'),
          ),

          const SizedBox(height: 24),

          if (_isSearching)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            ),

          if (_searchError != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                _searchError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),

          if (_hasSearched &&
              !_isSearching &&
              _results.isEmpty &&
              _searchError == null)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Nenašli sa žiadne lokality.',
                textAlign: TextAlign.center,
              ),
            ),

          if (_results.isNotEmpty) ...[
            Text(
              'Výsledky vyhľadávania',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            for (final location in _results)
              _buildLocationCard(location, provider.isSaved(location)),

            const SizedBox(height: 24),
          ],

          Text(
            'Aktuálne vybraná lokalita',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          _buildLocationCard(
            provider.selectedLocation,
            provider.isSaved(provider.selectedLocation),
          ),

          const SizedBox(height: 24),

          Text(
            'Obľúbené lokality',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          if (provider.savedLocations.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(Icons.star_border, size: 40),
                    SizedBox(height: 12),
                    Text(
                      'Zatiaľ nemáte uložené žiadne lokality.',
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Kliknutím na hviezdičku pridáte '
                      'lokalitu medzi obľúbené.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),

          for (final location in provider.savedLocations)
            _buildLocationCard(location, true),
        ],
      ),
    );
  }

  Widget _buildLocationCard(LocationModel location, bool isSaved) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          location.isCurrentLocation
              ? Icons.my_location
              : Icons.location_on_outlined,
        ),
        title: Text(
          location.displayName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${location.latitude.toStringAsFixed(3)}, '
          '${location.longitude.toStringAsFixed(3)}',
        ),
        onTap: () {
          _selectLocation(location);
        },
        trailing: IconButton(
          tooltip: isSaved ? 'Odstrániť z obľúbených' : 'Pridať medzi obľúbené',
          onPressed: () {
            _toggleFavorite(location);
          },
          icon: Icon(
            isSaved ? Icons.star : Icons.star_border,
            color: isSaved ? Colors.amber.shade800 : null,
          ),
        ),
      ),
    );
  }
}
