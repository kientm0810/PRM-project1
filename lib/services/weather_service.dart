import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather.dart';

class WeatherService {
  static const String apiKey = "58cd5f2a25149588437908e91ad743ef";

  Future<Weather> getWeather(String city) async {
    final url =
        "https://api.openweathermap.org/data/2.5/weather"
        "?q=$city"
        "&appid=$apiKey"
        "&units=metric"
        "&lang=vi";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      return Weather.fromJson(data);
    }

    throw Exception("Không tìm thấy thành phố");
  }

  Future<List<Weather>> getForecast(String city) async {
    final url =
        "https://api.openweathermap.org/data/2.5/forecast"
        "?q=$city"
        "&appid=$apiKey"
        "&units=metric"
        "&lang=vi";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      String cityName = data["city"]["name"];

      List list = data["list"];

      return list.map((item) {
        return Weather.fromJsonForecast(item, cityName);
      }).toList();
    }

    throw Exception("Không lấy được dữ liệu");
  }
}
