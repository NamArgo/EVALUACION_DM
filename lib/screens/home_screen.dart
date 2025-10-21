import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/weather_provider.dart';
import '../widgets/city_card.dart';
import '../widgets/weather_tile.dart';
import 'details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _cityController = TextEditingController();
  final List<String> _presetCities = [
    'La Paz',
    'Cochabamba',
    'Santa Cruz',
    'Sucre',
    'Oruro',
  ];

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<WeatherProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Consulta de Clima')),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Buscar'),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favoritos',
          ),
        ],
        currentIndex: 0,
        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const DetailsScreen(showFavorites: true),
              ),
            );
          }
        },
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // Row con TextField y botón de búsqueda
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cityController,
                    onChanged: (val) {
                      // opcional: validar entrada
                    },
                    decoration: const InputDecoration(
                      labelText: 'Ciudad',
                      hintText: 'Escribe el nombre de la ciudad',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () async {
                    final city = _cityController.text.trim();
                    await provider.searchCity(city);
                    if (provider.currentWeather != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DetailsScreen(),
                        ),
                      );
                    } else if (provider.error != null) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(provider.error!)));
                    }
                  },
                  child: const Text('Buscar'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Dropdown para seleccionar ciudad
            Row(
              children: [
                const Text('Seleccionar ciudad:'),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: provider.selectedCity,
                  items: _presetCities
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      provider.selectedCity = val;
                    }
                  },
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () async {
                    await provider.searchCity(provider.selectedCity);
                    if (provider.currentWeather != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DetailsScreen(),
                        ),
                      );
                    } else if (provider.error != null) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(provider.error!)));
                    }
                  },
                  child: const Text('Buscar seleccionada'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Lista de favoritos como ListView horizontal
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Favoritos en sesión:',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium, // 🔧 cambiado de subtitle1 → titleMedium
              ),
            ),
            const SizedBox(height: 8),
            Consumer<WeatherProvider>(
              builder: (_, p, __) {
                if (p.favorites.isEmpty) {
                  return const Text(
                    'No hay favoritos. Añade una ciudad después de buscarla.',
                  );
                }
                return SizedBox(
                  height: 120,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: p.favorites.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) => CityCard(weather: p.favorites[i]),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            // Mostrar estado actual del provider
            Expanded(
              child: Consumer<WeatherProvider>(
                builder: (_, p, __) {
                  if (p.loading)
                    return const Center(child: CircularProgressIndicator());
                  if (p.error != null)
                    return Center(child: Text('Error: ${p.error}'));
                  if (p.currentWeather == null) {
                    return const Center(
                      child: Text('Busca una ciudad para ver el clima'),
                    );
                  }
                  return GridView.count(
                    crossAxisCount: MediaQuery.of(context).size.width > 600
                        ? 3
                        : 2,
                    childAspectRatio: 3 / 2,
                    padding: const EdgeInsets.all(8),
                    children: [
                      WeatherTile(
                        title: 'Ciudad',
                        value: p.currentWeather!.cityName,
                      ),
                      WeatherTile(
                        title: 'Temperatura',
                        value: '${p.currentWeather!.temperature} °C',
                      ),
                      WeatherTile(
                        title: 'Descripción',
                        value: p.currentWeather!.description,
                      ),
                      WeatherTile(
                        title: 'Humedad',
                        value: '${p.currentWeather!.humidity} %',
                      ),
                      WeatherTile(
                        title: 'Viento',
                        value: '${p.currentWeather!.windSpeed} m/s',
                      ),
                      Card(
                        child: Center(
                          child: IconButton(
                            icon: Icon(
                              p.isFavorite(p.currentWeather!.cityName)
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                            ),
                            onPressed: () => p.toggleFavorite(),
                            tooltip: 'Agregar / quitar favorito',
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
