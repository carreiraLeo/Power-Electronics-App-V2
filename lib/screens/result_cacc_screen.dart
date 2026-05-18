import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import '../utils/app_strings.dart';
import '../utils/text_formats.dart';
import 'dart:math';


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

class ResultCACCScreen extends StatefulWidget {
  final CaccInputData data;
  const ResultCACCScreen({super.key, required this.data});

  @override
  State<ResultCACCScreen> createState() => _ResultCACCScreenState();
}

class _ResultCACCScreenState extends State<ResultCACCScreen> {
  late Map<String, dynamic> results;
  late Map<String, List<Widget>> _formulasMap;

  @override
  void initState() {
    super.initState();
    _calculateResults();
    _generateFormulas();
  }

  void _calculateResults() {
    double pVoltage = widget.data.peakVoltage;
    if (pVoltage == 0 && widget.data.voltage != 0) {
      pVoltage = widget.data.voltage * sqrt(2);
    }
    
    results = {
      'peakVoltage': pVoltage, 'resistance': widget.data.resistance, 'avgVoltage': double.nan,
      'effectiveVoltage': double.nan, 'voltageCA': double.nan, 'avgCurrent': double.nan,
      'effectiveCurrent': double.nan, 'currentCA': double.nan, 'powerDC': double.nan,
      'powerEffective': double.nan, 'performance': double.nan, 'diodeCurrentFAV': double.nan,
      'diodeCurrentEffective': double.nan, 'diodeVoltage': double.nan, 'voltageFF': double.nan,
      'voltageRF': double.nan, 'currentFF': double.nan, 'currentRF': double.nan,
      'finalOscilation': widget.data.oscilation, 'finalCapacitance': widget.data.capacitance / 1e6
    };
    
    if (widget.data.type == AppStrings.monophase) {
      if (widget.data.wave == AppStrings.caccHalfWave) {
        _monoHalf(pVoltage);
      } else {
        _monoFull(pVoltage);
      }
    } else {
      _threePhase(pVoltage);
    }
  }

  void _monoHalf(double pVoltage) {
    results['avgVoltage'] = pVoltage / pi;
    results['effectiveVoltage'] = pVoltage / 2;
    results['voltageCA'] = sqrt(pow(results['effectiveVoltage'], 2) - pow(results['avgVoltage'], 2));

    _resolveResistance();

    results['avgCurrent'] = results['avgVoltage'] / results['resistance'];
    results['effectiveCurrent'] = results['effectiveVoltage'] / results['resistance'];
    results['currentCA'] = results['voltageCA'] / results['resistance'];
    _calculateFinalMetrics();
  }
  
  void _monoFull(double pVoltage) {
    if (widget.data.load == AppStrings.rLoad || widget.data.load == AppStrings.rlLoad) {
        results['avgVoltage'] = (2 * pVoltage) / pi;
        results['effectiveVoltage'] = pVoltage / sqrt(2);
    } else { 
        results['avgVoltage'] = pVoltage;
        results['effectiveVoltage'] = pVoltage;
    }
    
    _resolveResistance();

    results['voltageCA'] = sqrt(pow(results['effectiveVoltage'], 2) - pow(results['avgVoltage'], 2));
    results['avgCurrent'] = results['avgVoltage'] / results['resistance'];

    if (widget.data.load == AppStrings.rLoad) {
      results['effectiveCurrent'] = results['effectiveVoltage'] / results['resistance'];
      results['currentCA'] = results['voltageCA'] / results['resistance'];
    } else { 
      results['effectiveCurrent'] = results['avgCurrent'];
      results['currentCA'] = 0.0;
    }

    if (widget.data.load == AppStrings.rcLoad) {
      if (results['finalOscilation'] != 0) {
          results['finalOscilation'] = results['avgVoltage'] * results['finalOscilation'] / 100;
          results['finalCapacitance'] = pVoltage / (2 * widget.data.frequency * results['resistance'] * results['finalOscilation']);
      } else if (results['finalCapacitance'] != 0) {
          results['finalOscilation'] = pVoltage / (2 * widget.data.frequency * results['resistance'] * results['finalCapacitance']);
      }
    }
    
    results['diodeCurrentFAV'] = results['avgCurrent'] / 2;
    results['diodeCurrentEffective'] = results['effectiveCurrent'] / sqrt(2);
    results['diodeVoltage'] = 1.2 * pVoltage;
    _calculateFinalMetrics();
  }
  
