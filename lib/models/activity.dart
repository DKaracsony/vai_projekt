import 'package:flutter/material.dart';

enum Activity {
  running,
  cycling,
  hiking,
  walking,
  carWashing,
  gardening,
  winterHiking,
  winterWalking,
  photography,
  sightseeing,
  shopping,
}

enum Suitability { excellent, moderate, poor }

extension ActivityInfo on Activity {
  String get title {
    switch (this) {
      case Activity.running:
        return 'Beh';
      case Activity.cycling:
        return 'Cyklistika';
      case Activity.hiking:
        return 'Turistika';
      case Activity.walking:
        return 'Prechádzka';
      case Activity.carWashing:
        return 'Umývanie auta';
      case Activity.gardening:
        return 'Záhradkárčenie';
      case Activity.winterHiking:
        return 'Zimná turistika';
      case Activity.winterWalking:
        return 'Zimná prechádzka';
      case Activity.photography:
        return 'Fotografovanie';
      case Activity.sightseeing:
        return 'Prehliadka mesta';
      case Activity.shopping:
        return 'Nakupovanie';
    }
  }

  IconData get icon {
    switch (this) {
      case Activity.running:
        return Icons.directions_run;
      case Activity.cycling:
        return Icons.directions_bike;
      case Activity.hiking:
        return Icons.hiking;
      case Activity.walking:
        return Icons.directions_walk;
      case Activity.carWashing:
        return Icons.local_car_wash;
      case Activity.gardening:
        return Icons.yard;
      case Activity.winterHiking:
        return Icons.terrain;
      case Activity.winterWalking:
        return Icons.ac_unit;
      case Activity.photography:
        return Icons.photo_camera_outlined;
      case Activity.sightseeing:
        return Icons.location_city;
      case Activity.shopping:
        return Icons.shopping_bag_outlined;
    }
  }

  bool get isIndoor {
    return this == Activity.shopping;
  }

  double get minTemperature {
    switch (this) {
      case Activity.running:
        return 5;
      case Activity.cycling:
        return 10;
      case Activity.hiking:
        return 5;
      case Activity.walking:
        return 0;
      case Activity.carWashing:
        return 5;
      case Activity.gardening:
        return 10;
      case Activity.winterHiking:
        return -5;
      case Activity.winterWalking:
        return -10;
      case Activity.photography:
        return -5;
      case Activity.sightseeing:
        return -5;
      case Activity.shopping:
        return -50;
    }
  }

  double get maxTemperature {
    switch (this) {
      case Activity.running:
        return 25;
      case Activity.cycling:
        return 28;
      case Activity.hiking:
        return 28;
      case Activity.walking:
        return 30;
      case Activity.carWashing:
        return 30;
      case Activity.gardening:
        return 30;
      case Activity.winterHiking:
        return 8;
      case Activity.winterWalking:
        return 10;
      case Activity.photography:
        return 35;
      case Activity.sightseeing:
        return 30;
      case Activity.shopping:
        return 50;
    }
  }

  int get maxRainProbability {
    switch (this) {
      case Activity.running:
        return 30;
      case Activity.cycling:
        return 25;
      case Activity.hiking:
        return 25;
      case Activity.walking:
        return 40;
      case Activity.carWashing:
        return 10;
      case Activity.gardening:
        return 30;
      case Activity.winterHiking:
        return 40;
      case Activity.winterWalking:
        return 50;
      case Activity.photography:
        return 30;
      case Activity.sightseeing:
        return 40;
      case Activity.shopping:
        return 100;
    }
  }

  double get maxWindSpeed {
    switch (this) {
      case Activity.running:
        return 25;
      case Activity.cycling:
        return 20;
      case Activity.hiking:
        return 25;
      case Activity.walking:
        return 30;
      case Activity.carWashing:
        return 30;
      case Activity.gardening:
        return 25;
      case Activity.winterHiking:
        return 20;
      case Activity.winterWalking:
        return 30;
      case Activity.photography:
        return 25;
      case Activity.sightseeing:
        return 30;
      case Activity.shopping:
        return 100;
    }
  }
}

extension SuitabilityInfo on Suitability {
  String get title {
    switch (this) {
      case Suitability.excellent:
        return 'Výborné';
      case Suitability.moderate:
        return 'Prijateľné';
      case Suitability.poor:
        return 'Nevhodné';
    }
  }

  Color get color {
    switch (this) {
      case Suitability.excellent:
        return const Color(0xFF16834A);
      case Suitability.moderate:
        return const Color(0xFFB36B00);
      case Suitability.poor:
        return const Color(0xFFC62828);
    }
  }

  IconData get icon {
    switch (this) {
      case Suitability.excellent:
        return Icons.check_circle_outline;
      case Suitability.moderate:
        return Icons.info_outline;
      case Suitability.poor:
        return Icons.cancel_outlined;
    }
  }
}
