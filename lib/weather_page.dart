import 'package:flutter/material.dart';
import 'models/weather.dart';
import 'services/weather_api_client.dart';
import 'services/weather_exception.dart';

enum WeatherState { empty, loading, loaded, error }

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final _cityCtrl = TextEditingController(text: 'Querétaro');
  final _apiClient = WeatherApiClient();

  WeatherState _state = WeatherState.empty;
  Weather? _currentWeather;
  Weather? _lastSuccessfulWeather;
  String? _errorMessage;

  @override
  void dispose() {
    _cityCtrl.dispose();
    _apiClient.dispose();
    super.dispose();
  }

  Future<void> _fetchWeather() async {
    final cityInput = _cityCtrl.text.trim();

    if (cityInput.isEmpty) {
      setState(() {
        _state = WeatherState.error;
        _errorMessage = 'Por favor, ingresa una ciudad.';
      });
      return;
    }

    setState(() {
      _state = WeatherState.loading;
      _errorMessage = null;
    });

    try {
      final weather = await _apiClient.getCurrentWeather(cityInput);
      setState(() {
        _currentWeather = weather;
        _lastSuccessfulWeather = weather;
        _state = WeatherState.loaded;
      });
    } on WeatherException catch (e) {
      setState(() {
        _state = WeatherState.error;
        _errorMessage = e.message;
        if (_lastSuccessfulWeather != null) {
          _currentWeather = _lastSuccessfulWeather;
        }
      });
    } catch (_) {
      setState(() {
        _state = WeatherState.error;
        _errorMessage =
            'Ocurrió un error inesperado. Inténtalo de nuevo más tarde.';
        if (_lastSuccessfulWeather != null) {
          _currentWeather = _lastSuccessfulWeather;
        }
      });
    }
  }

  IconData _getWeatherIcon(String description) {
    final d = description.toLowerCase();
    if (d.contains('lluvia')) return Icons.umbrella;
    if (d.contains('nube')) return Icons.cloud;
    if (d.contains('tormenta')) return Icons.bolt;
    if (d.contains('nieve')) return Icons.ac_unit;
    if (d.contains('niebla') || d.contains('neblina')) return Icons.blur_on;
    return Icons.wb_sunny;
  }

  Widget _buildContent(BuildContext context) {
    final theme = Theme.of(context);

    switch (_state) {
      case WeatherState.empty:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search, size: 72, color: Colors.white.withOpacity(0.8)),
            const SizedBox(height: 16),
            const Text(
              'Ingresa una ciudad y presiona "Buscar" para ver el clima.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white),
            ),
          ],
        );

      case WeatherState.loading:
        return const Center(child: CircularProgressIndicator(strokeWidth: 3));

      case WeatherState.error:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.redAccent.shade100,
            ),
            const SizedBox(height: 12),
            Text(
              _errorMessage ?? 'Ocurrió un error.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (_currentWeather != null) ...[
              const SizedBox(height: 16),
              Text(
                'Mostrando el último dato disponible:',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white.withOpacity(0.9)),
              ),
              const SizedBox(height: 12),
              _WeatherCard(weather: _currentWeather!),
            ],
          ],
        );

      case WeatherState.loaded:
        if (_currentWeather == null) {
          return const Text(
            'No hay datos disponibles.',
            style: TextStyle(color: Colors.white),
          );
        }
        return _WeatherCard(weather: _currentWeather!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1D2671), Color(0xFFC33764)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        padding: const EdgeInsets.fromLTRB(16, 48, 16, 16),
        child: Column(
          children: [
            // AppBar custom
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Clima Seguro',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                IconButton(
                  onPressed: () => _fetchWeather(),
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  tooltip: 'Actualizar',
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Card de búsqueda
            Card(
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: _cityCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Ciudad',
                        hintText: 'Ej. Querétaro',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.location_city),
                      ),
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _fetchWeather(),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _fetchWeather,
                        icon: const Icon(Icons.search),
                        label: const Text('Buscar clima'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Contenido central
            Expanded(
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _buildContent(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeatherCard extends StatelessWidget {
  final Weather weather;

  const _WeatherCard({required this.weather});

  IconData _iconForDescription(String description) {
    final d = description.toLowerCase();
    if (d.contains('lluvia')) return Icons.umbrella;
    if (d.contains('nube')) return Icons.cloud;
    if (d.contains('tormenta')) return Icons.bolt;
    if (d.contains('nieve')) return Icons.ac_unit;
    if (d.contains('niebla') || d.contains('neblina')) return Icons.blur_on;
    return Icons.wb_sunny;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final icon = _iconForDescription(weather.description);

    return Card(
      elevation: 10,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      color: Colors.white.withOpacity(0.92),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              weather.cityName,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Icon(icon, size: 56, color: Colors.orangeAccent),
            const SizedBox(height: 8),
            Text(
              '${weather.temperature.toStringAsFixed(1)} °C',
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              weather.description,
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
