import 'package:flutter/material.dart';

import '../models/weather.dart';
import '../services/weather_service.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final TextEditingController cityController = TextEditingController();

  final WeatherService service = WeatherService();

  Weather? weather;

  bool loading = false;

  String error = "";

  Future<void> searchWeather() async {
    setState(() {
      loading = true;
      error = "";
    });

    try {
      final result = await service.getWeather(cityController.text);

      setState(() {
        weather = result;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
      });
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Weather App")),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            TextField(
              controller: cityController,

              decoration: const InputDecoration(
                labelText: "Nhập thành phố",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,

              child: ElevatedButton(
                onPressed: searchWeather,

                child: const Text("Hiển thị thời tiết"),
              ),
            ),

            const SizedBox(height: 20),

            if (loading) const CircularProgressIndicator(),

            if (error.isNotEmpty)
              Text(error, style: const TextStyle(color: Colors.red)),

            if (weather != null)
              Card(
                elevation: 5,

                child: Padding(
                  padding: const EdgeInsets.all(16),

                  child: Column(
                    children: [
                      Text(
                        weather!.cityName,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      Image.network(
                        "https://openweathermap.org/img/wn/${weather!.icon}@2x.png",
                      ),

                      Text(
                        "${weather!.temp} °C",
                        style: const TextStyle(fontSize: 32),
                      ),

                      Text(
                        weather!.description,
                        style: const TextStyle(fontSize: 20),
                      ),

                      const SizedBox(height: 10),

                      Text("Humidity: ${weather!.humidity}%"),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
