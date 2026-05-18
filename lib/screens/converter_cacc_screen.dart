import 'package:flutter/material.dart';
import '../utils/app_strings.dart';
import '../utils/text_formats.dart';
import 'result_cacc_screen.dart';

class ConverterCACCScreen extends StatefulWidget {
  const ConverterCACCScreen({super.key});

  @override
  State<ConverterCACCScreen> createState() => _ConverterCACCScreenState();
}

class _ConverterCACCScreenState extends State<ConverterCACCScreen> {
  final _formKey = GlobalKey<FormState>();

  String _selectedType = AppStrings.monophase;
  String _selectedWave = AppStrings.caccHalfWave;
  String _selectedLoad = AppStrings.rLoad;
  Set<String> _selectedData = {};

  final _controllers = {
    AppStrings.dataVoltageSource: TextEditingController(),
    AppStrings.dataVoltagePeak: TextEditingController(),
    AppStrings.dataResistance: TextEditingController(),
    AppStrings.dataVoltageOscilation: TextEditingController(),
    AppStrings.dataCapacitance: TextEditingController(),
    AppStrings.dataFrequency: TextEditingController(),
    AppStrings.dataPower: TextEditingController(),
    AppStrings.dataPowerRMS: TextEditingController(),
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
      
      final data = CaccInputData(
        type: _selectedType,
        wave: _selectedWave,
        load: _selectedLoad,
        voltage: parseValue(_controllers[AppStrings.dataVoltageSource]!.text),
        peakVoltage: parseValue(_controllers[AppStrings.dataVoltagePeak]!.text),
        resistance: parseValue(_controllers[AppStrings.dataResistance]!.text),
        oscilation: parseValue(_controllers[AppStrings.dataVoltageOscilation]!.text),
        capacitance: parseValue(_controllers[AppStrings.dataCapacitance]!.text),
        frequency: parseValue(_controllers[AppStrings.dataFrequency]!.text),
        power: parseValue(_controllers[AppStrings.dataPower]!.text),
        powerRMS: parseValue(_controllers[AppStrings.dataPowerRMS]!.text),
      );
      Navigator.push(context, MaterialPageRoute(builder: (context) => ResultCACCScreen(data: data)));
    }
  }

  void _onDataSelectionChanged(Set<String> selected) {
    setState(() => _selectedData = selected);
  }

  String _getImagePathForSelection() {
    String type = _selectedType == AppStrings.monophase ? 'mono' : 'trifasico';
    String wave = _selectedWave == AppStrings.caccHalfWave ? 'meia_onda' : 'onda_completa';
    return 'images/cacc_${type}_${wave}.png';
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
  
  @override
  Widget build(BuildContext context) {
    bool showMonoType = _selectedType == AppStrings.monophase;
    bool showLoad = !(_selectedType == AppStrings.monophase && _selectedWave == AppStrings.caccHalfWave);
    bool isRC = _selectedLoad == AppStrings.rcLoad;
    bool isHalfWave = _selectedWave == AppStrings.caccHalfWave;
    bool isThreePhase = _selectedType == AppStrings.threephase;

    List<String> dataOptions = (isRC && (!isHalfWave || isThreePhase))
        ? [
            AppStrings.dataVoltageSource, AppStrings.dataVoltagePeak, AppStrings.dataResistance,
            AppStrings.dataVoltageOscilation, AppStrings.dataCapacitance, AppStrings.dataFrequency,
            AppStrings.dataPower, AppStrings.dataPowerRMS
          ]
        : [
            AppStrings.dataVoltageSource, AppStrings.dataVoltagePeak, AppStrings.dataResistance,
            AppStrings.dataPower, AppStrings.dataPowerRMS
          ];
        
    final String currentImagePath = _getImagePathForSelection();

    return Scaffold(
      appBar: AppBar(title: const Text('Retificadores CA/CC')),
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

              _buildDropdown(_selectedType, 'Tipo de Retificador', [AppStrings.monophase, AppStrings.threephase], (val) => setState(() { _selectedType = val!; _selectedData.clear(); })),
              if (showMonoType) _buildDropdown(_selectedWave, 'Topologia', [AppStrings.caccHalfWave, AppStrings.caccFullWave], (val) => setState(() { _selectedWave = val!; _selectedData.clear(); })),
              if (showLoad) _buildDropdown(_selectedLoad, 'Tipo de Carga', [AppStrings.rLoad, AppStrings.rlLoad, AppStrings.rcLoad], (val) => setState(() { _selectedLoad = val!; _selectedData.clear(); })),
              
              _buildMultiSelect(dataOptions, _onDataSelectionChanged),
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
      AppStrings.dataVoltageSource: 'V', AppStrings.dataVoltagePeak: 'V', AppStrings.dataResistance: TextFormats.ohm,
      AppStrings.dataVoltageOscilation: '%', AppStrings.dataCapacitance: 'µF', AppStrings.dataFrequency: 'Hz',
      AppStrings.dataPower: 'W', AppStrings.dataPowerRMS: 'W',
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
           children: items.map((item) {
             return FilterChip(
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
             );
           }).toList(),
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