import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../models/weather.dart';
import '../services/weather_service.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final WeatherService service = WeatherService();
  final TextEditingController cityController = TextEditingController(
    text: "Hanoi,VN",
  );

  Weather? currentWeather;
  List<Weather> forecast = [];

  bool loading = true;
  String error = "";

  @override
  void initState() {
    super.initState();
    searchWeather();
  }

  @override
  void dispose() {
    cityController.dispose();
    super.dispose();
  }

  Future<void> searchWeather() async {
    final city = cityController.text.trim();
    if (city.isEmpty) return;

    setState(() {
      loading = true;
      error = "";
    });

    try {
      final weatherResult = await service.getWeather(city);
      final forecastResult = await service.getForecast(city);

      setState(() {
        currentWeather = weatherResult;
        forecast = forecastResult;
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          buildBackground(),
          SafeArea(child: buildBody()),
          if (!loading && error.isEmpty) buildBottomBar(),
        ],
      ),
    );
  }

  Widget buildBody() {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (error.isNotEmpty) {
      return buildError();
    }

    final weather = currentWeather!;

    return Column(
      children: [
        buildHeader(weather),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
          child: buildSearchBox(),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 95),
            children: [
              buildHourlyCard(weather),
              const SizedBox(height: 16),
              buildDailyCard(),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildHeader(Weather weather) {
    return Padding(
      padding: const EdgeInsets.only(top: 55),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(CupertinoIcons.location_solid, color: Colors.white),
              SizedBox(width: 4),
              Text(
                "CÔNG TY",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: FittedBox(
              child: Text(
                cityName(weather.cityName),
                style: const TextStyle(color: Colors.white, fontSize: 43),
              ),
            ),
          ),
          Text(
            "${weather.temp.round()}° | ${capitalize(weather.description)}",
            style: const TextStyle(color: Colors.white, fontSize: 30),
          ),
        ],
      ),
    );
  }

  Widget buildSearchBox() {
    return Container(
      height: 50,
      padding: const EdgeInsets.only(left: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        children: [
          const Icon(CupertinoIcons.search, color: Colors.white70),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: cityController,
              style: const TextStyle(color: Colors.white, fontSize: 18),
              cursorColor: Colors.white,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => searchWeather(),
              decoration: const InputDecoration(
                hintText: "Nhập thành phố",
                hintStyle: TextStyle(color: Colors.white60),
                border: InputBorder.none,
              ),
            ),
          ),
          IconButton(
            onPressed: () {
              FocusScope.of(context).unfocus();
              searchWeather();
            },
            color: Colors.white,
            icon: const Icon(CupertinoIcons.arrow_right_circle_fill),
          ),
        ],
      ),
    );
  }

  Widget buildHourlyCard(Weather current) {
    final hours = [current, ...forecast.take(4)];
    final nextHour = forecast.isEmpty ? current : forecast.first;
    final time = nextHour.dateTime.hour.toString().padLeft(2, "0");
    final wind = (nextHour.windSpeed * 3.6).round();

    return buildCard(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Dự báo ${nextHour.description} vào khoảng $time:00. "
            "Gió lên đến $wind km/h.",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 25,
              height: 1.35,
            ),
          ),
          const Divider(color: Colors.white24, height: 34),
          Row(
            children: [
              for (int i = 0; i < hours.length; i++)
                Expanded(child: buildHourItem(hours[i], i == 0)),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildHourItem(Weather weather, bool isNow) {
    final time = isNow ? "Bây giờ" : "${weather.dateTime.hour} giờ";

    return Column(
      children: [
        Text(
          time,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 32),
        buildWeatherIcon(weather.icon, 35),
        const SizedBox(height: 32),
        Text(
          "${weather.temp.round()}°",
          style: const TextStyle(color: Colors.white, fontSize: 30),
        ),
      ],
    );
  }

  Widget buildDailyCard() {
    final days = makeDailyForecast();

    return buildCard(
      Column(
        children: [
          Row(
            children: [
              const Icon(CupertinoIcons.calendar, color: Colors.white54),
              const SizedBox(width: 8),
              Text(
                "DỰ BÁO ${days.length} NGÀY",
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Divider(color: Colors.white24, height: 28),
          for (final day in days) buildDayRow(day),
        ],
      ),
    );
  }

  Widget buildDayRow(DayWeather day) {
    return Container(
      height: 76,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white24)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 105,
            child: Text(
              day.name,
              style: const TextStyle(color: Colors.white, fontSize: 30),
            ),
          ),
          SizedBox(
            width: 70,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                buildWeatherIcon(day.icon, 34),
                if (day.rainChance > 0.1)
                  Text(
                    "${(day.rainChance * 100).round()}%",
                    style: const TextStyle(
                      color: Color(0xff63e8ff),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            width: 62,
            child: Text(
              "${day.low}°",
              style: const TextStyle(color: Colors.white54, fontSize: 28),
            ),
          ),
          Expanded(child: buildTempLine(day.low, day.high)),
          SizedBox(
            width: 62,
            child: Text(
              "${day.high}°",
              textAlign: TextAlign.right,
              style: const TextStyle(color: Colors.white, fontSize: 30),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildTempLine(int low, int high) {
    final orangeWidth = ((high - low) / 12).clamp(0.25, 0.95).toDouble();

    return Stack(
      alignment: Alignment.centerLeft,
      children: [
        Container(height: 4, decoration: lineStyle(const Color(0xff217fc1))),
        Align(
          alignment: Alignment.centerRight,
          child: FractionallySizedBox(
            widthFactor: orangeWidth,
            child: Container(height: 5, decoration: lineStyle(Colors.orange)),
          ),
        ),
      ],
    );
  }

  Widget buildWeatherIcon(String code, double size) {
    final isSun = code.startsWith("01");

    return Icon(
      getWeatherIcon(code),
      color: isSun ? Colors.yellow : Colors.white,
      size: size,
    );
  }

  Widget buildCard(Widget child) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xff1f7fca).withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(28),
      ),
      child: child,
    );
  }

  Widget buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
            const SizedBox(height: 12),
            buildSearchBox(),
          ],
        ),
      ),
    );
  }

  Widget buildBottomBar() {
    return Positioned(
      left: 24,
      right: 24,
      bottom: 22,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          buildCircleButton(CupertinoIcons.map),
          Container(
            height: 58,
            width: 150,
            decoration: bottomButtonStyle(isCircle: false),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(CupertinoIcons.location_solid, color: Colors.white),
                SizedBox(width: 20),
                Icon(CupertinoIcons.circle_fill, color: Colors.white, size: 9),
                SizedBox(width: 8),
                Icon(
                  CupertinoIcons.circle_fill,
                  color: Colors.white54,
                  size: 9,
                ),
                SizedBox(width: 8),
                Icon(
                  CupertinoIcons.circle_fill,
                  color: Colors.white54,
                  size: 9,
                ),
              ],
            ),
          ),
          buildCircleButton(CupertinoIcons.list_bullet),
        ],
      ),
    );
  }

  Widget buildCircleButton(IconData icon) {
    return Container(
      height: 58,
      width: 58,
      decoration: bottomButtonStyle(),
      child: Icon(icon, color: Colors.white, size: 34),
    );
  }

  Widget buildBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xff1e69aa), Color(0xff3b95d8), Color(0xff69b9f4)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 25,
            right: 35,
            child: Container(
              height: 190,
              width: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.95),
                    Colors.white.withValues(alpha: 0.35),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<DayWeather> makeDailyForecast() {
    final groupedByDay = <String, List<Weather>>{};

    for (final item in forecast) {
      final key =
          "${item.dateTime.year}-${item.dateTime.month}-${item.dateTime.day}";
      groupedByDay.putIfAbsent(key, () => []);
      groupedByDay[key]!.add(item);
    }

    final days = <DayWeather>[];

    for (final oneDay in groupedByDay.values) {
      double low = oneDay.first.tempMin;
      double high = oneDay.first.tempMax;
      double rain = 0;

      for (final item in oneDay) {
        if (item.tempMin < low) low = item.tempMin;
        if (item.tempMax > high) high = item.tempMax;
        if (item.rainChance > rain) rain = item.rainChance;
      }

      final middleWeather = oneDay.length > 4 ? oneDay[4] : oneDay.first;

      days.add(
        DayWeather(
          name: getDayName(oneDay.first.dateTime),
          icon: middleWeather.icon,
          low: low.round(),
          high: high.round(),
          rainChance: rain,
        ),
      );
    }

    return days;
  }
}

