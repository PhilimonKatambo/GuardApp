import 'package:flutter/material.dart';
import 'package:guard/fire.dart';
import 'package:guard/history.dart';
import 'package:guard/motion.dart';
import 'package:guard/profile.dart';
import 'package:provider/provider.dart';

import 'statepro.dart';
import 'distance.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isVisible = false;
  @override
  Widget build(BuildContext context) {
    final back = context.watch<ThemeProvider>().backColor1;
    final textColor = context.watch<ThemeProvider>().textColor;
    final cardColor = context.watch<ThemeProvider>().cardColor;
    final iconColor = context.watch<ThemeProvider>().iconColor;

    return Scaffold(
      backgroundColor: back,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: back,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(0),
              child: Image.asset(
                'assets/images/guard.png',
                width: 80,
                height: 40,
                fit: BoxFit.cover,
              ),

              decoration: BoxDecoration(
                color: textColor,
                borderRadius: BorderRadius.circular(10),
              ),
            ),

            Text(
              "Home Security",
              style: TextStyle(color: textColor, fontWeight: FontWeight(700)),
            ),

            Container(
              child: IconButton(
                onPressed: () {
                  Navigator.push(context,
                  MaterialPageRoute(builder: (context) => Profile()),
                  );
                },
                icon: Icon(
                  Icons.perm_identity_outlined,
                  size: 30,
                  color: iconColor,
                ),
                padding: EdgeInsets.all(0),
              ),

              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ],
        ),
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(15),
        child: Stack(
          children: [
            Column(
              children: [
                Distance(),
                SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [Flame(), SizedBox(width: 10), FireVoltage()],
                ),

                SizedBox(height: 20),
                Motion(),
              ],
            ),

            Positioned(
              right: 40,
              bottom: 80,
              child: AnimatedOpacity(
                opacity: isVisible ? 1.0 : 0.0,
                duration: Duration(milliseconds: 300),
                child: Container(
                  width: 130,
                  decoration: BoxDecoration(
                    color: back,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey,
                        blurRadius: 2,
                        offset: Offset(0, 0),
                      ),
                    ],
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Column(
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => History(mode: "all",mode2: "All"),
                            ),
                          );
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Icon(Icons.history),
                            SizedBox(width: 5),
                            Text("History"),
                          ],
                        ),

                        style: ElevatedButton.styleFrom(
                          backgroundColor: back,
                          foregroundColor: textColor,
                          padding: EdgeInsets.all(10),
                          minimumSize: Size(130, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ),

                      Container(
                        width: 100,
                        height: 5,
                        decoration: BoxDecoration(color: cardColor),
                      ),
                      ElevatedButton(
                        onPressed: () {},
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Icon(Icons.device_hub_outlined),
                            SizedBox(width: 20),
                            Text("Sensors"),
                          ],
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: back,
                          foregroundColor: textColor,
                          padding: EdgeInsets.all(10),
                          minimumSize: Size(130, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            isVisible = !isVisible;
          });
        },

        backgroundColor: back,
        child: Center(
          child: Icon(Icons.more_vert_outlined, color: textColor, size: 20),
        ),
      ),
    );
  }
}
