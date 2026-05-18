import 'package:flutter/material.dart';
import '../utils/app_strings.dart';
import '../utils/text_formats.dart';
import 'result_cccc_screen.dart';

class ConverterCCCCScreen extends StatefulWidget {
  const ConverterCCCCScreen({super.key});

  @override
  State<ConverterCCCCScreen> createState() => _ConverterCCCCScreenState();
}

class _ConverterCCCCScreenState extends State<ConverterCCCCScreen> {
  final _formKey = GlobalKey<FormState>();

  String _selectedLoad = AppStrings.ccccRLoad;
  Set<String> _selectedData = {};

  final _controllers = {
    AppStrings.dataInputVoltage: TextEditingController(),
    AppStrings.dataOutputVoltage: TextEditingController(),
    AppStrings.dataResistance: TextEditingController(),
    AppStrings.dataDutyCycle: TextEditingController(),
    AppStrings.dataLoadInductance: TextEditingController(),
    AppStrings.dataFilterInductance: TextEditingController(),
    AppStrings.dataFilterCapacitance: TextEditingController(),
    AppStrings.dataCurrentOscilation: TextEditingController(),
    AppStrings.dataVoltageOscilation: TextEditingController(),
    AppStrings.dataSwitchingFrequency: TextEditingController(),
  };

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  bool _validateSelectedFields() {
    FocusScope.of(context).unfocus();
    if (_selectedData.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, selecione pelo menos um dado disponível.')),
      );
      return false;
    }
    for (String key in _selectedData) {
      final controller = _controllers[key]!;
      if (controller.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('O campo "$key" é obrigatório.')),
        );
        return false;
      }
      if (double.tryParse(controller.text.replaceAll(',', '.')) == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Por favor, insira um número válido no campo "$key".')),
        );
        return false;
      }
    }
    return true;
  }

  void _navigateToResults() {
    if (_validateSelectedFields()) {
      double parseValue(String text) => double.tryParse(text.replaceAll(',', '.')) ?? 0.0;
      
      final data = CcccInputData(
        load: _selectedLoad,
        initialVoltage: parseValue(_controllers[AppStrings.dataInputVoltage]!.text),
        finalVoltage: parseValue(_controllers[AppStrings.dataOutputVoltage]!.text),
        resistance: parseValue(_controllers[AppStrings.dataResistance]!.text),
        cycle: parseValue(_controllers[AppStrings.dataDutyCycle]!.text),
        loadIndutance: parseValue(_controllers[AppStrings.dataLoadInductance]!.text),
        filterIndutance: parseValue(_controllers[AppStrings.dataFilterInductance]!.text),
        filterCapacitance: parseValue(_controllers[AppStrings.dataFilterCapacitance]!.text),
        currentOscilation: parseValue(_controllers[AppStrings.dataCurrentOscilation]!.text),
        voltageOscilation: parseValue(_controllers[AppStrings.dataVoltageOscilation]!.text),
        frequency: parseValue(_controllers[AppStrings.dataSwitchingFrequency]!.text),
      );
      Navigator.push(context, MaterialPageRoute(builder: (context) => ResultCCCCScreen(data: data)));
    }
  }
  
  String _getImagePathForSelection() {
    String load;
    switch (_selectedLoad) {
      case AppStrings.ccccRLLoad:
        load = 'rl';
        break;
      case AppStrings.ccccLCFilter:
        load = 'lc';
        break;
      default: // ccccRLoad
        load = 'r';
    }
    return 'images/cccc_$load.png';
  }

  void _showImageDialog(String imagePath) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(10),
          child: GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: InteractiveViewer(
              child: Image.asset(
                imagePath,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.white,
                    child: const Center(
                      child: Text("Imagem não encontrada.", style: TextStyle(color: Colors.red)),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  List<String> _getAvailableDataOptions() {
    switch (_selectedLoad) {
      case AppStrings.ccccRLoad:
        return [
          AppStrings.dataInputVoltage, AppStrings.dataOutputVoltage,
          AppStrings.dataResistance, AppStrings.dataDutyCycle
        ];
      case AppStrings.ccccRLLoad:
        return [
          AppStrings.dataInputVoltage, AppStrings.dataOutputVoltage,
          AppStrings.dataResistance, AppStrings.dataDutyCycle,
          AppStrings.dataLoadInductance, AppStrings.dataCurrentOscilation,
          AppStrings.dataSwitchingFrequency
        ];
      case AppStrings.ccccLCFilter:
        return [
          AppStrings.dataInputVoltage, AppStrings.dataOutputVoltage,
          AppStrings.dataResistance, AppStrings.dataDutyCycle,
          AppStrings.dataFilterInductance, AppStrings.dataFilterCapacitance,
          AppStrings.dataCurrentOscilation, AppStrings.dataVoltageOscilation,
          AppStrings.dataSwitchingFrequency
        ];
      default:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final String currentImagePath = _getImagePathForSelection();

    return Scaffold(
      appBar: AppBar(title: const Text('Chopper Abaixador - Buck')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GestureDetector(
                onTap: () => _showImageDialog(currentImagePath),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 24.0),
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Image.asset(
                    currentImagePath,
                    height: 150,
                    errorBuilder: (context, error, stackTrace) {
                      return const SizedBox(
                        height: 150,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.image_not_supported_outlined, color: Colors.grey, size: 48),
                              SizedBox(height: 8),
                              Text("Diagrama indisponível", style: TextStyle(color: Colors.grey)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              _buildDropdown(
                _selectedLoad, 'Tipo de Carga',
                [AppStrings.ccccRLoad, AppStrings.ccccRLLoad, AppStrings.ccccLCFilter],
                (val) => setState(() {
                  _selectedLoad = val!;
                  _selectedData.clear();
                }),
              ),
              _buildMultiSelect(_getAvailableDataOptions(), (selected) => setState(() => _selectedData = selected)),
              ..._buildVisibleTextFields(),
              const SizedBox(height: 24),
              ElevatedButton(onPressed: _navigateToResults, child: const Text('Resultados')),
            ],
          ),
        ),
      ),
    );
  }
  List<Widget> _buildVisibleTextFields() {
    final List<Widget> fields = []; 
    
    final Map<String, String> units = {
        AppStrings.dataInputVoltage: 'V', AppStrings.dataOutputVoltage: 'V',
        AppStrings.dataResistance: TextFormats.ohm, AppStrings.dataDutyCycle: '(0-1)',
        AppStrings.dataLoadInductance: 'mH', AppStrings.dataFilterInductance: 'mH',
        AppStrings.dataFilterCapacitance: 'µF', AppStrings.dataCurrentOscilation: '%',
        AppStrings.dataVoltageOscilation: '%', AppStrings.dataSwitchingFrequency: 'Hz',
    };
    final orderedKeys = units.keys.where((key) => _selectedData.contains(key));
    for (String key in orderedKeys) {
      fields.add(_buildTextField(_controllers[key]!, key, units[key]!));
    }
    return fields;
  }
  
  Widget _buildDropdown(String value, String label, List<String> items, ValueChanged<String?> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: DropdownButtonFormField<String>(
        value: value, 
        decoration: InputDecoration(labelText: label),
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: onChanged,
      ),
    );
  }
  
  Widget _buildMultiSelect(List<String> items, Function(Set<String>) onSelectionChanged) {
     return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
       child: InputDecorator(
         decoration: const InputDecoration(labelText: 'Dados Disponíveis'),
         child: Wrap(
           spacing: 8.0,
           runSpacing: 4.0,
           children: items.map((item) => FilterChip(
             label: Text(item), 
             selected: _selectedData.contains(item),
             onSelected: (selected) {
               setState(() {
                 if (selected) {
                   _selectedData.add(item);
                 } else {
                   _selectedData.remove(item);
                 }
                 onSelectionChanged(_selectedData);
               });
             },
           )).toList(),
         ),
       ),
     );
  }

  Widget _buildTextField(TextEditingController controller, String label, String unit) {
    final String labelWithUnit = unit.isNotEmpty ? '$label ($unit)' : label;
    
    return Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: labelWithUnit,
        ),
      ),
    );
  }
}