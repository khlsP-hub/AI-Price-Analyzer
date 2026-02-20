class PredictionService {
  static double predictNext(List<double> prices) {
    int n = prices.length;

    if (n < 2) return prices.last;

    List<double> x = List.generate(n, (index) => index.toDouble());
    List<double> y = prices;

    double sumX = x.reduce((a, b) => a + b);
    double sumY = y.reduce((a, b) => a + b);
    double sumXY = 0;
    double sumX2 = 0;

    for (int i = 0; i < n; i++) {
      sumXY += x[i] * y[i];
      sumX2 += x[i] * x[i];
    }

    double b = (n * sumXY - sumX * sumY) /
        (n * sumX2 - sumX * sumX);

    double a = (sumY - b * sumX) / n;

    double nextX = n.toDouble();
    return a + b * nextX;
  }
}