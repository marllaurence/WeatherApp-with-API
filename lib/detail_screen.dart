import 'package:flutter/material.dart';
import 'models.dart';
import 'service.dart';
import 'utils.dart';

class CityDetailScreen extends StatefulWidget {
  final String cityName;
  final WeatherService weatherService;

  CityDetailScreen({required this.cityName, required this.weatherService});

  @override
  State<CityDetailScreen> createState() => _CityDetailScreenState();
}

class _CityDetailScreenState extends State<CityDetailScreen> {
  late Future<CityWeather> _detailFuture;

  @override
  void initState() {
    super.initState();
    _detailFuture = widget.weatherService.fetchCityDetail(widget.cityName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(widget.cityName, style: TextStyle(color: Colors.white)),
        leading: BackButton(color: Colors.white),
        backgroundColor: Colors.transparent,
      ),
      body: FutureBuilder<CityWeather>(
        future: _detailFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return Center(child: CircularProgressIndicator()); // Use default spinner for detail is fine
          
          if (snapshot.hasError) return Center(child: Text('Error loading details'));
          
          return _buildDetailView(snapshot.data!);
        },
      ),
    );
  }

  Widget _buildDetailView(CityWeather w) {
    bool isRainy = w.condition.toLowerCase().contains('rain');
    var gradientColors = isRainy 
        ? [Color(0xFF37474F), Color(0xFF263238)]
        : [Color(0xFF42A5F5), Color(0xFF1565C0)];

    return SingleChildScrollView(
      child: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(top: 110, bottom: 50),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: gradientColors,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40)
              ),
              boxShadow: [BoxShadow(color: gradientColors[0].withOpacity(0.4), blurRadius: 20, offset: Offset(0, 10))]
            ),
            child: Column(
              children: [
                Icon(getWeatherIcon(w.condition), size: 70, color: Colors.white),
                SizedBox(height: 10),
                Text('${w.temperature}°', style: TextStyle(fontSize: 90, fontWeight: FontWeight.w200, color: Colors.white)),
                Text(w.condition, style: TextStyle(fontSize: 22, color: Colors.white70, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          
          Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stats
                Row(
                  children: [
                    _buildStatCard('Humidity', '${w.humidity}%', Icons.water_drop_rounded, Colors.blue),
                    SizedBox(width: 16),
                    _buildStatCard('Wind', '${w.windSpeed.toInt()} km/h', Icons.air_rounded, Colors.teal),
                  ],
                ),
                SizedBox(height: 32),

                // Hourly Forecast (Horizontal)
                Text('Hourly Forecast', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
                SizedBox(height: 16),
                
                SizedBox(
                  height: 110,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: w.hourly.length,
                    itemBuilder: (context, index) {
                      final hour = w.hourly[index];
                      return Container(
                        margin: EdgeInsets.only(right: 12),
                        padding: EdgeInsets.all(12),
                        width: 80,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(hour.time, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                            SizedBox(height: 8),
                            Icon(getWeatherIcon(hour.condition), size: 24, color: getWeatherColor(hour.condition)),
                            SizedBox(height: 8),
                            Text('${hour.temp}°', style: TextStyle(fontSize: 16)),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: 32),
                
                // Daily Forecast
                Text('5-Day Forecast', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
                SizedBox(height: 16),
                
                ...w.forecast.map((day) => Container(
                  margin: EdgeInsets.only(bottom: 12),
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(day.day, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Row(
                        children: [
                          Icon(getWeatherIcon(day.condition), size: 20, color: getWeatherColor(day.condition)),
                          SizedBox(width: 8),
                          Text(day.condition, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                        ],
                      ),
                      Text('${day.high}° / ${day.low}°', style: TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ))
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 28),
            ),
            SizedBox(height: 12),
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
            Text(label, style: TextStyle(color: Colors.grey, fontSize: 14))
          ],
        ),
      ),
    );
  }
}