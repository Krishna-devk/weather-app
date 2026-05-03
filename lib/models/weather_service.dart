import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:myapp/models/weather_model.dart';

class WeatherService {
  // Retrieve key from environment variables
  final String _apiKey = dotenv.env['OPENWEATHER_API_KEY'] ?? '';
  final String _baseUrl = 'api.openweathermap.org';
  final String _path = '/data/2.5/weather';

  // Timeout duration
  static const Duration _timeoutDuration = Duration(seconds: 10);

  Future<Weather> getCurrentWeather(String cityName) async {
    // Validate API key presence
    if (_apiKey.isEmpty) {
      throw Exception('API Key is missing. Check your .env file.');
    }

    final uri = Uri.https(_baseUrl, _path, {
      'q': cityName,
      'appid': _apiKey,
      'units': 'metric', // Optional: 'metric' for Celsius, 'imperial' for Fahrenheit
    });

    try {
      final response = await http.get(uri).timeout(_timeoutDuration);

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body) as Map<String, dynamic>;
        return Weather.fromJSON(jsonData);
      } else if (response.statusCode == 404) {
        throw Exception('City not found: $cityName');
      } else if (response.statusCode == 401) {
        throw Exception('Invalid API Key');
      } else {
        throw Exception('Failed to load weather data: ${response.statusCode}');
      }
    } on TimeoutException {
      throw Exception('Request timed out. Please check your connection.');
    } on FormatException {
      throw Exception('Invalid data format received from server.');
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}