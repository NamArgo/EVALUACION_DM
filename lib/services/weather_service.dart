import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather.dart';

class WeatherService {
  // Reemplaza 'TU_API_KEY' por tu clave real de OpenWeather.
  // Instrucción: ve a https://openweathermap.org/api y crea una cuenta para obtener la API key.
  static const String _apiKey = 'TU_API_KEY';
  static const String _baseUrl =
      'https://api.openweathermap.org/data/2.5/weather';

  // Consulta por nombre de ciudad. Devuelve Weather o lanza excepción.
  Future<Weather> fetchWeatherByCity(String city) async {
    final uri = Uri.parse(
      '$_baseUrl?q=$city&appid=$_apiKey&units=metric&lang=es',
    );
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      return Weather.fromJson(data); // 🔧 corregido de fromMap → fromJson
    } else {
      // Lanzar con mensaje claro para manejar en UI
      throw Exception(
        'Error al obtener clima: ${response.statusCode} ${response.reasonPhrase}',
      );
    }
  }
}
