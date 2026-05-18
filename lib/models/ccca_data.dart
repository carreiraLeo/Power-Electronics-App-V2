// Classe de dados para passar os parâmetros do conversor CC/CA
class CccaInputData {
  final String type, format;
  final double ampModulation, voltage, resistance, inductance, frequency;

  CccaInputData({
    required this.type,
    required this.format,
    required this.ampModulation,
    required this.voltage,
    required this.resistance,
    required this.inductance,
    required this.frequency,
  });
}