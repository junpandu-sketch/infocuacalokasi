import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather.dart';

class WeatherApiService {
  WeatherApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<Weather> fetchWeather({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'current': 'temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m,is_day',
      'hourly': 'temperature_2m',
      'forecast_days': '1',
      'timezone': 'auto',
    });

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw WeatherApiException(
          'Server cuaca memberikan respons ${response.statusCode}. Silakan coba lagi.',
        );
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Format respons API tidak sesuai.');
      }
      return Weather.fromJson(
        decoded,
        latitude: latitude,
        longitude: longitude,
      );
    } on TimeoutException {
      throw const WeatherApiException(
        'Permintaan terlalu lama. Periksa koneksi internet dan coba lagi.',
      );
    } on http.ClientException {
      throw const WeatherApiException(
        'Tidak dapat terhubung ke layanan cuaca. Periksa koneksi internet.',
      );
    } on FormatException catch (error) {
      throw WeatherApiException(
        'Data dari API tidak dapat dibaca: ${error.message}',
      );
    }
  }

  void dispose() => _client.close();
}

class WeatherApiException implements Exception {
  const WeatherApiException(this.message);
  final String message;

  @override
  String toString() => message;
}