  void _threePhase(double pVoltage) {
    double vL = widget.data.voltage;
    if (vL == 0 && pVoltage != 0) vL = pVoltage / sqrt(2);
    
    if (widget.data.load == AppStrings.rcLoad){
        results['avgVoltage'] = pVoltage;
        results['effectiveVoltage'] = pVoltage;
    } else {
        results['avgVoltage'] = 1.35 * vL;
        results['effectiveVoltage'] = 1.3516 * vL;
    }
    
    _resolveResistance();
    
    if (widget.data.load == AppStrings.rcLoad){
        if (results['finalOscilation'] != 0) {
            results['finalOscilation'] = results['avgVoltage'] * results['finalOscilation'] / 100;
            results['finalCapacitance'] = pVoltage / (2 * widget.data.frequency * results['resistance'] * results['finalOscilation']);

        } else if (results['finalCapacitance'] != 0) {
            results['finalOscilation'] = pVoltage / (2 * widget.data.frequency * results['resistance'] * results['finalCapacitance']);
        }
    }

    results['voltageCA'] = sqrt(pow(results['effectiveVoltage'], 2) - pow(results['avgVoltage'], 2));
    results['avgCurrent'] = results['avgVoltage'] / results['resistance'];

    if (widget.data.load == AppStrings.rLoad) {
      results['effectiveCurrent'] = results['effectiveVoltage'] / results['resistance'];
      results['currentCA'] = results['voltageCA'] / results['resistance'];
    } else { 
      results['effectiveCurrent'] = results['avgCurrent'];
      results['currentCA'] = 0.0;
    }
    
    results['diodeCurrentFAV'] = results['avgCurrent'] / 3;
    results['diodeCurrentEffective'] = results['avgCurrent'] / sqrt(3);
    results['diodeVoltage'] = 1.2 * pVoltage;
    _calculateFinalMetrics();
  }

  void _resolveResistance() {
    if (results['resistance'] == 0) {
      if (widget.data.power != 0) {
        results['resistance'] = pow(results['avgVoltage'], 2) / widget.data.power;
      } else if (widget.data.powerRMS != 0) {
        results['resistance'] = pow(results['effectiveVoltage'], 2) / widget.data.powerRMS;
      }
    }
  }

  void _calculateFinalMetrics() {
    results['powerDC'] = results['avgVoltage'] * results['avgCurrent'];
    results['powerEffective'] = results['effectiveVoltage'] * results['effectiveCurrent'];
    results['performance'] = (results['powerDC'] / results['powerEffective']) * 100;
    
    results['voltageFF'] = results['effectiveVoltage'] / results['avgVoltage'];
    results['voltageRF'] = results['voltageCA'] / results['avgVoltage'];
    results['currentFF'] = results['effectiveCurrent'] / results['avgCurrent'];
    results['currentRF'] = results['currentCA'] / results['avgCurrent'];
  }

