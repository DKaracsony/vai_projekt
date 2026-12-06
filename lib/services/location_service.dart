import 'package:location/location.dart';

import '../models/location_model.dart';

class LocationService {
  final Location _location = Location();

  Future<LocationModel> getCurrentLocation() async {
    bool serviceEnabled = await _location.serviceEnabled();

    if (!serviceEnabled) {
      serviceEnabled = await _location.requestService();

      if (!serviceEnabled) {
        throw Exception('Polohové služby nie sú zapnuté.');
      }
    }

    PermissionStatus permission = await _location.hasPermission();

    if (permission == PermissionStatus.denied) {
      permission = await _location.requestPermission();
    }

    if (permission != PermissionStatus.granted &&
        permission != PermissionStatus.grantedLimited) {
      throw Exception('Prístup k polohe nebol povolený.');
    }

    final locationData = await _location.getLocation().timeout(
      const Duration(seconds: 15),
    );

    return LocationModel(
      name: 'Aktuálna poloha',
      country: '',
      latitude: locationData.latitude,
      longitude: locationData.longitude,
      isCurrentLocation: true,
    );
  }
}
