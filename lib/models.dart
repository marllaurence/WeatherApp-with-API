class DailyForecast {
  final String day;
  final int high;
  final int low;
  final String condition;

  DailyForecast({
    required this.day,
    required this.high,
    required this.low,
    required this.condition,
  });

  factory DailyForecast.fromJson(Map<String, dynamic> json) {
    return DailyForecast(
      day: '', // Set in service
      high: (json['main']['temp_max'] as num).round(),
      low: (json['main']['temp_min'] as num).round(),
      condition: json['weather'][0]['main'],
    );
  }
}

// NEW CLASS: Holds data for a specific hour (e.g., "3 PM")
class HourlyForecast {
  final String time;
  final int temp;
  final String condition;

  HourlyForecast({
    required this.time,
    required this.temp,
    required this.condition,
  });
}

class CityWeather {
  final String cityName;
  final String province;
  final int temperature;
  final String condition;
  final int humidity;
  final double windSpeed;
  final List<DailyForecast> forecast;
  final List<HourlyForecast> hourly; // NEW: List of hourly data

  CityWeather({
    required this.cityName,
    required this.province,
    required this.temperature,
    required this.condition,
    required this.humidity,
    required this.windSpeed,
    required this.forecast,
    required this.hourly, // NEW
  });

  factory CityWeather.fromJson(Map<String, dynamic> json, String provinceName) {
    return CityWeather(
      cityName: json['name'],
      province: provinceName,
      temperature: (json['main']['temp'] as num).round(),
      condition: json['weather'][0]['main'],
      humidity: json['main']['humidity'],
      windSpeed: (json['wind']['speed'] as num).toDouble(),
      forecast: [],
      hourly: [], // Default empty
    );
  }
}