import 'dart:math';
import 'package:flutter/material.dart';
import 'calculations_page.dart';
import 'category_select_screen.dart';
import 'about_screen.dart';

class MainActivity extends StatelessWidget {
  const MainActivity({super.key});

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    const double maxLogoWidth = 400.0;
    final double logoWidth = min(screenSize.width * 0.6, maxLogoWidth);

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(flex: 2),
                  Center(
                    child: SizedBox(
                      width: logoWidth,
                      child: Image.asset('assets/logo_ufla_transparente.png'),
                    ),
                  ),
                  const SizedBox(height: 60),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const CategorySelectScreen()),
                      );
                    },
                    child: const Text('Quiz Teórico'),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const CalculationsPage()),
                      );
                    },
                    child: const Text('Dimensionamentos'),
                  ),
                  const Spacer(flex: 3),
                ],
              ),
            ),
          ),

          Positioned(
            top: 40.0, 
            right: 16.0, 
            child: IconButton(
              icon: Icon(
                Icons.info_outline,
                color: Colors.grey[700], 
                size: 28.0, 
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AboutScreen()),
                );
              },
              tooltip: 'Sobre o Projeto',
            ),
          ),
        ],
      ),
    );
  }
}