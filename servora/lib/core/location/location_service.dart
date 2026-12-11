import 'package:geolocator/geolocator.dart';

/// Wraps geolocator: permission handling + current position.
class LocationService {
  LocationService._();

  static Future<LocationPermission> permission() =>
      Geolocator.checkPermission();

  /// Requests permission if needed. Returns true when location is usable.
  static Future<bool> ensurePermission() async {
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    return perm == LocationPermission.always ||
        perm == LocationPermission.whileInUse;
  }

  static Future<bool> isServiceEnabled() =>
      Geolocator.isLocationServiceEnabled();

  /// Returns (lat, lng) or null when unavailable/denied.
  static Future<({double lat, double lng})?> currentPosition() async {
    try {
      if (!await isServiceEnabled()) return null;
      if (!await ensurePermission()) return null;
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );
      return (lat: pos.latitude, lng: pos.longitude);
    } catch (_) {
      return null;
    }
  }
}
