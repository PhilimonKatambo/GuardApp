import 'package:flutter/material.dart';
import 'package:guard/history.dart';
import 'package:provider/provider.dart';
import 'statepro.dart';

class Motion extends StatefulWidget {
  const Motion({super.key});

  @override
  State<Motion> createState() => _MotionState();
}

class _MotionState extends State<Motion> {
  double state = 0;
  double voltage = 0;

  @override
  void initState() {
    super.initState();
    final socket = context.read<SocketService>().socket;
    connectSocket(socket);
  }

  void connectSocket(socket) {
    socket.on('motion', (data) {
      if (!mounted) return;

      setState(() {
        state = (data['state'] as int).toDouble();
        voltage = (data['voltage'] as int).toDouble();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final textColor = context.watch<ThemeProvider>().textColor;
    final cardColor = context.watch<ThemeProvider>().cardColor;
    final back = context.watch<ThemeProvider>().backColor1;

    return Container(
      width: double.infinity,
      height: 250,
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                "Status",
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.normal,
                ),
              ),
              Text(
                "Motion",
                style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
              ),
              IconButton(onPressed: (){
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context)=>History(mode: "motion", mode2: "Motion"))
                );
              }, icon: Icon(Icons.motion_photos_on_outlined, color: Colors.grey)),
            ],
          ),

          Container(
            padding: EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  state.toString(),
                  style: TextStyle(
                    color: state == 0 ? textColor : Color(0xFFff7945),
                    fontSize: 60,
                    fontWeight: FontWeight.normal,
                  ),
                ),
                Container(
                  width: 5,
                  height: 100,
                  decoration: BoxDecoration(
                    color: back,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                Text(
                  voltage.toString(),
                  style: TextStyle(
                    color: state == 0 ? textColor : Color(0xFFff7945),
                    fontSize: 30,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                state == 0 ? "No motion" : "motion detected",
                style: TextStyle(
                  color: state == 0 ? Color(0xFF1bb073) : Color(0xFFff7945),
                  fontSize: 16,
                  fontWeight: FontWeight(500),
                ),
              ),
              SizedBox(width: 130),
              Text(
                "Volts(V)",
                style: TextStyle(
                  color: textColor,
                  fontSize: 16,
                  fontWeight: FontWeight(500),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
