import 'package:flutter/material.dart';
import 'screens/main_activity.dart'; 

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF74AD85); 
    
    final colorScheme = ColorScheme.fromSeed(seedColor: primaryColor);

    return MaterialApp(
      title: 'App Didático',
      theme: ThemeData(
        colorScheme: colorScheme.copyWith(
          background: Colors.grey[50], 
          surface: Colors.white,
          onSurface: Colors.black87, 
        ),

        useMaterial3: true,

        appBarTheme: const AppBarTheme(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 2,
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),

        scaffoldBackgroundColor: Colors.grey[50],
        cardTheme: const CardThemeData(
          color: Colors.white,
          elevation: 2,
        ),
        
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: primaryColor, width: 2),
          ),
        ),
      ),
      home: const MainActivity(),
    );
  }
}