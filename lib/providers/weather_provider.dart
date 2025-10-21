import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/weather.dart';

class WeatherProvider extends ChangeNotifier {
  final String _apiKey = "54455e1b862a71e998c1c500dab05aef"; // 🔑 Tu API Key
  Weather? currentWeather;
  String selectedCity = "La Paz";
  bool loading = false;
  String? error;

  final List<Weather> favorites = [];

  // Buscar clima por ciudad
  Future<void> searchCity(String city) async {
    if (city.isEmpty) {
      error = "El nombre de la ciudad no puede estar vacío.";
      notifyListeners();
      return;
    }

    loading = true;
    error = null;
    notifyListeners();

    final uri = Uri.https('api.openweathermap.org', '/data/2.5/weather', {
      'q': city,
      'appid': _apiKey,
      'units': 'metric',
      'lang': 'es',
    });

    try {
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        currentWeather = Weather.fromJson(data);
        error = null;
      } else if (response.statusCode == 401) {
        error = "Error: API Key inválida o no autorizada (401).";
      } else if (response.statusCode == 404) {
        error = "Ciudad no encontrada.";
      } else {
        error = "Error inesperado: ${response.statusCode}";
      }
    } catch (e) {
      error = "Error al obtener el clima: $e";
    }

    loading = false;
    notifyListeners();
  }

  // Agregar o remover favoritos
  void toggleFavorite() {
    if (currentWeather == null) return;

    final existingIndex = favorites.indexWhere(
      (w) => w.cityName == currentWeather!.cityName,
    );

    if (existingIndex >= 0) {
      favorites.removeAt(existingIndex);
    } else {
      favorites.add(currentWeather!);
    }

    notifyListeners();
  }

  // Verifica si una ciudad ya es favorita
  bool isFavorite(String cityName) {
    return favorites.any((w) => w.cityName == cityName);
  }
}
