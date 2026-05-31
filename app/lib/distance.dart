import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:guard/history.dart';
import 'package:provider/provider.dart';
import 'statepro.dart';

class Distance extends StatefulWidget {
  const Distance({super.key});

  @override
  State<Distance> createState() => _DistanceState();
}

class _DistanceState extends State<Distance> {
  final List<FlSpot> points = [];

  double minX = 0;
  double maxX = 1;

  @override
  void initState() {
    super.initState();

    final socket = context.read<SocketService>().socket;
    connectSocket(socket);
  }

  void connectSocket(socket) {
    socket.on('ultra_update', (data) {
      if (!mounted) return;

      final distance = double.parse(data['distance'].toString());

      final now = DateTime.now().millisecondsSinceEpoch.toDouble();

      setState(() {
        points.add(FlSpot(now, distance));

        if (points.length > 25) {
          points.removeAt(0);
        }

        minX = points.first.x;
        maxX = points.last.x;
      });
    });
  }

  String formatTime(double ms) {
    final time = DateTime.fromMillisecondsSinceEpoch(ms.toInt());

    return "${time.hour.toString().padLeft(2, '0')}:"
        "${time.minute.toString().padLeft(2, '0')}:"
        "${time.second.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    final textColor = context.watch<ThemeProvider>().textColor;
    final cardColor = context.watch<ThemeProvider>().cardColor;

    return Container(
      width: double.infinity,
      height: 280,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Ultrasonic Distance",
                style: TextStyle(color: textColor, fontWeight: FontWeight.w500),
              ),
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          History(mode: "distance", mode2: "Distance"),
                    ),
                  );
                },
                icon: Icon(Icons.sensors, color: textColor),
              ),
            ],
          ),
          const SizedBox(height: 20),

          Expanded(
            child: points.length < 2
                ? Center(
                    child: Text(
                      "Waiting for sensor data...",
                      style: TextStyle(color: textColor),
                    ),
                  )
                : LineChart(
                    LineChartData(
                      minY: 0,
                      minX: minX,
                      maxX: maxX,

                      gridData: FlGridData(show: true),

                      borderData: FlBorderData(
                        show: true,
                        border: Border.all(color: Colors.grey.withOpacity(0.3)),
                      ),

                      titlesData: FlTitlesData(
                        show: true,

                        rightTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),

                        topTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),

                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 40,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                value.toInt().toString(),
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 10,
                                ),
                              );
                            },
                          ),
                        ),

                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: (maxX - minX) / 4,

                            getTitlesWidget: (value, meta) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  formatTime(value),
                                  style: TextStyle(
                                    color: textColor,
                                    fontSize: 9,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                      lineBarsData: [
                        LineChartBarData(
                          spots: points,
                          isCurved: true,
                          barWidth: 2,
                          color: Colors.green,

                          dotData: FlDotData(show: false),

                          belowBarData: BarAreaData(
                            show: true,
                            color: Colors.green.withOpacity(0.15),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