class DayWeather {
  final String name;
  final String icon;
  final int low;
  final int high;
  final double rainChance;

  const DayWeather({
    required this.name,
    required this.icon,
    required this.low,
    required this.high,
    required this.rainChance,
  });
}

BoxDecoration lineStyle(Color color) {
  return BoxDecoration(color: color, borderRadius: BorderRadius.circular(10));
}

BoxDecoration bottomButtonStyle({bool isCircle = true}) {
  return BoxDecoration(
    color: Colors.white.withValues(alpha: 0.12),
    shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
    borderRadius: isCircle ? null : BorderRadius.circular(32),
    border: Border.all(color: const Color(0xff48e2ff), width: 1.5),
  );
}

String cityName(String apiName) {
  final name = apiName.toLowerCase();

  if (name.contains("hanoi") ||
      name.contains("ha noi") ||
      name.contains("hà nội")) {
    return "Thành Phố Hà Nội";
  }

  return apiName;
}

String getDayName(DateTime date) {
  final now = DateTime.now();
  final isToday =
      date.year == now.year && date.month == now.month && date.day == now.day;

  if (isToday) return "Hôm nay";

  const names = ["Th 2", "Th 3", "Th 4", "Th 5", "Th 6", "Th 7", "CN"];
  return names[date.weekday - 1];
}

String capitalize(String text) {
  if (text.isEmpty) return text;
  return text[0].toUpperCase() + text.substring(1);
}

IconData getWeatherIcon(String code) {
  if (code.startsWith("01")) return CupertinoIcons.sun_max_fill;
  if (code.startsWith("09") || code.startsWith("10")) {
    return CupertinoIcons.cloud_rain_fill;
  }
  if (code.startsWith("11")) return CupertinoIcons.cloud_bolt_rain_fill;
  if (code.startsWith("13")) return Icons.ac_unit;

  return CupertinoIcons.cloud_fill;
}
