import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:guard/main.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'statepro.dart';
import 'register.dart';
import 'myapp.dart';
import 'package:url_launcher/url_launcher.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  late Map<String, String> userDetails = {};
  final Uri _externalWeb = Uri.parse("http://192.168.8.22:5500");

  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  bool viewPass = false;
  bool isEditable = true;

  Future<void> findUser() async {
    final url = Uri.parse("http://192.168.8.22:5000/findUser");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(userDetails),
    );

    final res = jsonDecode(response.body);

    context.read<UserProvider>().setUser(res);

    if (res["state"] == "1") {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xff101c42),
          content: Text("Login Successful"),
          duration: Duration(seconds: 2),
        ),
      );
      Navigator.push(context, MaterialPageRoute(builder: (context) => Navs()));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xff101c42),
          content: Text("Login UnSuccessful"),
          duration: Duration(seconds: 2),
        ),
      );
      _email.clear();
      _password.clear();
    }
  }

  Future<void> openLink() async {
    if (!await launchUrl(
      _externalWeb,
      mode: LaunchMode.externalApplication, // 👈 IMPORTANT
    )) {
      throw Exception('Could not launch $_externalWeb');
    }
  }

  @override
  Widget build(BuildContext context) {
    final back = context.watch<ThemeProvider>().backColor1;
    final textColor = context.watch<ThemeProvider>().textColor;
    final cardColor = context.watch<ThemeProvider>().cardColor;
    final iconColor = context.watch<ThemeProvider>().iconColor;

    return Scaffold(
      backgroundColor: back,
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: 150),
            Image.asset("assets/images/guard.png"),
            Container(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  TextField(
                    style: TextStyle(color: textColor, fontSize: 20),
                    controller: _email,
                    enabled: isEditable,
                    onChanged: (value) {
                      setState(() {
                        userDetails["email"] = value;
                      });
                    },
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: cardColor,
                      hintText: "Email e.g. example@example.com",
                      hintStyle: TextStyle(color: Color(0xffa8a8a8)),
                      suffixIcon: Icon(
                        Icons.email_outlined,
                        color: Color(0xffa8a8a8),
                      ),
                    ),
                  ),
                  SizedBox(height: 40),

                  TextField(
                    style: TextStyle(color: textColor, fontSize: 20),
                    controller: _password,
                    enabled: isEditable,
                    onChanged: (value) {
                      setState(() {
                        userDetails["password"] = value;
                      });
                    },
                    keyboardType: TextInputType.visiblePassword,
                    obscureText: true,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: cardColor,
                      hintText: "Password",
                      hintStyle: TextStyle(color: Color(0xffa8a8a8)),
                      suffixIcon: Icon(
                        viewPass
                            ? Icons.remove_red_eye
                            : Icons.remove_red_eye_outlined,
                        color: Color(0xffa8a8a8),
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => Register()),
                          );
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              "Register",
                              style: TextStyle(color: Color(0xff2b52ff)),
                            ),
                            SizedBox(width: 10),
                            Icon(Icons.app_registration, color: Color(0xff2b52ff)),
                          ],
                        ),
                      ),
                      TextButton(
                          onPressed: () {
                            openLink();
                          },
                          child: Text("Forgot password")
                      ),
                    ],
                  ),

                  SizedBox(height: 50),

                  ElevatedButton(
                    onPressed: () {
                      findUser();
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          "Login",
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight(500),
                          ),
                        ),
                        Icon(Icons.login, color: textColor),
                      ],
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xff2b51ff),
                      foregroundColor: Color(0xff2b51ff),
                      padding: EdgeInsets.all(10),
                      minimumSize: Size(0, 50),
                      maximumSize: Size(100, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
