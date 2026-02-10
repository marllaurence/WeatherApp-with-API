import 'dart:async'; // NEW IMPORT for Stream
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';
import 'package:intl/intl.dart';
import 'api_key.dart';

class WeatherService {
  // Use the variable from the secret file
static const String apiKey = openWeatherApiKey;
  static const String baseUrl = 'https://api.openweathermap.org/data/2.5';
  static const String cacheKey = 'cached_weather_data';

  final List<Map<String, String>> targetCities = [
    {'city': 'Mati,PH', 'province': 'Davao Oriental'},
    {'city': 'Davao,PH', 'province': 'Davao del Sur'},
    {'city': 'Cebu,PH', 'province': 'Cebu'},
    {'city': 'Manila,PH', 'province': 'Metro Manila'},
    {'city': 'Tagum,PH', 'province': 'Davao del Norte'},
  ];

  // NEW: Stream that refreshes data every 30 seconds
  Stream<List<CityWeather>> getWeatherStream() async* {
    // 1. Yield initial data immediately
    yield await fetchAllCities();

    // 2. Create a periodic timer that fetches new data
    yield* Stream.periodic(Duration(seconds: 30), (_) {
      return fetchAllCities();
    }).asyncMap((event) async => await event);
  }

  Future<List<CityWeather>> fetchAllCities() async {
    try {
      List<CityWeather> weatherData = [];
      List<Map<String, dynamic>> jsonListToCache = [];

      for (var target in targetCities) {
        final url = Uri.parse('$baseUrl/weather?q=${target['city']}&units=metric&appid=$apiKey');
        final response = await http.get(url);

        if (response.statusCode == 200) {
          final json = jsonDecode(response.body);
          json['province_name'] = target['province']; // Manually add province
          weatherData.add(CityWeather.fromJson(json, target['province']!));
          jsonListToCache.add(json);
        } else {
          print('API Error for ${target['city']}: ${response.statusCode}');
        }
      }

      // Fallback: If API returned empty list (e.g. bad key), try cache
      if (weatherData.isEmpty) {
        print('API returned 0 cities. Attempting to load from cache...');
        return await _loadFromCache();
      }

      // Save to cache if successful
      if (weatherData.isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();
        final String encodedData = jsonEncode(jsonListToCache);
        await prefs.setString(cacheKey, encodedData);
        print('Weather data cached successfully');
      }

      return weatherData;

    } catch (e) {
      print('Network failed. Trying cache... Error: $e');
      return await _loadFromCache();
    }
  }

  Future<List<CityWeather>> _loadFromCache() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey(cacheKey)) {
      final String? jsonString = prefs.getString(cacheKey);
      final List<dynamic> jsonList = jsonDecode(jsonString!);

      return jsonList.map((json) {
        return CityWeather.fromJson(json, json['province_name'] ?? 'Unknown');
      }).toList();
    } else {
      throw Exception('No internet and no cached data available.');
    }
  }

  Future<CityWeather> fetchCityDetail(String cityName) async {
    final weatherUrl = Uri.parse('$baseUrl/weather?q=$cityName,PH&units=metric&appid=$apiKey');
    final forecastUrl = Uri.parse('$baseUrl/forecast?q=$cityName,PH&units=metric&appid=$apiKey');

    final weatherRes = await http.get(weatherUrl);
    final forecastRes = await http.get(forecastUrl);

    if (weatherRes.statusCode == 200 && forecastRes.statusCode == 200) {
      final weatherJson = jsonDecode(weatherRes.body);
      final forecastJson = jsonDecode(forecastRes.body);

      String province = 'Philippines';
      for(var c in targetCities) {
        if(c['city']!.contains(cityName)) province = c['province']!;
      }

      var city = CityWeather.fromJson(weatherJson, province);
      
      List<dynamic> list = forecastJson['list'];

      // Hourly Forecast (Next 8 items = 24 hours)
      List<HourlyForecast> hourlyList = [];
      for (var i = 0; i < 8 && i < list.length; i++) {
        var item = list[i];
        DateTime date = DateTime.parse(item['dt_txt']);
        hourlyList.add(HourlyForecast(
          time: DateFormat('h a').format(date),
          temp: (item['main']['temp'] as num).round(),
          condition: item['weather'][0]['main']
        ));
      }

      // Daily Forecast
      List<DailyForecast> dailyList = [];
      Set<String> processedDays = {};
      for (var item in list) {
        DateTime date = DateTime.parse(item['dt_txt']);
        String dayName = DateFormat('EEE').format(date);
        if (date.hour == 12 && !processedDays.contains(dayName)) {
           dailyList.add(DailyForecast(
             day: dayName,
             high: (item['main']['temp_max'] as num).round(),
             low: (item['main']['temp_min'] as num).round(),
             condition: item['weather'][0]['main']
           ));
           processedDays.add(dayName);
        }
      }

      return CityWeather(
        cityName: city.cityName, province: city.province,
        temperature: city.temperature, condition: city.condition,
        humidity: city.humidity, windSpeed: city.windSpeed,
        forecast: dailyList, hourly: hourlyList
      );
    } else {
      throw Exception('Failed to load details');
    }
  }
}