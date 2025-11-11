class Weather {
  final String cityName;
  final double temperature;
  final String description;

  Weather({
    required this.cityName,
    required this.temperature,
    required this.description,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    final weatherList = json['weather'] as List<dynamic>;
    final weatherMain = json['main'] as Map<String, dynamic>;

    return Weather(
      cityName: json['name'] as String,
      temperature: (weatherMain['temp'] as num).toDouble(),
      description: (weatherList.first)['description'] as String,
    );
  }
}
