import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:async';
import 'dart:math';

class GraphPage extends StatefulWidget {
  const GraphPage({super.key});

  @override
  State<GraphPage> createState() => _GraphPageState();
}

class _GraphPageState extends State<GraphPage> {

  // 📊 DATA LISTS
  List<FlSpot> tempData = [];
  List<FlSpot> humData = [];
  List<FlSpot> lightData = [];
  List<FlSpot> windData = [];
  List<FlSpot> rain1Data = [];
  List<FlSpot> rain2Data = [];
  List<FlSpot> rain3Data = [];

  Timer? timer;
  final Random random = Random();

  @override
  void initState() {
    super.initState();
    startFakeData(); // 🔥 Start fake sensor
  }

  // 🔥 FAKE SENSOR GENERATOR
  void startFakeData() {
    timer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (!mounted) return;

      setState(() {
        addData(tempData, (25 + random.nextInt(8)).toDouble());
        addData(humData, (55 + random.nextInt(20)).toDouble());
        addData(lightData, (200 + random.nextInt(800)).toDouble());
        addData(windData, random.nextInt(15).toDouble());
        addData(rain1Data, random.nextInt(4).toDouble());
        addData(rain2Data, random.nextInt(4).toDouble());
        addData(rain3Data, random.nextInt(4).toDouble());
      });
    });
  }

  // 🧹 CLEAN MEMORY
  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  // 📈 KEEP ONLY LAST 20 VALUES
  void addData(List<FlSpot> list, double value) {
    if (list.length >= 20) {
      list.removeAt(0);
    }
    list.add(FlSpot(list.length.toDouble(), value));
  }

  // 🎨 GRAPH STYLE
  LineChartBarData line(List<FlSpot> data, Color color) {
    return LineChartBarData(
      spots: data,
      isCurved: true,
      color: color,
      barWidth: 3,
      dotData: FlDotData(show: false),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2C),

      appBar: AppBar(
        title: const Text("Sensor Graph"),
        backgroundColor: Colors.black,
      ),

      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [

            // 📊 GRAPH
            Expanded(
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: true),
                  borderData: FlBorderData(show: true),

                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: true),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: true),
                    ),
                  ),

                  lineBarsData: [
                    line(tempData, Colors.red),
                    line(humData, Colors.blue),
                    line(lightData, Colors.yellow),
                    line(windData, Colors.green),
                    line(rain1Data, Colors.cyan),
                    line(rain2Data, Colors.purple),
                    line(rain3Data, Colors.orange),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 15),

            // 📌 LEGEND
            Wrap(
              spacing: 12,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: const [
                Text("Temp 🔴", style: TextStyle(color: Colors.red)),
                Text("Humidity 🔵", style: TextStyle(color: Colors.blue)),
                Text("Light 🟡", style: TextStyle(color: Colors.yellow)),
                Text("Wind 🟢", style: TextStyle(color: Colors.green)),
                Text("Rain1 🔹", style: TextStyle(color: Colors.cyan)),
                Text("Rain2 🟣", style: TextStyle(color: Colors.purple)),
                Text("Rain3 🟠", style: TextStyle(color: Colors.orange)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}