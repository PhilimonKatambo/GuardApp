import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'statepro.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  @override
  Widget build(BuildContext context) {
    final back = context.watch<ThemeProvider>().backColor1;
    final textColor = context.watch<ThemeProvider>().textColor;
    final cardColor = context.watch<ThemeProvider>().cardColor;
    final iconColor = context.watch<ThemeProvider>().iconColor;

    final user = context.watch<UserProvider>().user;

    return Scaffold(
      backgroundColor: back,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: back,
        title: Row(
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
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Stack(
          children: [
            Container(
              width: double.infinity,
              child: Column(
                children: [
                  Container(
                    height: 100,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  SizedBox(height: 20),
                  Container(
                    height: 700,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ],
              ),
            ),

            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Container(
                      margin: EdgeInsets.only(top: 30),
                      padding: EdgeInsets.all(10),
                      child: Image.asset(
                        'assets/images/guard.png',
                        width: 100,
                        height: 100,
                        fit: BoxFit.contain,
                      ),
                      decoration: BoxDecoration(
                        color: textColor,
                        borderRadius: BorderRadius.circular(50),
                        border: Border.all(color: iconColor, width: 2),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 40),

                Container(
                  padding: EdgeInsets.all(10),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            "Name:",
                            style: TextStyle(color: textColor, fontSize: 20),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              style: TextStyle(color: textColor),
                              decoration: InputDecoration(
                                hintText: user?["Name"].toString(),
                                filled: true,
                                fillColor: back,
                                hintStyle: TextStyle(color: Color(0xffc6c6c6)),
                                suffixIcon: Icon(Icons.drive_file_rename_outline_outlined,color: textColor)
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            "Email: ",
                            style: TextStyle(color: textColor, fontSize: 20),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              style: TextStyle(color: textColor),
                              decoration: InputDecoration(
                                hintText: user?["email"].toString(),
                                filled: true,
                                fillColor: back,
                                hintStyle: TextStyle(color: Color(0xffc6c6c6)),
                                suffixIcon: Icon(Icons.email_outlined,color: textColor)
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            "Location: ",
                            style: TextStyle(color: textColor, fontSize: 20),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              style: TextStyle(color: textColor),
                              decoration: InputDecoration(
                                hintText: user?["location"].toString(),
                                filled: true,
                                fillColor: back,
                                hintStyle: TextStyle(color: Color(0xffc6c6c6)),
                                  suffixIcon: Icon(Icons.location_on_outlined,color: textColor)
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            "House Number: ",
                            style: TextStyle(color: textColor, fontSize: 20),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              style: TextStyle(color: textColor),
                              decoration: InputDecoration(
                                  hintText: user?["house_number"].toString(),
                                  filled: true,
                                  fillColor: back,
                                  hintStyle: TextStyle(color: Color(0xffc6c6c6)),
                                  suffixIcon: Icon(Icons.house_outlined,color: textColor)
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 30),
                      Text(
                          "=========== Change Password ===========",
                        style: TextStyle(
                          color:  iconColor, //Color(0xff92dbbd),
                          fontSize: 16,
                        ),
                      ),

                      SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            "Old Password: ",
                            style: TextStyle(color: textColor, fontSize: 20),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              style: TextStyle(color: textColor),
                              decoration: InputDecoration(
                                  hintText: "XXXXXXXXXXX",
                                  filled: true,
                                  fillColor: back,
                                  hintStyle: TextStyle(color: Color(0xffc6c6c6)),
                                  suffixIcon: Icon(Icons.password_outlined,color: textColor)
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            "New Password: ",
                            style: TextStyle(color: textColor, fontSize: 20),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              style: TextStyle(color: textColor),
                              decoration: InputDecoration(
                                  hintText: "XXXXXXXXXXX",
                                  filled: true,
                                  fillColor: back,
                                  hintStyle: TextStyle(color: Color(0xffc6c6c6)),
                                  suffixIcon: Icon(Icons.password_outlined,color: textColor)
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            "Confirm Password: ",
                            style: TextStyle(color: textColor, fontSize: 20),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              style: TextStyle(color: textColor),
                              decoration: InputDecoration(
                                  hintText: "XXXXXXXXXXX",
                                  filled: true,
                                  fillColor: back,
                                  hintStyle: TextStyle(color: Color(0xffc6c6c6)),
                                  suffixIcon: Icon(Icons.password_outlined,color: textColor)
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 20),

                      ElevatedButton(
                          onPressed: (){},
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text("Update", style: TextStyle(color: textColor),),
                              Icon(Icons.upload_outlined,color: textColor)
                            ],
                          ),

                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xff2546ee),
                          foregroundColor: textColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadiusGeometry.circular(10)
                          ),

                          padding: EdgeInsets.all(10),
                          minimumSize: Size(0, 50),
                          maximumSize: Size(100, 50),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
