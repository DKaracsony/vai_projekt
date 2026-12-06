import 'package:flutter/material.dart';

import '../models/activity.dart';
import '../models/daily_forecast.dart';
import '../models/location_model.dart';
import '../models/weather.dart';
import '../services/location_service.dart';
import '../services/storage_service.dart';
import '../services/weather_service.dart';

class WeatherProvider extends ChangeNotifier {
  final WeatherService _weatherService = WeatherService();
  final LocationService _locationService = LocationService();
  final StorageService _storageService = StorageService();

  LocationModel _selectedLocation = const LocationModel(
    name: 'Nitra',
    country: 'Slovensko',
    latitude: 48.3064,
    longitude: 18.0764,
  );

  Weather? _weather;

  List<DailyForecast> _forecasts = [];
  List<LocationModel> _savedLocations = [];

  Activity _selectedActivity = Activity.walking;

  bool _isLoading = true;
  bool _isCached = false;

  String? _errorMessage;
  DateTime? _lastUpdated;

  LocationModel get selectedLocation => _selectedLocation;
  Weather? get weather => _weather;
  List<DailyForecast> get forecasts => List.unmodifiable(_forecasts);
  List<LocationModel> get savedLocations => List.unmodifiable(_savedLocations);

  Activity get selectedActivity => _selectedActivity;
  bool get isLoading => _isLoading;
  bool get isCached => _isCached;
  String? get errorMessage => _errorMessage;
  DateTime? get lastUpdated => _lastUpdated;

  Future<void> initialize() async {
    try {
      _savedLocations = await _storageService.loadLocations();

      _selectedActivity = await _storageService.loadActivity();

      final savedLocation = await _storageService.loadSelectedLocation();

      if (savedLocation != null) {
        _selectedLocation = savedLocation;
      }
    } catch (_) {
      _errorMessage = 'Uložené nastavenia sa nepodarilo načítať.';
    }

    if (_selectedLocation.isCurrentLocation) {
      await useCurrentLocation();
    } else {
      await loadWeather();
    }
  }

  Future<void> loadWeather() async {
    if (_isLoading && _weather != null) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _weatherService.fetchWeather(_selectedLocation);

      final weather = Weather.fromJson(data['current'] as Map<String, dynamic>);

      final forecasts = _weatherService.parseForecast(data);

      _weather = weather;
      _forecasts = forecasts;
      _lastUpdated = DateTime.now();
      _isCached = false;

      try {
        await _storageService.saveSelectedLocation(_selectedLocation);

        await _storageService.saveWeather(
          _selectedLocation,
          data,
          _lastUpdated!,
        );
      } catch (_) {
        _errorMessage = 'Počasie bolo načítané, ale uloženie zlyhalo.';
      }
    } catch (_) {
      _errorMessage =
          'Nepodarilo sa načítať počasie. '
          'Skontrolujte internetové pripojenie.';

      if (_weather != null) {
        _isCached = true;
      } else {
        await _loadCachedWeather();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadCachedWeather() async {
    try {
      final cached = await _storageService.loadWeather();

      if (cached == null) {
        return;
      }

      final location = LocationModel.fromJson(
        cached['location'] as Map<String, dynamic>,
      );

      if (!_selectedLocation.isSameLocation(location)) {
        return;
      }

      final data = cached['weather'] as Map<String, dynamic>;

      final weather = Weather.fromJson(data['current'] as Map<String, dynamic>);

      final forecasts = _weatherService.parseForecast(data);

      _weather = weather;
      _forecasts = forecasts;

      _lastUpdated = DateTime.parse(cached['updatedAt'] as String);

      _isCached = true;
    } catch (_) {
      _weather = null;
      _forecasts = [];
      _lastUpdated = null;
      _isCached = false;
    }
  }

  Future<void> selectLocation(LocationModel location) async {
    if (_isLoading) {
      return;
    }

    _selectedLocation = location;
    _weather = null;
    _forecasts = [];
    _lastUpdated = null;
    _isCached = false;

    await loadWeather();
  }

  Future<void> useCurrentLocation() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    LocationModel location;

    try {
      location = await _locationService.getCurrentLocation();
    } catch (_) {
      _errorMessage =
          'Aktuálnu polohu sa nepodarilo získať. '
          'Povoľte prístup k polohe alebo vyberte mesto.';

      if (_weather == null) {
        await _loadCachedWeather();
      }

      _isLoading = false;
      notifyListeners();

      return;
    }

    _selectedLocation = location;
    _weather = null;
    _forecasts = [];
    _lastUpdated = null;
    _isCached = false;

    await loadWeather();
  }

  Future<void> refreshWeather() async {
    if (_isLoading) {
      return;
    }

    if (_selectedLocation.isCurrentLocation) {
      await useCurrentLocation();
    } else {
      await loadWeather();
    }
  }

  Future<List<LocationModel>> searchLocations(String query) async {
    return _weatherService.searchLocations(query);
  }

  bool isSaved(LocationModel location) {
    return _savedLocations.any((item) {
      return item.isSameLocation(location);
    });
  }

  Future<void> toggleSavedLocation(LocationModel location) async {
    final previousLocations = List<LocationModel>.from(_savedLocations);

    if (isSaved(location)) {
      _savedLocations.removeWhere((item) {
        return item.isSameLocation(location);
      });
    } else {
      _savedLocations.add(location);
    }

    notifyListeners();

    try {
      await _storageService.saveLocations(_savedLocations);
    } catch (_) {
      _savedLocations = previousLocations;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> selectActivity(Activity activity) async {
    final previousActivity = _selectedActivity;

    _selectedActivity = activity;
    notifyListeners();

    try {
      await _storageService.saveActivity(activity);
    } catch (_) {
      _selectedActivity = previousActivity;
      notifyListeners();
      rethrow;
    }
  }
}
