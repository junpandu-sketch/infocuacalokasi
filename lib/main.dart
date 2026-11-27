import 'package:flutter/material.dart';

import 'repositories/weather_repository.dart';
import 'screens/weather_screen.dart';
import 'services/location_service.dart';
import 'services/weather_api_service.dart';
import 'viewmodels/weather_view_model.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = WeatherRepository(
    locationService: LocationService(),
    weatherApiService: WeatherApiService(),
  );
  runApp(WeatherApp(repository: repository));
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key, required this.repository});

  final WeatherRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'InfoCuaca Lokasi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF176B87),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF3F7FA),
      ),
      home: WeatherScreen(viewModel: WeatherViewModel(repository: repository)),
    );
  }
}
