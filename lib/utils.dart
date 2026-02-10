import 'package:flutter/material.dart';

IconData getWeatherIcon(String c) {
  switch (c.toLowerCase()) {
    case 'sunny': return Icons.wb_sunny;
    case 'cloudy': return Icons.cloud;
    case 'rainy': return Icons.umbrella;
    case 'partly cloudy': return Icons.cloud_queue;
    default: return Icons.wb_cloudy;
  }
}

Color getWeatherColor(String c) {
  switch (c.toLowerCase()) {
    case 'sunny': return Colors.orange;
    case 'cloudy': return Colors.blueGrey;
    case 'rainy': return Colors.indigo;
    case 'partly cloudy': return Colors.lightBlue;
    default: return Colors.grey;
  }
}