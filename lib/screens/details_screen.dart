import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/weather_provider.dart';
import '../widgets/weather_tile.dart';

class DetailsScreen extends StatelessWidget {
  final bool showFavorites;
  const DetailsScreen({super.key, this.showFavorites = false});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<WeatherProvider>(context);
    return Scaffold(
      appBar: AppBar(title: Text(showFavorites ? 'Favoritos' : 'Detalles')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: showFavorites
            ? ListView.builder(
                itemCount: provider.favorites.length,
                itemBuilder: (_, i) {
                  final w = provider.favorites[i];
                  return Card(
                    child: ListTile(
                      title: Text(w.cityName),
                      subtitle: Text('${w.temperature} °C — ${w.description}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () {
                          // 👇 lo ideal sería un método específico, ej: provider.removeFavorite(w)
                          provider.toggleFavorite();
                        },
                      ),
                    ),
                  );
                },
              )
            : provider.currentWeather == null
            ? const Center(child: Text('No hay datos'))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    provider.currentWeather!.cityName,
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium, // 🔧 cambiado de headline4 → headlineMedium
                  ),
                  const SizedBox(height: 12),
                  WeatherTile(
                    title: 'Temperatura',
                    value: '${provider.currentWeather!.temperature} °C',
                  ),
                  WeatherTile(
                    title: 'Descripción',
                    value: provider.currentWeather!.description,
                  ),
                  WeatherTile(
                    title: 'Humedad',
                    value: '${provider.currentWeather!.humidity} %',
                  ),
                  WeatherTile(
                    title: 'Viento',
                    value: '${provider.currentWeather!.windSpeed} m/s',
                  ),
                ],
              ),
      ),
    );
  }
}
