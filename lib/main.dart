import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: WeatherScreen(),
    );
  }
}

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  Map<String, dynamic>? data;
  String city = "Cairo";
  double lat = 30.0444;
  double lon = 31.2357;

  List suggestions = [];
  TextEditingController controller = TextEditingController();
  Timer? debounce;

  @override
  void initState() {
    super.initState();
    fetchWeather();
  }

  Future<void> getLocation() async {
    Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    lat = pos.latitude;
    lon = pos.longitude;
    fetchWeather();
  }

  Future<void> fetchSuggestions(String input) async {
    if (debounce?.isActive ?? false) debounce!.cancel();

    debounce = Timer(const Duration(milliseconds: 400), () async {
      if (input.isEmpty) {
        setState(() => suggestions = []);
        return;
      }

      final url =
          "https://geocoding-api.open-meteo.com/v1/search?name=$input";

      final res = await http.get(Uri.parse(url));
      final json = jsonDecode(res.body);

      if (json["results"] != null) {
        final seen = <String>{};
        final unique = [];

        for (var item in json["results"]) {
          String key = "${item["name"]}-${item["country"]}";

          if (!seen.contains(key)) {
            seen.add(key);
            unique.add(item);
          }
        }

        setState(() {
          suggestions = unique.take(5).toList(); // أقصى 5 نتائج
        });
      }
    });
  }

  Future<void> fetchWeather() async {
    try {
      final url = Uri.parse(
          "https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&current=temperature_2m,wind_speed_10m,weather_code,relative_humidity_2m&daily=temperature_2m_max,temperature_2m_min,sunrise,sunset&timezone=auto");

      final res = await http.get(url);

      if (res.statusCode == 200) {
        setState(() {
          data = jsonDecode(res.body);
        });
      }
    } catch (e) {
      print(e);
    }
  }

  String clothes(double temp) {
    if (temp < 15) return "جاكيت 🧥";
    if (temp < 25) return "ملابس خفيفة 👕";
    return "شورت 🩳";
  }

  String weatherStatus(int code) {
    if (code == 0) return "صافي ☀️";
    if (code <= 3) return "غائم 🌤️";
    if (code <= 67) return "مطر 🌧️";
    return "عاصفة ⛈️";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Weather App"),
        actions: [
          IconButton(
            icon: const Icon(Icons.location_on),
            onPressed: getLocation,
          )
        ],
      ),
      body: data == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: TextField(
                      controller: controller,
                      onChanged: fetchSuggestions,
                      decoration: const InputDecoration(
                        hintText: "Search city...",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),

                  if (suggestions.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(color: Colors.black12, blurRadius: 5)
                        ],
                      ),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: suggestions.length,
                        itemBuilder: (context, index) {
                          final item = suggestions[index];

                          return ListTile(
                            leading: const Icon(Icons.location_city),
                            title: Text(item["name"]),
                            subtitle: Text(item["country"]),
                            onTap: () {
                              setState(() {
                                city = item["name"];
                                lat = item["latitude"];
                                lon = item["longitude"];
                                controller.text = city;
                                suggestions = [];
                              });

                              fetchWeather();
                            },
                          );
                        },
                      ),
                    ),

                  const SizedBox(height: 10),

                  Text(city, style: const TextStyle(fontSize: 28)),

                  Text(
                    "${data!["current"]["temperature_2m"]} °C",
                    style: const TextStyle(fontSize: 50),
                  ),

                  Text(
                    weatherStatus(data!["current"]["weather_code"]),
                  ),

                  Text(
                      "Humidity: ${data!["current"]["relative_humidity_2m"]}%"),

                  Text(
                      "Wind: ${data!["current"]["wind_speed_10m"]} km/h"),

                  Text(
                    "Clothes: ${clothes(data!["current"]["temperature_2m"].toDouble())}",
                  ),

                  const SizedBox(height: 20),

                  Text("Sunrise: ${data!["daily"]["sunrise"][0]}"),
                  Text("Sunset: ${data!["daily"]["sunset"][0]}"),

                  const SizedBox(height: 20),

                  const Text("Forecast:", style: TextStyle(fontSize: 20)),

                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: data!["daily"]["time"].length,
                    itemBuilder: (context, i) {
                      return ListTile(
                        title: Text(data!["daily"]["time"][i]),
                        subtitle: Text(
                            "Max: ${data!["daily"]["temperature_2m_max"][i]} / Min: ${data!["daily"]["temperature_2m_min"][i]}"),
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }
}