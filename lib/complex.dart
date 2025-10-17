import 'dart:math' as math;

const Complex i = Complex._service(0, 1, 1, math.pi / 2, math.pi / 2);
const Complex one = Complex._service(1, 0, 1, 0, 0);
const Complex zero = Complex._service(0, 0, 0, 0, 0);

class Complex {
  final double _re;
  final double _im;
  final double _modulus;
  final double _theta1; // theta in (-π, π]
  final double _theta2; // theta in [0, 2π)

  //----------------CONSTRUCTORS-------------------------
  // Default constructor Cartesian form

  Complex(double re, double im)
    : _re = re,
      _im = im,
      _modulus = (math.sqrt((re * re) + (im * im))),
      _theta1 = calculateTheta1(re, im),
      _theta2 = calculateTheta2(calculateTheta1(re, im));

  const Complex._service(
    this._re,
    this._im,
    this._modulus,
    this._theta1,
    this._theta2,
  );

  // Factory for Exponential/Trigonometric Form (uses radians)
  factory Complex.polar(double modulus, double theta) {
    final re = modulus * math.cos(theta);
    final im = modulus * math.sin(theta);
    return Complex._service(re, im, modulus, theta, calculateTheta2(theta));
  }

  // Constructor from trigonometric form with theta in radians
  factory Complex.polarDegrees(double modulus, double degrees) {
    final radians = degreesToRadians(degrees);
    return Complex.polar(modulus, radians);
  }

  factory Complex.fromString(String input) {
    // Rimuovi spazi per semplificare la regex.
    final inputTrimmed = input.replaceAll(' ', '');

    if (inputTrimmed.isEmpty) {
      throw FormatException('La stringa non può essere vuota.');
    }

    // Regex robust to capture all common forms:
    // (SignOp1? RealPart?) (SignoOp2 PureImaginary i) | (SignOp1? SignOp1? PartImaginary) | (SignOp1? RealPart)
    //
    // 1. Group 1 (Real Part): ^([+-]?\d*\.?\d*)
    // 2. Gruppo 2 (Signo Immaginary): ([+-])?
    // 3. Gruppo 3 (Immaginary Part ): (\d*\.?\d*)
    // 4. Marker 'i' o 'j': [iIjJ]?$
    //
    // Captured examples: "3.5-4i", "-3.5+i", "5i", "8", "-i", "+2.5-i"
    /*final regex = RegExp(
      r'^\s*([+-]?\d*\.?\d*)\s*([+-])\s*(\d*\.?\d*)?[iI]$', // Caso a+bi o -a-bi
      caseSensitive: false,
    );*/

    final regexSimple = RegExp(
      r'^\s*([+-]?\d*\.?\d*)[iI]$', // Casw bi o -bi (pure imaginary)
      caseSensitive: false,
    );

    final regexReal = RegExp(
      r'^\s*([+-]?\d*\.?\d*)$', // Caso a o -a (reale puro)
      caseSensitive: false,
    );

    // Case management "i", "-i", "+i"
    if (inputTrimmed.toLowerCase() == 'i' ||
        inputTrimmed.toLowerCase() == '+i') {
      return Complex(0.0, 1.0);
    }
    if (inputTrimmed.toLowerCase() == '-i') {
      return Complex(0.0, -1.0);
    }

    // TENTATIVE 1: Form a+bi, a-bi, -a+bi, -a-bi
    final match = RegExp(
      r'^\s*([+-]?\d*\.?\d*)\s*([+-])\s*(\d*\.?\d*)?[iI]$',
      caseSensitive: false,
    ).firstMatch(inputTrimmed);

    if (match != null) {
      final reStr = match.group(1)!;
      final signStr = match.group(2)!;
      final imValueStr = match.group(3); // Può essere null/vuoto per "i"
      double re;
      if (reStr.isNotEmpty) {
        re = double.parse(reStr);
      } else {
        re = 0.0;
      }
      double im;
      if (imValueStr == null || imValueStr.isEmpty) {
        // Caso 3+i o -5-i: parte immaginaria implicita è 1.
        im = (signStr == '-') ? -1.0 : 1.0;
      } else {
        im = double.parse(imValueStr);
        // Applica il segno trovato
        if (signStr == '-') {
          im = -im;
        }
      }
      return Complex(re, im);
    }

    // TENTATIVE 2: Form bi, -bi (Pure Imagination, es: "5i", "-3.2i")
    final matchSimple = regexSimple.firstMatch(inputTrimmed);
    if (matchSimple != null) {
      // Handling of a single number followed by ‘i’ (excluding the case +/-i handled above)
      final imStr = matchSimple.group(1)!.replaceAll(RegExp(r'[iI]'), '');
      try {
        return Complex(0.0, double.parse(imStr));
      } catch (_) {
        // Fails if the numeric part is invalid; moves on.
      }
    }

    // TENTATIVO 3: Forma a, -a (Reale Puro, es: "5", "-3.2")
    final matchReal = regexReal.firstMatch(inputTrimmed);
    if (matchReal != null) {
      final reStr = matchReal.group(1)!;
      try {
        return Complex(double.parse(reStr), 0.0);
      } catch (_) {
        // Fallisce se la parte numerica è non valida.
      }
    }

    // If no pattern matches
    throw FormatException(
      'Unrecognized complex format. The string format does not accept expressions or functions. Examples are accepted:: "3+4i", "5", "-7i", "2-i", "-4".',
    );
  } // End of Complex.String

