class Weather {
  final String cityName;
  final int humidity;
  final double temperature;
  final String description;
  final double windSpeed;
  final int sunrise;
  final int sunset;
  final double pressure;

  Weather({
    required this.cityName,
    required this.humidity,
    required this.temperature,
    required this.description,
    required this.sunrise,
    required this.sunset,
    required this.pressure,
    required this.windSpeed,
  });
  factory Weather.fromJSON(Map<String, dynamic> json) {
    return Weather(
      cityName: json['name'],
      humidity: json['main']['humidity'],
      temperature: (json['main']['temp'] as num).toDouble(),
      description: json['weather'][0]['description'],
      sunrise: json['sys']['sunrise'],
      sunset: json['sys']['sunset'],
      pressure: (json['main']['pressure'] as num).toDouble(),
      windSpeed: (json['wind']['speed'] as num).toDouble(),
    );
  }
}
