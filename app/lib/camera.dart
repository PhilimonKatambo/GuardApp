import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'statepro.dart';

class Camera extends StatefulWidget {
  const Camera({super.key});

  @override
  State<Camera> createState() => _CameraState();
}

class _CameraState extends State<Camera> with SingleTickerProviderStateMixin {
  Uint8List? imageBytes;

  late AnimationController _arrowController;
  late Animation<double> _animation;
  late TextEditingController _name = TextEditingController();

  late final socket;

  bool isEditable = true;

  bool show = false;
  bool saved = false;

  String name = "Unknown";
  String nameAlready = "Unknown";

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      socket = context.read<SocketService>().socket;
      connectSocket(socket);
    });
  }


  void connectSocket(socket) {
    socket.emit("camera");

    socket.on('frame', (data) {
      if (!mounted) return;

      try {
        final bytes = base64Decode(data);

        if (!mounted) return;

        setState(() {
          imageBytes = bytes;
        });
      } catch (e) {
        print("Decode error: $e");
      }
    });

    socket.on("saveFaceResponse", (data) {
      print(data);
    });

    socket.on("detected", (data) {
      print(data);
      setState(() {
        nameAlready = data["identity"];
      });
    });
  }

  @override
  void dispose() {
    socket.off('frame');
    socket.off('saveFaceResponse');
    socket.off('detected');
    socket.off('cameraHistoryData');

    // socket.emit("leave_camera");

    super.dispose();
  }

  String safeName(String input) {
    try {
      if (input.isEmpty || input == "Unknown") return "Unknown";

      if (!input.contains("\\")) {
        return input.split(".")[0];
      }

      return input.split("\\").last.split(".")[0];
    } catch (e) {
      return "Unknown";
    }
  }

  @override
  Widget build(BuildContext context) {
    final back = context.watch<ThemeProvider>().backColor1;
    final textColor = context.watch<ThemeProvider>().textColor;
    final cardColor = context.watch<ThemeProvider>().cardColor;
    final iconColor = context.watch<ThemeProvider>().iconColor;

    final isConnected = context.read<SocketService>().isConnected;

    final socket = context.read<SocketService>().socket;

    return Scaffold(
      backgroundColor: back,
      appBar: AppBar(
        backgroundColor: back,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              "Live Camera",
              style: TextStyle(color: textColor, fontWeight: FontWeight(600)),
            ),

            Icon(Icons.more_vert_outlined, color: textColor),
          ],
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50),
              ),
              child: RepaintBoundary(
                child: isConnected
                    ? (imageBytes != null
                          ? Image.memory(
                              height: 300,
                              imageBytes!,
                              gaplessPlayback: true,
                              fit: BoxFit.cover,
                            )
                          : Text(
                              "Waiting for frame...",
                              style: TextStyle(color: textColor),
                            ))
                    : Text("Connecting...", style: TextStyle(color: textColor)),
              ),
            ),
            SizedBox(height: 10),
            Text(
                safeName(nameAlready),
                style: TextStyle(color: textColor)),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: TextField(
                    style: TextStyle(color: textColor, fontSize: 20),

                    controller: _name,
                    enabled: isEditable,

                    onChanged: (value) {
                      setState(() {
                        name = value;
                      });
                    },

                    decoration: InputDecoration(
                      filled: true,
                      fillColor: cardColor,
                      hintText: nameAlready == "Unknown"
                          ? "Unknown"
                          : safeName(nameAlready),
                      hintStyle: TextStyle(color: Color(0xffa8a8a8)),
                      suffixIcon: Icon(
                        Icons.drive_file_rename_outline_outlined,
                        color: Color(0xffa8a8a8),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () {
                    if (name != "") {
                      socket.emit("saveFace", {"name": name});
                      _name.clear();

                    } else {
                      print("Enter name");
                    }
                  },
                  child: Row(
                    children: [
                      Text(
                        "Save",
                        style: TextStyle(
                          color: textColor,
                          fontSize: 16,
                          fontWeight: FontWeight(500),
                        ),
                      ),
                      SizedBox(width: 10),
                      Icon(Icons.save_outlined, color: textColor),
                    ],
                  ),

                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xff2546ee),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadiusGeometry.circular(5),
                    ),
                  ),
                ),
              ],
            ),
            Container(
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
                  ElevatedButton(
                    onPressed: () {
                      socket.emit("allowFace", {"name": name});
                      _name.clear();
                    },
                    child: Row(
                      children: [
                        Text(
                          "Allow",
                          style: TextStyle(
                            color: textColor,
                            fontSize: 16,
                            fontWeight: FontWeight(500),
                          ),
                        ),
                        SizedBox(width: 10),
                        Icon(Icons.done_all, color: textColor),
                      ],
                    ),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: back,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadiusGeometry.circular(5),
                      ),
                      padding: EdgeInsets.all(10),
                    ),
                  ),
                  SizedBox(width: 10),

                  ElevatedButton(
                    onPressed: () {
                      socket.emit("compare");
                    },
                    child: Row(
                      children: [
                        Text(
                          "Verify",
                          style: TextStyle(
                            color: textColor,
                            fontSize: 16,
                            fontWeight: FontWeight(500),
                          ),
                        ),
                        SizedBox(width: 10),
                        Icon(Icons.compare_outlined, color: textColor),
                      ],
                    ),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: back,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadiusGeometry.circular(5),
                      ),
                      padding: EdgeInsets.all(10),
                    ),
                  ),

                  SizedBox(width: 10),

                  ElevatedButton(
                    onPressed: () {
                      socket.emit("denyFace", {"name": name});
                      _name.clear();
                    },
                    child: Row(
                      children: [
                        Text(
                          "Deny",
                          style: TextStyle(
                            color: textColor,
                            fontSize: 16,
                            fontWeight: FontWeight(500),
                          ),
                        ),
                        SizedBox(width: 10),
                        Icon(Icons.cancel_outlined, color: textColor),
                      ],
                    ),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: back,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadiusGeometry.circular(5),
                      ),
                      padding: EdgeInsets.all(10),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 20),
            CameraHistory(),
          ],
        ),
      ),
    );
  }
}

