class TrendAnalyzer {
  static Map<String, dynamic> analyze(double previous, double current) {
    double diff = current - previous;
    double percent = (diff / previous) * 100;

    return {
      'isUp': diff > 0,
      'percent': percent.abs(),
    };
  }
}