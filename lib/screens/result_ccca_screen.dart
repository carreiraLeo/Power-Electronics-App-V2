import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart'; 
import '../models/complex_value.dart';
import '../utils/app_strings.dart';
import '../utils/text_formats.dart';
import 'dart:math';

class CccaInputData {
  final String type, format;
  final double ampModulation, voltage, resistance, inductance, frequency;

  CccaInputData({
    required this.type, required this.format, required this.ampModulation,
    required this.voltage, required this.resistance, required this.inductance, required this.frequency,
  });
}

class ResultCCCAScreen extends StatefulWidget {
  final CccaInputData data;
  const ResultCCCAScreen({super.key, required this.data});

  @override
  State<ResultCCCAScreen> createState() => _ResultCCCAScreenState();
}

class _ResultCCCAScreenState extends State<ResultCCCAScreen> {
  late Map<String, dynamic> results;
  late Map<String, List<Widget>> _formulasMap;

  @override
  void initState() {
    super.initState();
    _calculateResults();
    _generateFormulas();
  }

  void _calculateResults() {
    results = {};
    if (widget.data.type == AppStrings.monophase) {
      _calcMono();
    } else {
      _calcThree();
    }
  }

  void _generateFormulas() {
    _formulasMap = {};
    final isMono = widget.data.type == AppStrings.monophase;
    final isDelta = widget.data.format == AppStrings.cccaDelta;

    _formulasMap['Valores da Carga'] = [
      const _FormulaText(r'X_L = 2 \pi f L'),
      const _FormulaText(r'\vec{Z} = R + jX_L'),
    ];

    if (isMono) {
      _formulasMap['Valores RMS de Saída'] = [
        const _FormulaText(r'Vo(rms) = \frac{m_a \cdot V_{DC}}{\sqrt{2}}'),
        const _FormulaText(r'\vec{I}o(rms) = \frac{\vec{V}o(rms)}{\vec{Z}}'),
      ];
      _formulasMap['Potência Aparente'] = [
        const _FormulaText(r'\vec{S} = \vec{V}o(rms) \cdot \vec{I}o(rms)^*'),
      ];
    } else { // Trifásico
      _formulasMap['Valores de Linha'] = [
        const _FormulaText(r'V_L = 0.612 \cdot m_a \cdot V_{DC}'),
        _FormulaText(isDelta ? r'I_L = I_f \cdot \sqrt{3}' : r'I_L = I_f'),
      ];
      _formulasMap['Valores de Fase'] = [
        _FormulaText(isDelta ? r'V_f = V_L' : r'V_f = \frac{V_L}{\sqrt{3}}'),
        const _FormulaText(r'\vec{I}_f = \frac{\vec{V}_f}{\vec{Z}}'),
      ];
      _formulasMap['Potência Aparente'] = [
        const _FormulaText(r'\vec{S} = 3 \cdot \vec{V}_f \cdot \vec{I}_f^*'),
        const _FormulaText(r'|S| = \sqrt{3} \cdot V_L \cdot I_L'),
      ];
    }
    
    _formulasMap['Potências Ativa e Reativa'] = [
      const _FormulaText(r'P = |S| \cdot \cos(\theta)'),
      const _FormulaText(r'Q = |S| \cdot \sin(\theta)'),
      const _FormulaText(r'\vec{S} = P + jQ'),
    ];
  }

  void _calcMono() {
    double inductiveReact = 2 * pi * widget.data.frequency * (widget.data.inductance / 1000);
    results['inductiveReact'] = inductiveReact;

    double voltageRMS = widget.data.ampModulation * widget.data.voltage / sqrt(2);
    results['voltageRMS'] = voltageRMS;

    ComplexValue reactance = ComplexValue(widget.data.resistance, inductiveReact);
    reactance.transformToPolar();

    ComplexValue currentRMS = ComplexValue(voltageRMS / reactance.realPart, 0 - reactance.imaginaryPart);
    results['currentRMS'] = currentRMS;

    ComplexValue powerApparent = ComplexValue(voltageRMS * currentRMS.realPart, currentRMS.imaginaryPart.abs());
    powerApparent.transformToCartesian();
    results['powerApparent'] = powerApparent;

    results['powerActive'] = powerApparent.realPart;
    results['powerReactive'] = powerApparent.imaginaryPart;
    results['powerApparentModule'] = sqrt(pow(powerApparent.realPart, 2) + pow(powerApparent.imaginaryPart, 2));
  }

