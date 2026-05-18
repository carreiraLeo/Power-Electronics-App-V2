import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import '../utils/app_strings.dart';
import '../utils/text_formats.dart';
import 'dart:math';

class CcccInputData {
  final String load;
  double initialVoltage, finalVoltage, resistance, cycle, loadIndutance,
         filterIndutance, filterCapacitance, currentOscilation, voltageOscilation, frequency;

  CcccInputData({
    required this.load, required this.initialVoltage, required this.finalVoltage,
    required this.resistance, required this.cycle, required this.loadIndutance,
    required this.filterIndutance, required this.filterCapacitance,
    required this.currentOscilation, required this.voltageOscilation, required this.frequency,
  });
}

class ResultCCCCScreen extends StatefulWidget {
  final CcccInputData data;
  const ResultCCCCScreen({super.key, required this.data});

  @override
  State<ResultCCCCScreen> createState() => _ResultCCCCScreenState();
}

class _ResultCCCCScreenState extends State<ResultCCCCScreen> {
  late Map<String, double> results;
  late Map<String, List<Widget>> _formulasMap;

  @override
  void initState() {
    super.initState();
    _calculateResults();
    _generateFormulas(); 
  }

  void _calculateResults() {
    results = {};
    widget.data.loadIndutance /= 1000;
    widget.data.filterIndutance /= 1000;
    widget.data.filterCapacitance /= 1e6;

    switch (widget.data.load) {
      case AppStrings.ccccRLoad: _calcRLoad(); break;
      case AppStrings.ccccRLLoad: _calcRLLoad(); break;
      case AppStrings.ccccLCFilter: _calcLCFilter(); break;
    }
  }

  void _generateFormulas() {
    _formulasMap = {};
    final isRL = widget.data.load == AppStrings.ccccRLLoad;
    final isLC = widget.data.load == AppStrings.ccccLCFilter;

    _formulasMap['Valores de Entrada'] = [
      const _FormulaText(r'I_s = I_o \cdot D'),
    ];

    _formulasMap['Valores Médios de Saída'] = [
      const _FormulaText(r'V_o = V_{in} \cdot D'),
      const _FormulaText(r'I_o = \frac{V_o}{R}'),
    ];

    _formulasMap['Chaveamento'] = [
      const _FormulaText(r'I_{ch}(avg) = I_o \cdot D'),
      const _FormulaText(r'I_D(avg) = I_o \cdot (1-D)'),
    ];

    _formulasMap['Potências'] = [
      const _FormulaText(r'P_{in} = V_{in} \cdot I_s'),
      const _FormulaText(r'P_o = V_o \cdot I_o'),
    ];

    if (isRL || isLC) {
      _formulasMap['Oscilação da Corrente'] = [
        const _FormulaText(r'\Delta I_o = \frac{V_o \cdot (1-D)}{f \cdot L}'),
      ];
    }

    if (isLC) {
      _formulasMap['Oscilação da Tensão'] = [
        const _FormulaText(r'\frac{\Delta V_o}{V_o} = \frac{1-D}{8 \cdot L \cdot C \cdot f^2}'),
      ];
    }
    
    if (isRL || isLC) {
      List<Widget> minValuesFormulas = [
        const _FormulaText(r'L_{min} = \frac{(1-D) \cdot R}{2f}'),
      ];
      if (isLC) {
        minValuesFormulas.add(const _FormulaText(r'C_{min} = \frac{1-D}{16 \cdot L \cdot f^2}'));
      }
      _formulasMap['Valores Mínimos (Modo Contínuo)'] = minValuesFormulas;
    }
  }

  void _resolveBaseValues() {
    if (widget.data.cycle == 0 && widget.data.initialVoltage != 0) {
      widget.data.cycle = widget.data.finalVoltage / widget.data.initialVoltage;
    }
    if (widget.data.initialVoltage == 0 && widget.data.cycle != 0) {
      widget.data.initialVoltage = widget.data.finalVoltage / widget.data.cycle;
    }
    if (widget.data.finalVoltage == 0) {
      widget.data.finalVoltage = widget.data.cycle * widget.data.initialVoltage;
    }
    
    results['cycle'] = widget.data.cycle;
    results['initialVoltage'] = widget.data.initialVoltage;
    results['avgVoltage'] = widget.data.finalVoltage;
    results['avgCurrent'] = results['avgVoltage']! / widget.data.resistance;
    results['sourceCurrent'] = results['avgCurrent']! * results['cycle']!;
    results['transistorCurrent'] = results['avgCurrent']! * results['cycle']!;
    results['diodeCurrent'] = results['avgCurrent']! * (1 - results['cycle']!);
    results['sourcePower'] = results['initialVoltage']! * results['sourceCurrent']!;
    results['avgPower'] = results['avgVoltage']! * results['avgCurrent']!;
  }
  