  //------------------OPERATORS--------------------------

  Complex operator +(Complex other) =>
      Complex(_re + other._re, _im + other._im);

  Complex operator -(Complex other) =>
      Complex(_re - other._re, _im - other._im);

  Complex operator *(Complex other) {
    final newModulus = _modulus * other._modulus;
    final newTheta = _theta1 + other._theta1;
    return Complex.polar(newModulus, newTheta);
  }

  Complex operator /(Complex other) {
    final denom = other._re * other._re + other._im * other._im;
    if (denom == 0.0) throw ArgumentError('Division by zero complex number.');
    return Complex(
      (_re * other._re + _im * other._im) / denom,
      (_im * other._re - _re * other._im) / denom,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Complex && _re == other._re && _im == other._im;

  //------------------UTILITY FUNCTIONS-------------------------

  Complex pow(int n) {
    if (n == 0) return one;
    final double rPow = math.pow(_modulus, n).toDouble();
    final double angle = n * _theta1;
    return Complex.polar(rPow, angle);
  }

  List<Complex> nthRoots(int n) {
    if (n <= 0) {
      throw ArgumentError('n must be a positive integer.');
    }
    final roots = <Complex>[];
    final double rRoot = double.parse(
      (math.pow(modulus, 1 / n).toDouble()).toStringAsPrecision(13),
    );
    for (int k = 0; k < n; k++) {
      final angle = double.parse(
        ((theta1 + (2 * math.pi * k)) / n).toStringAsPrecision(13),
      );
      final real = double.parse(
        (rRoot * math.cos(angle)).toStringAsPrecision(13),
      );
      final imag = double.parse(
        (rRoot * math.sin(angle)).toStringAsPrecision(13),
      );
      roots.add(Complex._service(real, imag, rRoot, angle, angle));
    }
    return roots;
  }

  Complex rotate(double angleRadians) {
    double cosTheta = math.cos(angleRadians);
    double sinTheta = math.sin(angleRadians);
    double newReal = _re * cosTheta - _im * sinTheta;
    double newImag = _re * sinTheta + _im * cosTheta;
    return Complex(newReal, newImag);
  }

  Complex inverse() {
    final denom = _re * _re + _im * _im;
    if (denom == 0) {
      throw ArgumentError('Division by zero complex number.');
    }
    return Complex(_re / denom, -_im / denom);
  }

  Complex sin() {
    // z = a + ib, a = _re e b = _im
    final a = _re;
    final b = _im;
    // Real Part: sin(a) * cosH(b)
    final realPart = math.sin(a) * _cosH(b);
    //  Imag. Part: cos(a) * sinH(b)
    final imagPart = math.cos(a) * _sinH(b);
    return Complex(realPart, imagPart);
  }

  Complex cos() {
    // cos(z)=cos(a+ib)=cosh(b)cos(a) + i sinh(b)sin(a)
    final a = _re; // Parte Reale
    final b = _im; // Parte Immaginaria
    // Real Part: cosh(b) * cos(a)
    final realPart = _cosH(b) * math.cos(a);
    // Immag Part: sinh(a) * sin(b)
    final imagPart = -_sinH(b) * math.sin(a);
    return Complex(realPart, imagPart);
  }

  // Tangent
  Complex tan() {
    final s = sin();
    final c = cos();
    if (c == zero) {
      throw ArgumentError('Tangent is undefined: division by zero.');
    }
    return s / c;
  }

  double _cosH(double x) {
    return (math.exp(x) + math.exp(-x)) / 2.0;
  }

  double _sinH(double x) {
    return (math.exp(x) - math.exp(-x)) / 2.0;
  }

  Complex exp() {
    final r = math.exp(_re);
    return Complex.polar(r, _im);
  }

  Complex sinh() {
    final a = _re;
    final b = _im;
    // Re: sinh(a) * cosh(b)
    final realPart = _sinH(a) * _cosH(b);
    // Im: cosh(a) * sinh(b)
    final imagPart = _cosH(a) * _sinH(b);
    return Complex(realPart, imagPart);
  }

  Complex cosh() {
    final oppz = opposite; // -z
    final numerator = exp() + oppz.exp();
    return numerator / Complex(2.0, 0.0);
  }

  Complex tanh() {
    final s = sinh();
    final c = cosh();
    if (c == zero) {
      throw ArgumentError('Hyperbolic tangent is undefined: division by zero.');
    }
    return s / c;
  }

  Complex log() {
    if (_modulus == 0.0) {
      throw ArgumentError('Logarithm of zero is undefined.');
    }
    // log(r*e^(i*theta)) = log(r) + i*theta
    return Complex(math.log(_modulus), _theta1);
  }

  //************** GETTERS*****************
  Complex get conjugate => Complex(re, -im);
  Complex get opposite => Complex(-re, -im);
  double get modulusCalculate => math.sqrt((_re * _re) + (_im * _im));
  @override
  int get hashCode => Object.hash(_re, _im);
  double get modulus => _modulus;
  double get re => _re;
  double get im => _im;

  /// The argument (phase) in radians in the interval (-π, π].
  double get theta1 => _theta1;

  /// The argument (phase) in radians in the interval [0, 2π).
  double get theta2 => _theta2;

  // ------------------- PRINTING/STRING METHODS -------------------

  @override
  String toString({int? precision}) {
    final p = precision ?? 2;
    final sign = _im >= 0 ? '+' : '-';
    return '${_re.toStringAsFixed(p)} $sign ${_im.abs().toStringAsFixed(p)}i';
  }

  String toExponentialString({bool use2piRange = false, int? precision}) {
    final p = precision ?? 2;
    final angle = use2piRange ? theta2 : theta1;
    return '${modulus.toStringAsFixed(p)} e^(${angle.toStringAsFixed(p)})i';
  }

  String toTrigonometricString({bool use2piRange = false, int? precision}) {
    final p = precision ?? 2;
    final angle = use2piRange ? theta2 : theta1;
    final sign = im >= 0 ? '+' : '-';
    return '${modulus.toStringAsFixed(p)} (cos(${angle.toStringAsFixed(p)}) $sign i sin(${angle.toStringAsFixed(p)}))';
  }

  String toStringTheta() =>
      "Angle in (-π, π] = $_theta1 (".toString() +
      radiansToDegrees(_theta1).toString() +
      ").\nAngle in [0, 2π) $_theta2 ( ".toString() +
      radiansToDegrees(_theta2).toString() +
      ")".toString();

  void printAll({int? p}) {
    print("Algebraic Form: ${toString(precision: p)}");
    print("Modulus = ${modulus.toStringAsFixed(p ?? 2)}");
    print("Angle = ${toStringTheta()}");
    print("Exponential Form: ${toExponentialString(precision: p)}");
    print("Trigonometric Form: ${toTrigonometricString(precision: p)}");
    print("Opposite: ${opposite.toString(precision: p)}");
    print("Conjugate: ${conjugate.toString(precision: p)}");
  }
} // End of Class

//-------------------------------------------------------------------------

double degreesToRadians(double degrees) {
  return degrees * (math.pi / 180);
}

double radiansToDegrees(double radians) {
  return radians * (180 / math.pi);
}

// For theta in (-π, π]
double calculateTheta1(double re, double im) {
  // Zero case management, even if math.atan2(0, 0) is 0.0
  if (re == 0 && im == 0) {
    //print("Theta is indeterminate");
    // NaN or 0.0 is acceptable for the complex number zero.
    //We keep 0.0 as the default for compatibility with module 0 calculation.
    return 0.0;
  }
  return math.atan2(im, re);
}

// Per theta in [0, 2π)
double calculateTheta2(double theta1) {
  return theta1 >= 0 ? theta1 : theta1 + (2 * math.pi);
}
