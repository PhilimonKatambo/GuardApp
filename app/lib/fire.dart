import 'package:flutter/material.dart';
import 'package:guard/history.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'statepro.dart';

class Flame extends StatefulWidget {
  const Flame({super.key});

  @override
  State<Flame> createState() => _FlameState();
}

class _FlameState extends State<Flame> {
  int status = 0;
  int voltage = 0;

  @override
  void initState() {
    super.initState();
    final socket = context.read<SocketService>().socket;
    connectSocket(socket);
  }

  void connectSocket(socket) {
    socket.on('flame', (data) {
      if (!mounted) return;

      setState(() {
        status = data['flame'];
        voltage = data['flameAnalog'];
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final back = context.watch<ThemeProvider>().backColor1;
    final textColor = context.watch<ThemeProvider>().textColor;
    final cardColor = context.watch<ThemeProvider>().cardColor;
    final iconColor = context.watch<ThemeProvider>().iconColor;

    return Container(
      width: 150,
      height: 250,
      padding: EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                "Fire",
                style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
              ),
              Text("KY-008", style: TextStyle(color: textColor)),
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => History(mode: "flame",mode2: "Fire"),
                    ),
                  );
                },
                icon: Icon(Icons.fireplace_outlined, color: Color(0xFFff7945)),
              ),
            ],
          ),

          Icon(
            Icons.circle,
            color: status == 1 ? textColor : Color(0xFFff7945),
            size: 100,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Status:",
                style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
              ),
              Text(
                status == 1 ? "No Fire" : "Danger",
                style: TextStyle(
                  color: status == 1 ? Color(0xFF1e8d64) : Color(0xFFff7945),
                ),
              ),
            ],
          ),
        ],
      ),

      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}

class FireVoltage extends StatefulWidget {
  const FireVoltage({super.key});

  @override
  State<FireVoltage> createState() => _FireVoltageState();
}

class _FireVoltageState extends State<FireVoltage> {
  int status = 0;
  double voltage = 0;

  List<double> voltageArray = [];

  @override
  void initState() {
    super.initState();
    final socket = context.read<SocketService>().socket;
    connectSocket(socket);
  }

  void connectSocket(socket) {
    socket.on('flame', (data) {
      if (!mounted) return;

      setState(() {
        status = data['flame'];
        voltage = (data['flameAnalog'] / 1024) * 1.0;
        voltageArray.add(voltage);
        if (voltageArray.length > 5) {
          voltageArray.removeRange(0, 3);
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final textColor = context.watch<ThemeProvider>().textColor;
    final cardColor = context.watch<ThemeProvider>().cardColor;

    return Expanded(
      child: Container(
        width: 220,
        height: 250,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("KY-008 Voltage", style: TextStyle(color: textColor)),
                IconButton(onPressed: (){
                  Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context)=>History(mode: "flame",mode2:"Fire"))
                  );
                },
                  icon: Icon(Icons.electric_bolt_outlined,
                  color: Color(0xFFff7945),
                ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Expanded(
              child: BarChart(
                BarChartData(
                  maxY: 1, // sensor range

                  gridData: FlGridData(show: false),

                  borderData: FlBorderData(
                    show: true,
                    border: const Border(
                      left: BorderSide(color: Colors.grey),
                      bottom: BorderSide(color: Colors.grey),
                      top: BorderSide.none,
                      right: BorderSide.none,
                    ),
                  ),

                  titlesData: FlTitlesData(
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),

                    leftTitles: AxisTitles(
                      axisNameWidget: Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Text(
                          "Voltage (V)",
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ),
                      axisNameSize: 20,
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 0.2,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toStringAsFixed(1),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                          );
                        },
                      ),
                    ),

                    bottomTitles: AxisTitles(
                      axisNameWidget: Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Text(
                          "Index",
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ),
                      axisNameSize: 20,

                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 0.2,
                        getTitlesWidget: (index, meta) {
                          return Text(
                            index.toInt().toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  barGroups: voltageArray.asMap().entries.map((entry) {
                    int index = entry.key;
                    double value = entry.value;

                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: value,
                          width: 10,
                          borderRadius: BorderRadius.circular(4),

                          color: value > 0.5
                              ? const Color(0xFF1e8d64)
                              : const Color(0xFF4035b5),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
