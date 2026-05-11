import 'package:flutter/material.dart';
import '../services/weather_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherService service = WeatherService();
  final TextEditingController controller = TextEditingController();

  Map<String, dynamic>? weather;

  void getWeather(String city) async {
    final data = await service.fetchWeather(city);
    setState(() {
      weather = data;
    });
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
              controller: controller,
              decoration: InputDecoration(
                hintText: "Enter city",
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () => getWeather(controller.text),
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (weather != null) ...[
              Text("${weather!['name']}"),
              Text("${weather!['main']['temp']}°C"),
              Text("Humidity: ${weather!['main']['humidity']}%"),
            ]
          ],
        ),
      ),
    );
  }
}