  void _calcThree() {
    bool isDelta = widget.data.format == AppStrings.cccaDelta;
    
    double inductiveReact = 2 * pi * widget.data.frequency * (widget.data.inductance / 1000);
    results['inductiveReact'] = inductiveReact;
    
    double voltageL = 0.612 * widget.data.ampModulation * widget.data.voltage;
    double voltageF = isDelta ? voltageL : voltageL / sqrt(3);
    results['voltageL'] = voltageL;
    results['voltageF'] = voltageF;

    ComplexValue reactance = ComplexValue(widget.data.resistance, inductiveReact);
    reactance.transformToPolar();

    ComplexValue currentF = ComplexValue(voltageF / reactance.realPart, 0 - reactance.imaginaryPart);
    
    ComplexValue currentL = isDelta 
        ? ComplexValue(sqrt(3) * currentF.realPart, currentF.imaginaryPart)
        : ComplexValue(currentF.realPart, currentF.imaginaryPart);
    
    results['currentF'] = currentF;
    results['currentL'] = currentL;
    
    ComplexValue powerApparent = ComplexValue(3 * voltageF * currentF.realPart, currentF.imaginaryPart.abs());
    powerApparent.transformToCartesian();
    results['powerApparent'] = powerApparent;

    results['powerActive'] = powerApparent.realPart;
    results['powerReactive'] = powerApparent.imaginaryPart;
    results['powerApparentModule'] = 3 * voltageF * currentF.realPart;
  }
  
  @override
  Widget build(BuildContext context) {
    bool isMono = widget.data.type == AppStrings.monophase;
    
    final currentRMSCartesian = ComplexValue(0,0)..realPart=(results['currentRMS'] as ComplexValue? ?? ComplexValue(0,0)).realPart..imaginaryPart=(results['currentRMS'] as ComplexValue? ?? ComplexValue(0,0)).imaginaryPart;
    if (isMono) currentRMSCartesian.transformToCartesian();

    final currentLCartesian = ComplexValue(0,0)..realPart=(results['currentL'] as ComplexValue? ?? ComplexValue(0,0)).realPart..imaginaryPart=(results['currentL'] as ComplexValue? ?? ComplexValue(0,0)).imaginaryPart;
    if (!isMono) currentLCartesian.transformToCartesian();
    
    final currentFCartesian = ComplexValue(0,0)..realPart=(results['currentF'] as ComplexValue? ?? ComplexValue(0,0)).realPart..imaginaryPart=(results['currentF'] as ComplexValue? ?? ComplexValue(0,0)).imaginaryPart;
     if (!isMono) currentFCartesian.transformToCartesian();


    return Scaffold(
      appBar: AppBar(title: const Text('Resultados CC/CA')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _ResultCard(
              title: 'Valores da Carga',
              formulas: _formulasMap['Valores da Carga'] ?? [],
              children: [
                _ResultRow(
                  label1: 'R', value1: TextFormats.notationValue(widget.data.resistance, TextFormats.ohm),
                  label2: 'XL', value2: TextFormats.notationValue(results['inductiveReact'] ?? 0, TextFormats.ohm))
              ]),
            if(isMono) _ResultCard(
              title: 'Valores RMS de Saída',
              formulas: _formulasMap['Valores RMS de Saída'] ?? [],
              children: [
                Text('Vo(rms) = ${TextFormats.notationValue(results['voltageRMS'] ?? 0, "V")}', textAlign: TextAlign.center,),
                const SizedBox(height: 8),
                Text('Io(rms) = ${TextFormats.formatComplexValues(currentRMSCartesian, "A")}', textAlign: TextAlign.center,),
              ]),
            if(!isMono) ...[
              _ResultCard(
                title: 'Valores de Linha',
                formulas: _formulasMap['Valores de Linha'] ?? [],
                children: [
                  _ResultRow(label1: 'VL', value1: TextFormats.notationValue(results['voltageL'] ?? 0, 'V'),
                             label2: 'IL', value2: TextFormats.formatComplexValues(currentLCartesian, "A"))
                ]),
              _ResultCard(
                title: 'Valores de Fase',
                formulas: _formulasMap['Valores de Fase'] ?? [],
                children: [
                  _ResultRow(label1: 'Vf', value1: TextFormats.notationValue(results['voltageF'] ?? 0, 'V'),
                             label2: 'If', value2: TextFormats.formatComplexValues(currentFCartesian, "A"))
                ]),
            ],
            _ResultCard(
              title: 'Potência Aparente',
              formulas: _formulasMap['Potência Aparente'] ?? [],
              children: [
               Text('|S| = ${TextFormats.notationValue(results['powerApparentModule'] ?? 0, "VA")}', textAlign: TextAlign.center),
               const SizedBox(height: 8),
               Text('Ṡ = ${TextFormats.formatComplexValues(results['powerApparent'] ?? ComplexValue(0,0), "VA")}', textAlign: TextAlign.center),
            ]),
            _ResultCard(
              title: 'Potências Ativa e Reativa',
              formulas: _formulasMap['Potências Ativa e Reativa'] ?? [],
              children: [
                 _ResultRow(
                    label1: 'P', value1: TextFormats.notationValue(results['powerActive'] ?? 0, 'W'),
                    label2: 'Q', value2: TextFormats.notationValue(results['powerReactive'] ?? 0, 'VAR'))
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