import 'dart:math' as math;

class MathHelper {
  static double clamp(double value, double min, double max) {
    return value.clamp(min, max);
  }

  static double lerp(double a, double b, double t) {
    return a + (b - a) * t;
  }

  static double map(double value, double inMin, double inMax, double outMin, double outMax) {
    return (value - inMin) * (outMax - outMin) / (inMax - inMin) + outMin;
  }

  static double distance(double x1, double y1, double x2, double y2) {
    return math.sqrt(math.pow(x2 - x1, 2) + math.pow(y2 - y1, 2));
  }

  static double radiansToDegrees(double radians) {
    return radians * 180.0 / math.pi;
  }

  static double degreesToRadians(double degrees) {
    return degrees * math.pi / 180.0;
  }

  static bool isInRange(double value, double min, double max) {
    return value >= min && value <= max;
  }

  static double roundToDecimals(double value, int decimals) {
    final factor = math.pow(10, decimals);
    return (value * factor).round() / factor;
  }

  static int randomInt(int min, int max) {
    final random = math.Random();
    return min + random.nextInt(max - min + 1);
  }

  static double randomDouble(double min, double max) {
    final random = math.Random();
    return min + random.nextDouble() * (max - min);
  }
}
