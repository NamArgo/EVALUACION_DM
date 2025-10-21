import 'package:flutter/material.dart';
import '../models/weather.dart';

class CityCard extends StatelessWidget {
  final Weather weather;
  const CityCard({super.key, required this.weather});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      child: SizedBox(
        width: 200,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Text(
                weather.cityName,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text('${weather.temperature} °C'),
              const SizedBox(height: 8),
              Text(weather.description),
            ],
          ),
        ),
      ),
    );
  }
}
