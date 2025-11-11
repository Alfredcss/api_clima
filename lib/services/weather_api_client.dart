import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../models/weather.dart';
import 'weather_exception.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart';

class WeatherApiClient {
  final http.Client _client;

  WeatherApiClient({http.Client? client}) : _client = client ?? http.Client();

  String get _apiKey {
    final rawKey = dotenv.env['OPENWEATHER_API_KEY'];

    // Quitamos espacios o saltos de línea
    final key = rawKey?.trim();

    debugPrint(
      'API KEY (desde dotenv, primeras letras): '
      '${key != null && key.length >= 6 ? key.substring(0, 6) : key}*****',
    );

    if (key == null || key.isEmpty) {
      throw WeatherException('API key no configurada');
    }

    return key;
  }

  /// Sanitiza la ciudad (quita espacios demás y caracteres raros básicos)
  String _sanitizeCity(String input) {
    final trimmed = input.trim();
    // Permitimos letras, espacios, comas y guiones
    final sanitized = trimmed.replaceAll(
      RegExp(r"[^a-zA-ZáéíóúÁÉÍÓÚñÑ ,\-]"),
      "",
    );
    return sanitized;
  }

  Future<Weather> getCurrentWeather(String city) async {
    final sanitizedCity = _sanitizeCity(city);
    if (sanitizedCity.isEmpty) {
      throw WeatherException('Ingresa una ciudad válida.');
    }

    // Construimos la URL HTTPS
    final uri = Uri.https(
      'api.openweathermap.org',
      '/data/2.5/weather',
      <String, String>{
        'q': '$sanitizedCity,MX',
        'appid': _apiKey,
        'units': 'metric',
        'lang': 'es',
      },
    );

    // Retry simple con backoff (3 intentos)
    const maxRetries = 3;
    int attempt = 0;
    late http.Response resp;

    while (true) {
      attempt++;
      try {
        resp = await _client
            .get(uri)
            .timeout(const Duration(seconds: 8)); // timeout

        break; // si llega aquí, no hubo timeout
      } on TimeoutException {
        if (attempt >= maxRetries) {
          throw WeatherException(
            'La petición tardó demasiado. Inténtalo más tarde.',
          );
        }
        await Future.delayed(Duration(seconds: 2 * attempt));
      } on Exception catch (e) {
        // 👇 Esto es lo que nos interesa ahora
        debugPrint('Error al llamar OpenWeather: $e');

        throw WeatherException(
          'No se pudo conectar al servicio. Revisa tu conexión.',
        );
      }
    }

    // Manejo de códigos de estado
    if (resp.statusCode == 200) {
      final jsonBody = jsonDecode(resp.body) as Map<String, dynamic>;
      return Weather.fromJson(jsonBody);
    } else if (resp.statusCode == 401) {
      throw WeatherException('API key inválida o no autorizada.');
    } else if (resp.statusCode == 404) {
      throw WeatherException('Ciudad no encontrada.');
    } else if (resp.statusCode == 429) {
      throw WeatherException(
        'Demasiadas peticiones. Espera un momento y vuelve a intentar.',
      );
    } else if (resp.statusCode >= 500) {
      throw WeatherException(
        'El servidor de clima tiene un problema. Inténtalo más tarde.',
      );
    } else {
      throw WeatherException(
        'Error inesperado (${resp.statusCode}). Inténtalo de nuevo.',
      );
    }
  }

  void dispose() {
    _client.close();
  }
}
