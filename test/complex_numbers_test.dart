import 'package:complex_numbers_dart/complex_numbers_dart.dart';
import 'package:test/test.dart';
import 'dart:math' as math;

void main() {
  group('A group of tests', () {
    Complex z1 = Complex(3.0, 4.0);
    Complex z2 = Complex(1.0, 1.0);
    print(i.sin());
    i.printAll(p: 16);
    test('Addition', () {
      expect(z1 + z2, Complex(4.0, 5.0));
      print(z1 + z2);
    });

    test('Multiplication', () {
      // (3 + 4i) * (1 + i) = 3 + 3i + 4i + 4i^2 = 3 - 4 + 7i = -1 + 7i
      final result = z1 * z2;
      //result.printAll();
      expect(result.re, closeTo(-1.0, 1e-9));
      expect(result.im, closeTo(7.0, 1e-9));
    });

    test('Sine function', () {
      // sin(i) = i * sinh(1)
      final sin_i = i.sin();
      expect(sin_i.re, closeTo(0.0, 1e-9));
      expect(sin_i.im, closeTo(1.1752, 1e-4));
    });
    test('Sine function (sin(i))', () {
      final sin_i = i.sin();
      final sinh_of_1 =
          (math.exp(1) - math.exp(-1)) /
          2; // Calcola sinh(1) con la precisione di Dart

      // Parte Reale: Deve essere 0
      expect(sin_i.re, closeTo(0.0, 1e-9));

      // Parte Immaginaria: Deve essere sinh(1)
      // Usiamo una tolleranza più stretta (1e-9) o 1e-6 se si usa un valore atteso esterno
      expect(sin_i.im, closeTo(sinh_of_1, 1e-9));
      print(sinh_of_1);
      print(sin_i.re);
      print(sin_i.im);
    });
  });
}
1,1752011936438014 -
1,1152
0,00000000



