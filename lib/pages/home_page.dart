import 'package:flutter/material.dart';
import '../services/api_services.dart';
import '../services/database_services.dart';
import '../services/notification_services.dart';
import '../models/price_model.dart';
import '../utils/trend_analyzer.dart';
import 'analysis_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  double? currentPrice;
  bool? isUp;
  double? percent;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadPrice();
  }

  Future loadPrice() async {
    try {
      double price = await ApiService.fetchGoldPrice();

      final lastPrices =
          await DatabaseService.instance.getLastPrices(1);

      if (lastPrices.isNotEmpty) {
        double previous = lastPrices.last.price;

        var trend = TrendAnalyzer.analyze(previous, price);

        if (!trend['isUp']) {
          await NotificationService.showNotification(
            "Harga Turun!",
            "Harga turun ${trend['percent'].toStringAsFixed(2)}%",
          );
        }

        setState(() {
          isUp = trend['isUp'];
          percent = trend['percent'];
        });
      }

      await DatabaseService.instance.insertPrice(
        PriceModel(
          price: price,
          date: DateTime.now(),
        ),
      );

      setState(() {
        currentPrice = price;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("AI Gold Price Analyzer"),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Harga Emas Sekarang",
                    style: TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    currentPrice?.toStringAsFixed(2) ?? "-",
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (isUp != null)
                    Text(
                      isUp == true
                          ? "NAIK 📈 +${percent!.toStringAsFixed(2)}%"
                          : "TURUN 📉 -${percent!.toStringAsFixed(2)}%",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color:
                            isUp == true ? Colors.green : Colors.red,
                      ),
                    ),
                  const SizedBox(height: 40),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AnalysisPage(),
                        ),
                      );
                    },
                    child: const Text("Lihat Analisis AI"),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: loadPrice,
                    child: const Text("Refresh Harga"),
                  ),
                ],
              ),
            ),
    );
  }
}