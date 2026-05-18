import 'package:flutter/material.dart';
import '../utils/app_strings.dart';
import '../utils/text_formats.dart';
import 'result_ccca_screen.dart';

class ConverterCCCAScreen extends StatefulWidget {
  const ConverterCCCAScreen({super.key});
  
  @override
  State<ConverterCCCAScreen> createState() => _ConverterCCCAScreenState();
}

class _ConverterCCCAScreenState extends State<ConverterCCCAScreen> {
  final _formKey = GlobalKey<FormState>();
  String _selectedType = AppStrings.monophase;
  String _selectedFormat = AppStrings.cccaStar;
  Set<String> _selectedData = {};

  final _controllers = {
    AppStrings.dataAmplitudeModulation: TextEditingController(),
    AppStrings.dataInputVoltage: TextEditingController(),
    AppStrings.dataResistance: TextEditingController(),
    AppStrings.dataLoadInductance: TextEditingController(),
    AppStrings.dataReferenceFrequency: TextEditingController(),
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
      
      final data = CccaInputData(
        type: _selectedType,
        format: _selectedFormat,
        ampModulation: parseValue(_controllers[AppStrings.dataAmplitudeModulation]!.text),
        voltage: parseValue(_controllers[AppStrings.dataInputVoltage]!.text),
        resistance: parseValue(_controllers[AppStrings.dataResistance]!.text),
        inductance: parseValue(_controllers[AppStrings.dataLoadInductance]!.text),
        frequency: parseValue(_controllers[AppStrings.dataReferenceFrequency]!.text),
      );
      Navigator.push(context, MaterialPageRoute(builder: (context) => ResultCCCAScreen(data: data)));
    }
  }

  void _onDataSelectionChanged(Set<String> selected) {
    setState(() => _selectedData = selected);
  }

  String _getImagePathForSelection() {
    String type = _selectedType == AppStrings.monophase ? 'mono' : 'tri';
    
    if (_selectedType == AppStrings.threephase) {
      String format = _selectedFormat == AppStrings.cccaStar ? 'star' : 'delta';
      return 'images/ccca_${type}_${format}.png';
    }
    
    return 'images/ccca_$type.png';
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
    bool isThreePhase = _selectedType == AppStrings.threephase;

    final List<String> dataOptions = [
      AppStrings.dataAmplitudeModulation,
      AppStrings.dataInputVoltage,
      AppStrings.dataResistance,
      AppStrings.dataLoadInductance,
      AppStrings.dataReferenceFrequency,
    ];

    final String currentImagePath = _getImagePathForSelection();

    return Scaffold(
      appBar: AppBar(title: const Text('Inversores CC/CA')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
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

              _buildDropdown(_selectedType, 'Tipo de Inversor', [AppStrings.monophase, AppStrings.threephase],
                  (val) => setState(() { _selectedType = val!; _selectedData.clear(); })),
              if (isThreePhase)
                _buildDropdown(_selectedFormat, 'Ligação da Carga', [AppStrings.cccaStar, AppStrings.cccaDelta],
                    (val) => setState(() { _selectedFormat = val!; _selectedData.clear(); })),
              const SizedBox(height: 16),
              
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
      AppStrings.dataAmplitudeModulation: '',
      AppStrings.dataInputVoltage: 'V',
      AppStrings.dataResistance: TextFormats.ohm,
      AppStrings.dataLoadInductance: 'mH',
      AppStrings.dataReferenceFrequency: 'Hz',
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