  void _generateFormulas() {
    _formulasMap = {};
    final type = widget.data.type;
    final wave = widget.data.wave;
    final load = widget.data.load;

    _formulasMap['Valores de Tensão da Fonte'] = [
      _FormulaText(type == AppStrings.threephase ? r'Vp = V_L \cdot \sqrt{2}' : r'Vp = V_S \cdot \sqrt{2}')
    ];
    
    List<Widget> avgFormulas = [];
    if (type == AppStrings.monophase && wave == AppStrings.caccHalfWave) {
      avgFormulas.add(const _FormulaText(r'Vo(DC) = \frac{Vp}{\pi}'));
    } else if (type == AppStrings.monophase && wave == AppStrings.caccFullWave) {
      avgFormulas.add(_FormulaText(load == AppStrings.rcLoad ? r'Vo(DC) \approx Vp' : r'Vo(DC) = \frac{2 \cdot Vp}{\pi}'));
    } else if (type == AppStrings.threephase) {
      avgFormulas.add(_FormulaText(load == AppStrings.rcLoad ? r'Vo(DC) \approx Vp' : r'Vo(DC) = 1.35 \cdot V_L'));
    }
    avgFormulas.add(const _FormulaText(r'Io(DC) = \frac{Vo(DC)}{R}'));
    _formulasMap['Valores Médios'] = avgFormulas;

    List<Widget> rmsFormulas = [];
    if (type == AppStrings.monophase && wave == AppStrings.caccHalfWave) {
        rmsFormulas.add(const _FormulaText(r'Vo(rms) = \frac{Vp}{2}'));
        rmsFormulas.add(const _FormulaText(r'Io(rms) = \frac{Vo(rms)}{R}'));
    } else if (type == AppStrings.monophase && wave == AppStrings.caccFullWave) {
        rmsFormulas.add(_FormulaText(load == AppStrings.rcLoad ? r'Vo(rms) \approx Vp' : r'Vo(rms) = \frac{Vp}{\sqrt{2}}'));
        rmsFormulas.add(_FormulaText(load == AppStrings.rLoad ? r'Io(rms) = \frac{Vo(rms)}{R}' : r'Io(rms) = Io(DC)'));
    } else if (type == AppStrings.threephase) {
        rmsFormulas.add(_FormulaText(load == AppStrings.rcLoad ? r'Vo(rms) \approx Vp' : r'Vo(rms) = 1.3516 \cdot V_L'));
        rmsFormulas.add(_FormulaText(load == AppStrings.rLoad ? r'Io(rms) = \frac{Vo(rms)}{R}' : r'Io(rms) = Io(DC)'));
    }
    _formulasMap['Valores Eficazes (RMS)'] = rmsFormulas;

    _formulasMap['Valores CA (Ripple)'] = [
      const _FormulaText(r'Vo(CA) = \sqrt{Vo(rms)^2 - Vo(DC)^2}'),
      const _FormulaText(r'Io(CA) = \frac{Vo(CA)}{R}'),
    ];

    _formulasMap['Potências e Rendimento'] = [
      const _FormulaText(r'Po(DC) = Vo(DC) \cdot Io(DC)'),
      const _FormulaText(r'Po(rms) = Vo(rms) \cdot Io(rms)'),
      const _FormulaText(r'\eta = \frac{Po(DC)}{Po(rms)} \cdot 100\%'),
    ];

    _formulasMap['Fatores de Tensão'] = [
      const _FormulaText(r'FF = \frac{Vo(rms)}{Vo(DC)}'),
      const _FormulaText(r'FR = \frac{Vo(CA)}{Vo(DC)}'),
    ];
    
    _formulasMap['Fatores de Corrente'] = [
      const _FormulaText(r'FF = \frac{Io(rms)}{Io(DC)}'),
      const _FormulaText(r'FR = \frac{Io(CA)}{Io(DC)}'),
    ];

    if (wave == AppStrings.caccFullWave) {
       _formulasMap['Características do Diodo'] = [
          const _FormulaText(r'I_{F(AV)} = \frac{Io(DC)}{2}'),
          const _FormulaText(r'I_{F(rms)} = \frac{Io(rms)}{\sqrt{2}}'),
          const _FormulaText(r'V_{RRM} \geq 1.2 \cdot Vp'),
       ];
    } else if (type == AppStrings.threephase) {
       _formulasMap['Características do Diodo'] = [
          const _FormulaText(r'I_{F(AV)} = \frac{Io(DC)}{3}'),
          const _FormulaText(r'I_{F(rms)} = \frac{Io(DC)}{\sqrt{3}}'),
          const _FormulaText(r'V_{RRM} \geq 1.2 \cdot Vp'),
       ];
    }
    
    if (load == AppStrings.rcLoad) {
      _formulasMap['Oscilação e Capacitância'] = [
        const _FormulaText(r'\Delta V_o = Vo(DC) \cdot \text{oscilação}\%'),
        const _FormulaText(r'C \approx \frac{Vp}{2 \cdot f \cdot R \cdot \Delta V_o}'),
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final vL = widget.data.voltage;
    bool showDiode = widget.data.wave == AppStrings.caccFullWave || widget.data.type == AppStrings.threephase;
    bool showOscilation = widget.data.load == AppStrings.rcLoad;
    
    return Scaffold(
      appBar: AppBar(title: const Text('Resultados CA/CC')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _ResultCard(
              title: 'Valores de Tensão da Fonte',
              formulas: _formulasMap['Valores de Tensão da Fonte'] ?? [],
              children: [
                _ResultRow(
                    label1: widget.data.type == AppStrings.threephase ? 'V\u2097' : 'V\u209B',
                    value1: TextFormats.notationValue(vL, 'V'),
                    label2: 'Vp',
                    value2: TextFormats.notationValue(results['peakVoltage'], 'V'))
              ]),
            _ResultCard(
              title: 'Valores Médios',
              formulas: _formulasMap['Valores Médios'] ?? [],
              children: [
                 _ResultRow(
                    label1: 'Vo(DC)', value1: TextFormats.notationValue(results['avgVoltage'], 'V'),
                    label2: 'Io(DC)', value2: TextFormats.notationValue(results['avgCurrent'], 'A'))
              ]),
            _ResultCard(
              title: 'Valores Eficazes (RMS)',
              formulas: _formulasMap['Valores Eficazes (RMS)'] ?? [],
              children: [
                 _ResultRow(
                    label1: 'Vo(rms)', value1: TextFormats.notationValue(results['effectiveVoltage'], 'V'),
                    label2: 'Io(rms)', value2: TextFormats.notationValue(results['effectiveCurrent'], 'A'))
              ]),
             _ResultCard(
              title: 'Valores CA (Ripple)',
              formulas: _formulasMap['Valores CA (Ripple)'] ?? [],
              children: [
                 _ResultRow(
                    label1: 'Vo(CA)', value1: TextFormats.notationValue(results['voltageCA'], 'V'),
                    label2: 'Io(CA)', value2: TextFormats.notationValue(results['currentCA'], 'A'))
              ]),
            _ResultCard(
              title: 'Potências e Rendimento',
              formulas: _formulasMap['Potências e Rendimento'] ?? [],
              children: [
                 _ResultRow(
                    label1: 'Po(DC)', value1: TextFormats.notationValue(results['powerDC'], 'W'),
                    label2: 'Po(rms)', value2: TextFormats.notationValue(results['powerEffective'], 'W')),
                 const SizedBox(height: 16),
                 Text('${TextFormats.eta} = ${TextFormats.notationValue(results['performance'], '%')}', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
              ]),
             _ResultCard(
              title: 'Fatores de Tensão',
              formulas: _formulasMap['Fatores de Tensão'] ?? [],
              children: [
                 _ResultRow(
                    label1: 'FF', value1: (results['voltageFF']?.toStringAsFixed(2) ?? 'N/A'),
                    label2: 'FR', value2: (results['voltageRF']?.toStringAsFixed(2) ?? 'N/A'))
              ]),
            _ResultCard(
              title: 'Fatores de Corrente',
              formulas: _formulasMap['Fatores de Corrente'] ?? [],
              children: [
                 _ResultRow(
                    label1: 'FF', value1: (results['currentFF']?.toStringAsFixed(2) ?? 'N/A'),
                    label2: 'FR', value2: (results['currentRF']?.toStringAsFixed(2) ?? 'N/A'))
              ]),
            if(showDiode)
              _ResultCard(
                title: 'Características do Diodo',
                formulas: _formulasMap['Características do Diodo'] ?? [],
                children: [
                  _ResultRow(
                      label1: 'I\u209B(AV)', value1: TextFormats.notationValue(results['diodeCurrentFAV'], 'A'),
                      label2: 'I\u209B(rms)', value2: TextFormats.notationValue(results['diodeCurrentEffective'], 'A')),
                  const SizedBox(height: 16),
                  Text('V\u1D63\u1D63\u2098 = ${TextFormats.notationValue(results['diodeVoltage'], 'V')}', textAlign: TextAlign.center),
                ]),
            if(showOscilation)
              _ResultCard(
                title: 'Oscilação e Capacitância',
                formulas: _formulasMap['Oscilação e Capacitância'] ?? [],
                children: [
                  _ResultRow(
                      label1: '${TextFormats.delta}Vo', value1: TextFormats.notationValue(results['finalOscilation'], 'V'),
                      label2: 'C', value2: TextFormats.notationValue(results['finalCapacitance'], 'F')),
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