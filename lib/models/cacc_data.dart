// Classe de dados para passar os parâmetros do conversor CA/CC
class CaccInputData {
  final String type, wave, load;
  final double voltage, peakVoltage, resistance, oscilation, capacitance, frequency, power, powerRMS;

  CaccInputData({
    required this.type,
    required this.wave,
    required this.load,
    required this.voltage,
    required this.peakVoltage,
    required this.resistance,
    required this.oscilation,
    required this.capacitance,
    required this.frequency,
    required this.power,
    required this.powerRMS,
  });
}