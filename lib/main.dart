import 'package:flutter/material.dart';
import 'home_screen.dart';

void main() => runApp(MaterialApp(
  title: 'PH Weather',
  debugShowCheckedModeBanner: false,
  theme: ThemeData(
    
    useMaterial3: true,

    // CHANGE 1
    scaffoldBackgroundColor: Color(0xFFF5F7FA), // Bag ong gi add

    colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),

    // CHANGE 2
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,  // Blue to transparent
      elevation: 0,                        
      centerTitle: true,                   
      titleTextStyle: TextStyle(           
        color: Colors.black87, 
        fontSize: 20, 
        fontWeight: FontWeight.bold
      ),
      iconTheme: IconThemeData(color: Colors.black87), // White to blacl
    ),
  ),
  home: WeatherScreen(),
));