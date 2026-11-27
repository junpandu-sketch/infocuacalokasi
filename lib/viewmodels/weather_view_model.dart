import 'package:flutter/foundation.dart';

import '../models/weather.dart';
import '../repositories/weather_repository.dart';
import '../services/location_service.dart';

enum WeatherStatus { initial, loading, success, error }

class WeatherViewModel extends ChangeNotifier {
  WeatherViewModel({required this.repository});
  final WeatherRepository repository;

  WeatherStatus status = WeatherStatus.initial;
  Weather? weather;
  String? errorMessage;
  String locationLabel = '';

  Future<void> load({bool useFallback = false}) async {
    status = WeatherStatus.loading;
    errorMessage = null;
    notifyListeners();

    try {
      final result = await repository.loadWeather(useFallback: useFallback);
      weather = result.weather;
      locationLabel = result.location.label;
      status = WeatherStatus.success;
    } on LocationException catch (error) {
      errorMessage = error.message;
      status = WeatherStatus.error;
    } catch (error) {
      errorMessage = error.toString().replaceFirst('WeatherApiException: ', '');
      status = WeatherStatus.error;
    }
    notifyListeners();
  }
}
