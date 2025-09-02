// LocationService: geolocator se permission + current position fetch karta hai

import 'package:geolocator/geolocator.dart';

class LocationService {
  Future<Position> getCurrentPosition() async {
    // Permission check
    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied) {
        throw Exception('Location permission denied');
      }
    }
    if (perm == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied');
    }
    // High accuracy position
    return Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }
}