  void _calcRLoad() {
    _resolveBaseValues();
  }

  void _calcRLLoad() {
    _resolveBaseValues();
    
    double minIndutance = (1 - results['cycle']!) * widget.data.resistance / (2 * widget.data.frequency);
    results['minIndutance'] = minIndutance;

    if (widget.data.currentOscilation == 0) {
      double inductance = widget.data.loadIndutance == 0 ? minIndutance : widget.data.loadIndutance;
      results['finalCurrentOscilation'] = results['avgVoltage']! * (1 - results['cycle']!) / (widget.data.frequency * inductance);
    } else {
      results['finalCurrentOscilation'] = results['avgCurrent']! * widget.data.currentOscilation / 100;
    }

    if (widget.data.loadIndutance == 0) {
      results['finalLoadIndutance'] = results['avgVoltage']! * (1 - results['cycle']!) / (widget.data.frequency * results['finalCurrentOscilation']!);
    } else {
      results['finalLoadIndutance'] = widget.data.loadIndutance;
    }
  }

  void _calcLCFilter() {
    _resolveBaseValues();
    
    double minIndutance = (1 - results['cycle']!) * widget.data.resistance / (2 * widget.data.frequency);
    results['minIndutance'] = minIndutance;
    
    if (widget.data.currentOscilation == 0) {
      double ind = widget.data.filterIndutance == 0 ? minIndutance : widget.data.filterIndutance;
      results['finalCurrentOscilation'] = results['avgVoltage']! * (1 - results['cycle']!) / (widget.data.frequency * ind);
    } else {
      results['finalCurrentOscilation'] = results['avgCurrent']! * widget.data.currentOscilation / 100;
    }
    
    if (widget.data.filterIndutance == 0) {
      results['finalFilterIndutance'] = results['avgVoltage']! * (1 - results['cycle']!) / (widget.data.frequency * results['finalCurrentOscilation']!);
    } else {
      results['finalFilterIndutance'] = widget.data.filterIndutance;
    }
    
    double minCapacitance = (1 - results['cycle']!) / (16 * results['finalFilterIndutance']! * pow(widget.data.frequency, 2));
    results['minCapacitance'] = minCapacitance;
    
    if (widget.data.voltageOscilation == 0) {
      double cap = widget.data.filterCapacitance == 0 ? minCapacitance : widget.data.filterCapacitance;
      results['finalVoltageOscilationPercentage'] = (1 - results['cycle']!) / (8 * results['finalFilterIndutance']! * cap * pow(widget.data.frequency, 2));
      results['finalVoltageOscilation'] = results['finalVoltageOscilationPercentage']! * results['avgVoltage']!;
    } else {
      results['finalVoltageOscilation'] = results['avgVoltage']! * widget.data.voltageOscilation / 100;
    }

    if (widget.data.filterCapacitance == 0) {
       results['finalFilterCapacitance'] = (1 - results['cycle']!) / (8 * results['finalFilterIndutance']! * (results['finalVoltageOscilation']! / results['avgVoltage']!) * pow(widget.data.frequency, 2));
    } else {
      results['finalFilterCapacitance'] = widget.data.filterCapacitance;
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isRL = widget.data.load == AppStrings.ccccRLLoad;
    bool isLC = widget.data.load == AppStrings.ccccLCFilter;
    
    return Scaffold(
      appBar: AppBar(title: const Text('Resultados CC/CC - Buck')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _ResultCard(
              title: 'Valores de Entrada',
              formulas: _formulasMap['Valores de Entrada'] ?? [],
              children: [
                _ResultRow(label1: 'Vin', value1: TextFormats.notationValue(results['initialVoltage'] ?? 0, 'V'),
                           label2: 'Is', value2: TextFormats.notationValue(results['sourceCurrent'] ?? 0, 'A'))
              ]),
            _ResultCard(
              title: 'Valores Médios de Saída',
              formulas: _formulasMap['Valores Médios de Saída'] ?? [],
              children: [
                _ResultRow(label1: 'Vo(avg)', value1: TextFormats.notationValue(results['avgVoltage'] ?? 0, 'V'),
                           label2: 'Io(avg)', value2: TextFormats.notationValue(results['avgCurrent'] ?? 0, 'A'))
              ]),
            _ResultCard(
              title: 'Chaveamento',
              formulas: _formulasMap['Chaveamento'] ?? [],
              children: [
                Text('Ciclo de Trabalho (D) = ${(results['cycle'] ?? 0).toStringAsFixed(3)}', textAlign: TextAlign.center),
                const SizedBox(height: 16),
                _ResultRow(label1: 'Ich(avg)', value1: TextFormats.notationValue(results['transistorCurrent'] ?? 0, 'A'),
                           label2: 'ID(avg)', value2: TextFormats.notationValue(results['diodeCurrent'] ?? 0, 'A'))
              ]),
            _ResultCard(
              title: 'Potências',
              formulas: _formulasMap['Potências'] ?? [],
              children: [
                _ResultRow(label1: 'Pin', value1: TextFormats.notationValue(results['sourcePower'] ?? 0, 'W'),
                           label2: 'Po', value2: TextFormats.notationValue(results['avgPower'] ?? 0, 'W'))
              ]),
            if (isRL || isLC) _ResultCard(
              title: 'Oscilação da Corrente',
              formulas: _formulasMap['Oscilação da Corrente'] ?? [],
              children: [
                Text('${TextFormats.delta}Io = ${TextFormats.notationValue(results['finalCurrentOscilation'] ?? 0, "A")}', textAlign: TextAlign.center),
              ]),
            if (isLC) _ResultCard(
              title: 'Oscilação da Tensão',
              formulas: _formulasMap['Oscilação da Tensão'] ?? [],
              children: [
                Text('${TextFormats.delta}Vo = ${TextFormats.notationValue(results['finalVoltageOscilation'] ?? 0, "V")}', textAlign: TextAlign.center),
              ]),
            _ResultCard(title: 'Valores de Carga/Filtro', children: [
                Text('R = ${TextFormats.notationValue(widget.data.resistance, TextFormats.ohm)}', textAlign: TextAlign.center),
                if(isRL) ...[ const SizedBox(height: 8), Text('L = ${TextFormats.notationValue(results['finalLoadIndutance'] ?? 0, "H")}', textAlign: TextAlign.center)],
                if(isLC) ...[ const SizedBox(height: 8), Text('L = ${TextFormats.notationValue(results['finalFilterIndutance'] ?? 0, "H")}', textAlign: TextAlign.center)],
                if(isLC) ...[ const SizedBox(height: 8), Text('C = ${TextFormats.notationValue(results['finalFilterCapacitance'] ?? 0, "F")}', textAlign: TextAlign.center)],
            ]),
            if (isRL || isLC) _ResultCard(
              title: 'Valores Mínimos (Modo Contínuo)',
              formulas: _formulasMap['Valores Mínimos (Modo Contínuo)'] ?? [],
              children: [
                Text('Lmin = ${TextFormats.notationValue(results['minIndutance'] ?? 0, "H")}', textAlign: TextAlign.center),
                if (isLC) ...[
                  const SizedBox(height: 8),
                  Text('Cmin = ${TextFormats.notationValue(results['minCapacitance'] ?? 0, "F")}', textAlign: TextAlign.center),
                ]
              ]),
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatefulWidget {
  final String title;
  final List<Widget> children;
  final List<Widget> formulas;

  const _ResultCard({
    required this.title,
    required this.children,
    this.formulas = const [],
  });

  @override
  State<_ResultCard> createState() => _ResultCardState();
}

class _ResultCardState extends State<_ResultCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: InkWell(
        onTap: () {
          if (widget.formulas.isNotEmpty) {
            setState(() {
              _isExpanded = !_isExpanded;
            });
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  if (widget.formulas.isNotEmpty)
                    Icon(_isExpanded ? Icons.expand_less : Icons.expand_more),
                ],
              ),
              const Divider(height: 24),
              ...widget.children,
              if (_isExpanded && widget.formulas.isNotEmpty) ...[
                const Divider(height: 32, thickness: 1, indent: 20, endIndent: 20),
                ...widget.formulas,
              ]
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  final String label1, value1, label2, value2;
  const _ResultRow({required this.label1, required this.value1, required this.label2, required this.value2});
  
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text('$label1 = $value1', textAlign: TextAlign.center)),
        Expanded(child: Text('$label2 = $value2', textAlign: TextAlign.center)),
      ],
    );
  }
}

class _FormulaText extends StatelessWidget {
  final String formula;

  const _FormulaText(this.formula);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Center(
        child: Math.tex(
          formula,
          mathStyle: MathStyle.display,
          textStyle: TextStyle(
            fontSize: 17,
            color: Colors.grey[850],
          ),
        ),
      ),
    );
  }
}