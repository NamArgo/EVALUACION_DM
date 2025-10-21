import 'package:flutter/material.dart';

class WeatherTile extends StatelessWidget {
  final String title;
  final String value;

  const WeatherTile({super.key, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Center(
        child: ListTile(
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(value),
        ),
      ),
    );
  }
}
