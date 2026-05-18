import '../models/complex_value.dart';

class TextFormats {
  static const String micro = '\u00B5';
  static const String ohm = '\u03A9';
  static const String delta = '\u0394';
  static const String eta = '\u03B7';

  static String notationValue(double value, String unit) {
    if (value.isNaN || value.isInfinite) return "-";
    if (value == 0) return "0.00 $unit";

    if (value.abs() >= 1 && value.abs() < 1000) {
      return "${value.toStringAsFixed(2)} $unit";
    } else if (value.abs() >= 1000) {
      return _bigValues(value / 1000, unit, 0);
    } else {
      return _smallValues(value * 1000, unit, 0);
    }
  }

  static String _smallValues(double value, String unit, int position) {
    const units = ['m', micro, 'n', 'p'];
    if (position >= units.length || (value.abs() >= 1 && value.abs() < 1000)) {
      return "${value.toStringAsFixed(2)} ${units[position]}$unit";
    }
    if (value.abs() < 1 && value != 0) {
       return _smallValues(value * 1000, unit, position + 1);
    }
    return "${value.toStringAsFixed(2)} ${units[position]}$unit";
  }

  static String _bigValues(double value, String unit, int position) {
    const units = ['k', 'M', 'G', 'T'];
    if (position >= units.length || value.abs() < 1000) {
      return "${value.toStringAsFixed(2)} ${units[position]}$unit";
    }
    return _bigValues(value / 1000, unit, position + 1);
  }
  
  static String formatComplexValues(ComplexValue value, String unit) {
    if ((value.realPart.isNaN || value.realPart.isInfinite) &&
        (value.imaginaryPart.isNaN || value.imaginaryPart.isInfinite)) {
      return "- $unit";
    }

    String real = value.realPart.abs() < 1e-9 ? "0.00" : notationValue(value.realPart, '').trim();
    String imag = notationValue(value.imaginaryPart.abs(), '').trim();
    String op = value.imaginaryPart < 0 ? " - " : " + ";

    if (value.imaginaryPart.abs() < 1e-9) return "$real $unit";
    if (value.realPart.abs() < 1e-9) return "j$imag $unit";
    
    return "($real$op j$imag) $unit";
  }
}