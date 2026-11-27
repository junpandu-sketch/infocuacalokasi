import 'package:flutter_test/flutter_test.dart';
import 'package:info_cuaca_lokasi/models/weather.dart';

void main() {
  group('Weather.fromJson', () {
    test('membaca data cuaca dan prakiraan dari JSON', () {
      final json = <String, dynamic>{
        'current': {
          'time': '2026-11-20T10:00',
          'temperature_2m': 29.5,
          'apparent_temperature': 33.0,
          'relative_humidity_2m': 78,
          'wind_speed_10m': 8.2,
          'weather_code': 3,
          'is_day': 1,
        },
        'hourly': {
          'time': ['2026-11-20T10:00', '2026-11-20T11:00'],
          'temperature_2m': [29.5, 30.1],
        },
      };

      final weather = Weather.fromJson(json, latitude: -8.4, longitude: 115.2);

      expect(weather.temperature, 29.5);
      expect(weather.humidity, 78);
      expect(weather.condition, 'Cerah Berawan');
      expect(weather.hourlyTemperatures, [29.5, 30.1]);
      expect(weather.latitude, -8.4);
    });

    test('menolak struktur JSON yang tidak lengkap', () {
      expect(
        () => Weather.fromJson({}, latitude: 0, longitude: 0),
        throwsFormatException,
      );
    });
  });
}
