import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/database_services.dart';
import '../services/prediction_services.dart';
import '../utils/trend_analyzer.dart';

class AnalysisPage extends StatefulWidget {
  const AnalysisPage({super.key});

  @override
  State<AnalysisPage> createState() => _AnalysisPageState();
}

class _AnalysisPageState extends State<AnalysisPage> {
  List<double> prices = [];
  double? prediction;
  bool? isUp;
  double? percent;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future loadData() async {
    final data = await DatabaseService.instance.getLastPrices(7);

    if (data.length < 2) return;

    prices = data.map((e) => e.price).toList();

    var trend = TrendAnalyzer.analyze(
      prices[prices.length - 2],
      prices.last,
    );

    prediction = PredictionService.predictNext(prices);

    setState(() {
      isUp = trend['isUp'];
      percent = trend['percent'];
    });
  }

  @override
  Widget build(BuildContext context) {
    if (prices.isEmpty) {
      return const Scaffold(
        body: Center(child: Text("Belum ada data")),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("AI Price Analysis")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              isUp == true
                  ? "TREND NAIK 📈 +${percent!.toStringAsFixed(2)}%"
                  : "TREND TURUN 📉 -${percent!.toStringAsFixed(2)}%",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isUp == true ? Colors.green : Colors.red,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 250,
              child: LineChart(
                LineChartData(
                  lineBarsData: [
                    LineChartBarData(
                      spots: List.generate(
                        prices.length,
                        (i) => FlSpot(i.toDouble(), prices[i]),
                      ),
                      isCurved: true,
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "Prediksi Besok: ${prediction!.toStringAsFixed(2)}",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}