class Weather {
  const Weather({
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.weatherCode,
    required this.isDay,
    required this.observedAt,
    required this.hourlyTimes,
    required this.hourlyTemperatures,
    required this.latitude,
    required this.longitude,
  });

  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final int weatherCode;
  final int isDay;
  final String observedAt;
  final List<String> hourlyTimes;
  final List<double> hourlyTemperatures;
  final double latitude;
  final double longitude;

  factory Weather.fromJson(
    Map<String, dynamic> json, {
    required double latitude,
    required double longitude,
  }) {
    final current = json['current'];
    final hourly = json['hourly'];
    if (current is! Map<String, dynamic> || hourly is! Map<String, dynamic>) {
      throw const FormatException('Struktur data cuaca tidak sesuai.');
    }

    final times = hourly['time'];
    final temperatures = hourly['temperature_2m'];
    if (times is! List ||
        temperatures is! List ||
        times.length != temperatures.length) {
      throw const FormatException('Data prakiraan per jam tidak lengkap.');
    }

    double readDouble(String key) {
      final value = current[key];
      if (value is num) return value.toDouble();
      throw FormatException('Data $key tidak tersedia.');
    }

    int readInt(String key) {
      final value = current[key];
      if (value is num) return value.toInt();
      throw FormatException('Data $key tidak tersedia.');
    }

    final parsedTimes = times.map((e) => e.toString()).toList();
    final parsedTemperatures = temperatures.map((e) {
      if (e is num) return e.toDouble();
      throw const FormatException('Suhu prakiraan tidak valid.');
    }).toList();

    return Weather(
      temperature: readDouble('temperature_2m'),
      feelsLike: readDouble('apparent_temperature'),
      humidity: readInt('relative_humidity_2m'),
      windSpeed: readDouble('wind_speed_10m'),
      weatherCode: readInt('weather_code'),
      isDay: readInt('is_day'),
      observedAt: current['time']?.toString() ?? '-',
      hourlyTimes: parsedTimes,
      hourlyTemperatures: parsedTemperatures,
      latitude: latitude,
      longitude: longitude,
    );
  }

  String get condition {
    if (weatherCode == 0) return 'Cerah';
    if ([1, 2, 3].contains(weatherCode)) return 'Cerah Berawan';
    if ([45, 48].contains(weatherCode)) return 'Berkabut';
    if ([51, 53, 55, 56, 57].contains(weatherCode)) return 'Gerimis';
    if ([61, 63, 65, 66, 67, 80, 81, 82].contains(weatherCode)) return 'Hujan';
    if ([71, 73, 75, 77, 85, 86].contains(weatherCode)) return 'Salju';
    if ([95, 96, 99].contains(weatherCode)) return 'Badai Petir';
    return 'Kondisi tidak diketahui';
  }
}
