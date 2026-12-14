import '../constants/enums.dart';

class TemperatureUtils {
  TemperatureUtils._();

  static double toFahrenheit(double celsius) => celsius * 9 / 5 + 32;

  static double toCelsius(double fahrenheit) => (fahrenheit - 32) * 5 / 9;

  static double display(double celsius, TempUnit unit) {
    return unit == TempUnit.fahrenheit ? toFahrenheit(celsius) : celsius;
  }

  static double toCelsiusFromUnit(double value, TempUnit unit) {
    return unit == TempUnit.fahrenheit ? toCelsius(value) : value;
  }

  static String format(double celsius, TempUnit unit) {
    final v = display(celsius, unit);
    final text = v == v.roundToDouble()
        ? v.toStringAsFixed(0)
        : v.toStringAsFixed(1);
    return '$text ${unit.symbol}';
  }
}