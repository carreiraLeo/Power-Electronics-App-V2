import 'dart:math';

class ComplexValue {
  double realPart;
  double imaginaryPart;

  ComplexValue(this.realPart, this.imaginaryPart);

  double _toRadians(double degrees) => degrees * pi / 180;
  double _toDegrees(double radians) => radians * 180 / pi;

  void transformToCartesian() {
    final double magnitude = realPart;
    final double angleDegrees = imaginaryPart;
    
    realPart = magnitude * cos(_toRadians(angleDegrees));
    imaginaryPart = magnitude * sin(_toRadians(angleDegrees));
  }

  void transformToPolar() {
    final double real = realPart;
    final double imaginary = imaginaryPart;

    realPart = sqrt(pow(real, 2) + pow(imaginary, 2));   
    imaginaryPart = _toDegrees(atan2(imaginary, real));
  }
}