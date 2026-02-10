import 'package:flutter/material.dart';
import 'models.dart';
import 'service.dart';
import 'utils.dart';
import 'detail_screen.dart';
import 'loading_skeleton.dart';

class WeatherScreen extends StatefulWidget {
  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final _weatherService = WeatherService();
  
  // CHANGE: Stream variable
  late Stream<List<CityWeather>> _weatherStream; 
  
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    // CHANGE: Listen to the continuous stream
    _weatherStream = _weatherService.getWeatherStream(); 
    
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('PH Weather'), centerTitle: true),
      body: Column(
        children: [
          // --- SEARCH BAR ---
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.blue.withOpacity(0.08), blurRadius: 15, offset: Offset(0, 5))
                ],
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                    hintText: 'Search city...',
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    border: InputBorder.none,
                    prefixIcon: Icon(Icons.search, color: Colors.grey),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear, color: Colors.grey),
                            onPressed: () {
                              _searchController.clear();
                              FocusScope.of(context).unfocus();
                            },
                          )
                        : null,
                    contentPadding: EdgeInsets.symmetric(vertical: 12)),
              ),
            ),
          ),

          // --- STREAM LIST ---
          Expanded(
            child: StreamBuilder<List<CityWeather>>(
              stream: _weatherStream, // Connect to Stream
              builder: (context, snapshot) {
                // Initial Loading
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return LoadingSkeleton(); 
                }

                // Error State
                if (snapshot.hasError) {
                   return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.cloud_off_rounded, size: 64, color: Colors.blueGrey),
                        SizedBox(height: 16),
                        Text('Error loading weather', style: TextStyle(color: Colors.grey[600])),
                        // Note: Retry button doesn't work easily with Streams, 
                        // usually we just let the next stream event fix it.
                      ],
                    ),
                  );
                }

                final allCities = snapshot.data!;
                final filteredCities = allCities.where((city) {
                  return city.cityName.toLowerCase().contains(_searchQuery.toLowerCase());
                }).toList();

                if (filteredCities.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 64, color: Colors.grey[300]),
                        Text('No city found', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  );
                }

                // Weather List
                return ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    itemCount: filteredCities.length,
                    itemBuilder: (context, index) {
                      final city = filteredCities[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(
                              builder: (context) => CityDetailScreen(
                                cityName: city.cityName,
                                weatherService: _weatherService
                              )
                            ));
                          },
                          child: Container(
                            padding: EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.blue.withOpacity(0.08),
                                  blurRadius: 20,
                                  offset: Offset(0, 10),
                                )
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(city.cityName, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                                    SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Icon(getWeatherIcon(city.condition), size: 16, color: Colors.grey),
                                        SizedBox(width: 4),
                                        Text(city.condition, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                                      ],
                                    ),
                                  ],
                                ),
                                Text('${city.temperature}°', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w300, color: Colors.blue[800])),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}