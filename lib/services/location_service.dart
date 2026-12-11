import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// Cross-platform device location service using standard Geolocation API.
class LocationService {
  const LocationService();

  /// Retrieve device's current GPS / browser coordinates.
  Future<LatLng> determinePosition() async {
    final position = await determineGpsPosition();
    return LatLng(position.latitude, position.longitude);
  }

  Future<Position> determineGpsPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Layanan lokasi (GPS) pada perangkat belum aktif.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Izin akses lokasi ditolak oleh pengguna.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Izin akses lokasi diblokir permanen. Aktifkan di pengaturan browser/perangkat.',
      );
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 12),
      ),
    );
  }

  /// Safely attempts to fetch current device position without throwing exceptions.
  /// Returns null if GPS is disabled, permission denied, or request times out.
  Future<LatLng?> tryGetCurrentPosition({
    Duration timeout = const Duration(seconds: 4),
  }) async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;

      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: timeout,
        ),
      );
      return LatLng(pos.latitude, pos.longitude);
    } catch (_) {
      return null;
    }
  }
}
