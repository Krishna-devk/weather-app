import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:myapp/models/weather_model.dart';
import 'package:myapp/models/weather_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoading = false;
  Weather? _weather;
  final TextEditingController _controller = TextEditingController();

  Future<void> _getWeatherData() async {
    if (_controller.text.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final data = await WeatherService().getCurrentWeather(
        _controller.text.trim(),
      );

      setState(() {
        _weather = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
    }
  }

  IconData _getWeatherIcon(String description) {
    description = description.toLowerCase();

    if (description.contains("cloud")) return Icons.cloud;
    if (description.contains("rain")) return Icons.grain;
    if (description.contains("clear")) return Icons.wb_sunny;
    if (description.contains("storm")) return Icons.flash_on;
    return Icons.wb_cloudy;
  }

  String _formatTime(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    return DateFormat('hh:mm a').format(date);
  }

  Widget _buildInfo(String icon, String value, String label) {
    return Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildWeatherCard() {
    return Container(
      decoration: BoxDecoration(
        gradient: _getGradient(),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Card(
        elevation: 10,
        color: Colors.white.withOpacity(0.15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(
                _weather!.cityName,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 10),
              Icon(
                _getWeatherIcon(_weather!.description),
                size: 80,
                color: Colors.white,
              ),

              const SizedBox(height: 10),

              Text(
                "${_weather!.temperature}°C",
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              Text(
                _weather!.description.toUpperCase(),
                style: const TextStyle(fontSize: 18, color: Colors.white70),
              ),

              const Divider(color: Colors.white54, height: 30),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildInfo("💧", "${_weather!.humidity}%", "Humidity"),
                  _buildInfo("🌬️", "${_weather!.windSpeed} km/h", "Wind"),
                  _buildInfo("📊", "${_weather!.pressure} hPa", "Pressure"),
                ],
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildInfo("🌅", _formatTime(_weather!.sunrise), "Sunrise"),
                  _buildInfo("🌇", _formatTime(_weather!.sunset), "Sunset"),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  LinearGradient _getGradient() {
    if (_weather == null) {
      return LinearGradient(
        colors: [Colors.blueGrey.shade800, Colors.blueGrey.shade400],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    }

    final desc = _weather!.description.toLowerCase();

    if (desc.contains("cloud")) {
      return LinearGradient(
        colors: [Colors.blueGrey.shade700, Colors.blueGrey.shade300],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    } else if (desc.contains("clear")) {
      return LinearGradient(
        colors: [Colors.orange.shade800, Colors.orange.shade400],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    } else if (desc.contains("rain")) {
      return LinearGradient(
        colors: [Colors.indigo.shade900, Colors.blue.shade400],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    } else {
      return LinearGradient(
        colors: [Colors.grey.shade800, Colors.grey.shade400],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Weather App", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        padding: const EdgeInsets.all(16),
        // decoration: BoxDecoration(gradient: _getGradient()),
        color: Colors.black87,
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 20),

                const Text(
                  "Check Weather",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 20),

                TextField(
                  controller: _controller,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.2),
                    hintText: "Enter city name",
                    hintStyle: const TextStyle(color: Colors.white70),
                    prefixIcon: const Icon(
                      Icons.location_city,
                      color: Colors.white,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                ElevatedButton(
                  onPressed: _getWeatherData,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 15,
                    ),
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    "Get Weather",
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),

                const SizedBox(height: 30),

                if (_isLoading)
                  const CircularProgressIndicator(color: Colors.white),
                if (_weather != null && !_isLoading) _buildWeatherCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
