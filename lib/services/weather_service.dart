import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  final String apiKey = "PUT_YOUR_API_KEY_HERE";

  Future<Map<String, dynamic>> fetchWeather(String city) async {
    final url =
        "https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric";

    final response = await http.get(Uri.parse(url));
    return json.decode(response.body);
  }
}
