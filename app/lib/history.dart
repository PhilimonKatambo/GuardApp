import 'package:flutter/material.dart';
import 'package:guard/main.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'statepro.dart';

class History extends StatefulWidget {
  final String mode;
  final String mode2;

  const History({super.key, required this.mode,required this.mode2});

  @override
  State<History> createState() => _HistoryState();
}

class _HistoryState extends State<History> {
  late String currentMode = widget.mode;
  late String currentMode2 = widget.mode2;

  List<String> modes = ["All", "Motion", "Distance", "Fire"];

  List<Map<String, String>> historyTemp = [];
  List<Map<String, String>> history = [];

  @override
  void initState() {
    super.initState();
    final socket = context.read<SocketService>().socket;
    connectSocket(socket);
  }

  void connectSocket(socket) {
    socket.emit("getData");
    if (!mounted) return;

    sendHis(socket);
    socket.on("deletedHis", (data) {
      if (data == "deleted") {
        connectSocket(socket);
      }
    });
  }

  void sendHis(socket) {
    socket.on("sendHis", (data) {
    if (!mounted) return;
      setState(() {
        historyTemp = List<Map<String, String>>.from(
          data.map(
            (item) => Map<String, String>.from(
              item.map(
                (key, value) => MapEntry(key.toString(), value.toString()),
              ),
            ),
          ),
        );
      });

      sort();
    });
  }

  void sort() {
    if (currentMode == "all") {
      setState(() {
        history = historyTemp;
      });
    } else if (currentMode == "flame") {
      setState(() {
        history = historyTemp.where((his) {
          return his.containsKey("flame");
        }).toList();
      });
    } else if (currentMode == "status") {
      setState(() {
        history = historyTemp.where((his) {
          return his.containsKey("status");
        }).toList();
      });
    } else if (currentMode == "distance") {
      setState(() {
        history = historyTemp.where((his) {
          return his.containsKey("distance");
        }).toList();
      });
    } else if (currentMode == "motion") {
      setState(() {
        history = historyTemp.where((his) {
          return his.containsKey("state");
        }).toList();
      });
    }
  }

  void deleteHis(socket, id, db) {
    socket.emit("deleteHis", {"id": id, "db": db});
  }

  @override
  Widget build(BuildContext context) {
    final back = context.watch<ThemeProvider>().backColor1;
    final textColor = context.watch<ThemeProvider>().textColor;
    final cardColor = context.watch<ThemeProvider>().cardColor;
    final iconColor = context.watch<ThemeProvider>().iconColor;
    final socket = context.read<SocketService>().socket;

    return Scaffold(
      backgroundColor: back,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: back,
        toolbarHeight: 140,
        title: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: Icon(Icons.arrow_back_outlined),
                  color: textColor,
                ),
                Text(
                  "History",
                  style: TextStyle(color: textColor, fontSize: 20),
                ),
                IconButton(
                  onPressed: () {
                    connectSocket(socket);
                  },
                  icon: Icon(Icons.history_outlined, color: textColor),
                ),
              ],
            ),

            SizedBox(height: 40),
            Container(
              width: double.infinity,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: modes.map((mo) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              if (mo == "All") {
                                currentMode = "all";
                              } else if (mo == "Distance") {
                                currentMode = "distance";
                              } else if (mo == "Fire") {
                                currentMode = "flame";
                              } else if (mo == "Motion") {
                                currentMode = "motion";
                              }

                              currentMode2 = mo;
                            });
                            sort();
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Icon(Icons.history_outlined),
                              SizedBox(width: 5),
                              Text(mo),
                            ],
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: currentMode2 == mo
                                ? Color(0xff2546ee)
                                : cardColor,
                            foregroundColor: textColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadiusGeometry.circular(5),
                            ),
                          ),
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
      body: SingleChildScrollView(
        padding: EdgeInsets.all(10),
        child: Column(
          children: [
            SizedBox(height: 10),
            ...history.map((his) {
              return Container(
                width: double.infinity,
                margin: EdgeInsets.only(top: 20),
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      his["flame"] == "0"
                          ? Icons.fireplace_outlined
                          : his["state"] == "1"
                          ? Icons.motion_photos_on_outlined
                          : Icons.social_distance,

                      color: his["flame"] == "0"
                          ? Color(0xffffa41c)
                          : his["state"] == "1"
                          ? Color(0xff4e33ab)
                          : Color(0xff1bb073),
                    ),
                    Container(
                      width: 3,
                      height: 30,
                      decoration: BoxDecoration(
                        color: back,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    Column(
                      children: [
                        Text(
                          his["flame"] == "0"
                              ? "Fire Detected"
                              : his["state"] == "1"
                              ? "Motion Detected"
                              : "Got very closer: " +
                                    his["distance"].toString() +
                                    " cm",
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight(600),
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          his["createdAt"].toString(),
                          style: TextStyle(
                            color: Color(0xec717171),
                            fontWeight: FontWeight(600),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      width: 3,
                      height: 30,
                      decoration: BoxDecoration(
                        color: back,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        deleteHis(
                          socket,
                          his["_id"],
                          his.containsKey("flame")
                              ? "fire"
                              : his.containsKey("distance")
                              ? "ultra"
                              : "motion",
                        );
                      },
                      icon: Icon(
                        Icons.delete_outline,
                        color: Color(0xffb22b44),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
