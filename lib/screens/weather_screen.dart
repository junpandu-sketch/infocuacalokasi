import 'package:flutter/material.dart';

import '../models/weather.dart';
import '../viewmodels/weather_view_model.dart';
import '../widgets/weather_detail_card.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key, required this.viewModel});
  final WeatherViewModel viewModel;

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  WeatherViewModel get vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    vm.addListener(_refresh);
    WidgetsBinding.instance.addPostFrameCallback((_) => vm.load());
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    vm.removeListener(_refresh);
    vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'InfoCuaca Lokasi',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: 'Perbarui cuaca',
            onPressed: vm.status == WeatherStatus.loading
                ? null
                : () => vm.load(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: _content(),
        ),
      ),
    );
  }

  Widget _content() {
    if (vm.status == WeatherStatus.loading ||
        vm.status == WeatherStatus.initial) {
      return const Center(
        key: ValueKey('loading'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 14),
            Text('Mengambil lokasi dan data cuaca...'),
          ],
        ),
      );
    }

    if (vm.status == WeatherStatus.error) {
      return Center(
        key: const ValueKey('error'),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.location_off_outlined,
                size: 58,
                color: Colors.orange,
              ),
              const SizedBox(height: 16),
              const Text(
                'Data belum dapat ditampilkan',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                vm.errorMessage ?? 'Terjadi kesalahan.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () => vm.load(),
                icon: const Icon(Icons.refresh),
                label: const Text('Coba lagi'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => vm.load(useFallback: true),
                child: const Text('Gunakan lokasi alternatif'),
              ),
            ],
          ),
        ),
      );
    }

    final weather = vm.weather!;
    return _weatherContent(weather);
  }

  Widget _weatherContent(Weather weather) {
    return ListView(
      key: const ValueKey('weather'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Text(
          vm.locationLabel,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          'Koordinat: ${weather.latitude.toStringAsFixed(4)}, ${weather.longitude.toStringAsFixed(4)}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF176B87), Color(0xFF64CCC5)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Cuaca saat ini',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    _weatherIcon(weather.weatherCode, weather.isDay),
                    color: Colors.white,
                    size: 58,
                  ),
                  const SizedBox(width: 16),
                  Text(
                    '${weather.temperature.toStringAsFixed(1)}°',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 54,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Text(
                weather.condition,
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
              const SizedBox(height: 8),
              Text(
                'Terasa seperti ${weather.feelsLike.toStringAsFixed(1)}°C',
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Detail Cuaca',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.7,
          children: [
            WeatherDetailCard(
              icon: Icons.water_drop_outlined,
              title: 'Kelembapan',
              value: '${weather.humidity}%',
            ),
            WeatherDetailCard(
              icon: Icons.air,
              title: 'Kecepatan angin',
              value: '${weather.windSpeed.toStringAsFixed(1)} km/jam',
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          'Prakiraan Suhu Per Jam',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 112,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: weather.hourlyTimes.length > 12
                ? 12
                : weather.hourlyTimes.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final time = DateTime.tryParse(weather.hourlyTimes[index]);
              final label = time == null
                  ? '--:--'
                  : '${time.hour.toString().padLeft(2, '0')}:00';
              return Container(
                width: 78,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(label, style: const TextStyle(fontSize: 12)),
                    const SizedBox(height: 8),
                    const Icon(Icons.thermostat, color: Color(0xFF176B87)),
                    Text(
                      '${weather.hourlyTemperatures[index].toStringAsFixed(0)}°',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Waktu data: ${weather.observedAt}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 6),
        const Text(
          'Sumber data: Open-Meteo',
          style: TextStyle(fontSize: 12, color: Colors.black54),
        ),
      ],
    );
  }

  IconData _weatherIcon(int code, int isDay) {
    if (code == 0) return isDay == 1 ? Icons.wb_sunny : Icons.nightlight_round;
    if ([1, 2, 3].contains(code)) return Icons.cloud;
    if ([45, 48].contains(code)) return Icons.foggy;
    if ([51, 53, 55, 61, 63, 65, 80, 81, 82].contains(code))
      return Icons.water_drop;
    if ([95, 96, 99].contains(code)) return Icons.thunderstorm;
    return Icons.cloud_queue;
  }
}
