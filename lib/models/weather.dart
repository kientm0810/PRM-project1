class Weather {
  final String cityName;
  final DateTime dateTime;
  final double temp;
  final double tempMin;
  final double tempMax;
  final int humidity;
  final String description;
  final String icon;
  final double windSpeed;
  final double rainChance;

  Weather({
    required this.dateTime,
    required this.cityName,
    required this.temp,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
    required this.description,
    required this.icon,
    required this.windSpeed,
    required this.rainChance,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      dateTime: DateTime.fromMillisecondsSinceEpoch(json["dt"] * 1000),
      cityName: json["name"],
      temp: json["main"]["temp"].toDouble(),
      tempMin: json["main"]["temp_min"].toDouble(),
      tempMax: json["main"]["temp_max"].toDouble(),
      humidity: json["main"]["humidity"],
      description: json["weather"][0]["description"],
      icon: json["weather"][0]["icon"],
      windSpeed: json["wind"]["speed"].toDouble(),
      rainChance: 0,
    );
  }

  factory Weather.fromJsonForecast(Map<String, dynamic> json, String cityName) {
    return Weather(
      dateTime: DateTime.parse(json["dt_txt"]),
      cityName: cityName,
      temp: json["main"]["temp"].toDouble(),
      tempMin: json["main"]["temp_min"].toDouble(),
      tempMax: json["main"]["temp_max"].toDouble(),
      description: json["weather"][0]["description"],
      icon: json["weather"][0]["icon"],
      humidity: json["main"]["humidity"],
      windSpeed: json["wind"]["speed"].toDouble(),
      rainChance: (json["pop"] ?? 0).toDouble(),
    );
  }
}
