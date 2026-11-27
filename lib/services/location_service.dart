import 'package:geolocator/geolocator.dart';

class DeviceLocation {
  const DeviceLocation({
    required this.latitude,
    required this.longitude,
    required this.label,
  });

  final double latitude;
  final double longitude;
  final String label;
}

class LocationService {
  // Lokasi alternatif umum apabila pengguna menolak izin GPS.
  static const fallbackLocation = DeviceLocation(
    latitude: -8.4095,
    longitude: 115.1889,
    label: 'Denpasar, Bali (lokasi alternatif)',
  );

  Future<DeviceLocation> getCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationException(
        'Layanan lokasi perangkat belum aktif. Aktifkan GPS atau gunakan lokasi alternatif.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const LocationException(
        'Izin lokasi tidak diberikan. Anda dapat mencoba lagi atau memakai lokasi alternatif.',
      );
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 20),
        ),
      );
      return DeviceLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        label: 'Lokasi perangkat',
      );
    } catch (error) {
      if (error is LocationException) rethrow;
      throw const LocationException(
        'Lokasi perangkat tidak berhasil diperoleh. Periksa izin dan koneksi lokasi.',
      );
    }
  }
}

class LocationException implements Exception {
  const LocationException(this.message);
  final String message;

  @override
  String toString() => message;
}
