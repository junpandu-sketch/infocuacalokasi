import '../models/weather.dart';
import '../services/location_service.dart';
import '../services/weather_api_service.dart';

class WeatherResult {
  const WeatherResult({required this.weather, required this.location});
  final Weather weather;
  final DeviceLocation location;
}

class WeatherRepository {
  WeatherRepository({
    required this.locationService,
    required this.weatherApiService,
  });

  final LocationService locationService;
  final WeatherApiService weatherApiService;

  Future<WeatherResult> loadWeather({bool useFallback = false}) async {
    final location = useFallback
        ? LocationService.fallbackLocation
        : await locationService.getCurrentLocation();

    final weather = await weatherApiService.fetchWeather(
      latitude: location.latitude,
      longitude: location.longitude,
    );
    return WeatherResult(weather: weather, location: location);
  }
}
