import 'package:flutter/material.dart';
import 'converter_cacc_screen.dart';
import 'converter_cccc_screen.dart';
import 'converter_ccca_screen.dart';

class CalculationsPage extends StatelessWidget {
  const CalculationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dimensionamentos'),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  elevation: 2,
                  child: const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      "Selecione o tipo de conversor para realizar os dimensionamentos.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const ConverterCACCScreen()));
                  },
                  child: const Text('Conversores CA/CC'),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const ConverterCCCCScreen()));
                  },
                  child: const Text('Conversores CC/CC'),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const ConverterCCCAScreen()));
                  },
                  child: const Text('Conversores CC/CA'),
                ),
                const Spacer(flex: 2),
              ],
            ),
          ),
          const Positioned(
            bottom: 15,
            left: 20,
            child: Text(
              '',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}