class CameraHistory extends StatefulWidget {
  const CameraHistory({super.key});

  @override
  State<CameraHistory> createState() => _CameraHistoryState();
}

class _CameraHistoryState extends State<CameraHistory> {
  List<Map<String, String>> recents = [];

  Map<String, Color> colorss = {
    "saved": Color(0xff2546ee),
    "allowed": Color(0xff35856b),
    "denied": Color(0xffb32e46),
  };


  @override
  void initState() {
    super.initState();
    final socket = context.read<SocketService>().socket;
    connectSocket(socket);
  }

  void connectSocket(socket) {
    if(!mounted) return;
    socket.emit("cameraHistory");

    socket.on("cameraHistoryData", (data) {
      if(!mounted) return;
      setState(() {
        recents = List<Map<String, String>>.from(
          data.map(
            (item) => Map<String, String>.from(
              item.map(
                (key, value) => MapEntry(key.toString(), value.toString()),
              ),
            ),
          ),
        );
      });
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final back = context.watch<ThemeProvider>().backColor1;
    final textColor = context.watch<ThemeProvider>().textColor;
    final cardColor = context.watch<ThemeProvider>().cardColor;
    final iconColor = context.watch<ThemeProvider>().iconColor;
    return Container(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Recent operations",
                style: TextStyle(color: textColor, fontWeight: FontWeight(500)),
              ),
              Text(
                "See all",
                style: TextStyle(
                  color: Color(0xffb7bac6),
                  fontWeight: FontWeight.normal,
                  fontSize: 12,
                ),
              ),
            ],
          ),

          SizedBox(height: 5),
          Column(
            children: recents.map((event) {
              return Column(
                children: [
                  SizedBox(height: 10),
                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 35,
                          height: 35,
                          child: Center(
                            child: Text(
                              event["operated"].toString()[0].toUpperCase(),
                              style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                          ),
                          decoration: BoxDecoration(
                            color: colorss[event["operation"].toString()],
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),

                        Container(
                          width: 3,
                          height: 30,
                          decoration: BoxDecoration(color: back),
                        ),

                        Column(
                          children: [
                            Text(
                              event["operated"].toString(),
                              style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight(500),
                                fontSize: 14,
                              ),
                            ),

                            Text(
                              event["createdAt"].toString().split(" ")[0],
                              style: TextStyle(
                                color: Color(0xec717171),
                                fontWeight: FontWeight.normal,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),

                        Container(
                          width: 3,
                          height: 30,
                          decoration: BoxDecoration(color: back),
                        ),

                        Column(
                          children: [
                            Text(
                              event["operation"].toString(),
                              style: TextStyle(
                                color: colorss[event["operation"].toString()],
                                fontWeight: FontWeight.normal,
                                fontSize: 13,
                              ),
                            ),

                            Text(
                              event["createdAt"].toString().split(" ")[1],
                              style: TextStyle(
                                color: Color(0xec717171),
                                fontWeight: FontWeight.normal,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
