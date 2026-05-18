// Classe de dados para passar os parâmetros do conversor CC/CC
class CcccInputData {
  final String load;
  final double initialVoltage, finalVoltage, resistance, cycle, loadIndutance,
         filterIndutance, filterCapacitance, currentOscilation, voltageOscilation, frequency;

  CcccInputData({
    required this.load,
    required this.initialVoltage,
    required this.finalVoltage,
    required this.resistance,
    required this.cycle,
    required this.loadIndutance,
    required this.filterIndutance,
    required this.filterCapacitance,
    required this.currentOscilation,
    required this.voltageOscilation,
    required this.frequency,
  });
}