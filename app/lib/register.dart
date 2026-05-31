import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:guard/login.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'statepro.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  late Map<String, String> userDetails = {};

  final TextEditingController _email = TextEditingController();
  final TextEditingController _fname = TextEditingController();
  final TextEditingController _surname = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _location = TextEditingController();
  final TextEditingController _houseNumber = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confPassword = TextEditingController();

  String pass = "";
  bool isEditable = true;
  bool viewPass = false;

  Future<void> saveUser() async {
    final url = Uri.parse("http://192.168.8.22:5000/saveUser");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(userDetails),
    );

    final res = jsonDecode(response.body);
    if (res["state"] == "1") {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xff101c42),
          content: Text("Register Successful"),
          duration: Duration(seconds: 2),
        ),
      );

      _email.clear();
      _location.clear();
      _houseNumber.clear();
      _password.clear();
      _confPassword.clear();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xff101c42),
          content: Text("Register UnSuccessful"),
          duration: Duration(seconds: 2),
        ),
      );
    }
    // if(response){
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     SnackBar(
    //       content: Text("Confirm password should be equal to initial password"),
    //       duration: Duration(seconds: 2),
    //     ),
    //   );
    // }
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
            SizedBox(height: 50),
            Image.asset("assets/images/guard.png"),
            Container(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  TextField(
                    style: TextStyle(color: textColor, fontSize: 20),
                    controller: _fname,
                    enabled: isEditable,
                    onChanged: (value) {
                      setState(() {
                        userDetails["Name"] = value;
                      });
                    },
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: cardColor,
                      hintText: "Name",
                      hintStyle: TextStyle(color: Color(0xffa8a8a8)),
                      suffixIcon: Icon(
                        Icons.perm_identity,
                        color: Color(0xffa8a8a8),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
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
                    controller: _location,
                    enabled: isEditable,
                    onChanged: (value) {
                      setState(() {
                        userDetails["location"] = value;
                      });
                    },
                    keyboardType: TextInputType.numberWithOptions(),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: cardColor,
                      hintText: "Location",
                      hintStyle: TextStyle(color: Color(0xffa8a8a8)),
                      suffixIcon: Icon(
                        Icons.location_on_outlined,
                        color: Color(0xffa8a8a8),
                      ),
                    ),
                  ),
                  SizedBox(height: 40),

                  TextField(
                    style: TextStyle(color: textColor, fontSize: 20),
                    controller: _houseNumber,
                    enabled: isEditable,
                    onChanged: (value) {
                      setState(() {
                        userDetails["house_number"] = value;
                      });
                    },
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: cardColor,
                      hintText: "House number",
                      hintStyle: TextStyle(color: Color(0xffa8a8a8)),
                      suffixIcon: Icon(Icons.numbers, color: Color(0xffa8a8a8)),
                    ),
                  ),
                  SizedBox(height: 40),

                  TextField(
                    style: TextStyle(color: textColor, fontSize: 20),
                    controller: _password,
                    enabled: isEditable,
                    onChanged: (value) {
                      setState(() {
                        pass = value.toString();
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
                  SizedBox(height: 20),

                  TextField(
                    style: TextStyle(color: textColor, fontSize: 20),
                    controller: _confPassword,
                    enabled: isEditable,
                    onChanged: (value) {
                      setState(() {
                        if (pass == value.toString()) {
                          userDetails["password"] = value;
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "Confirm password should be equal to initial password",
                              ),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        }
                      });
                    },
                    keyboardType: TextInputType.visiblePassword,
                    obscureText: true,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: cardColor,
                      hintText: "Confirm password",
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
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => Login()),
                      );
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          "Login",
                          style: TextStyle(color: Color(0xff2b52ff)),
                        ),
                        SizedBox(width: 10),
                        Icon(Icons.app_registration, color: Color(0xff2b52ff)),
                      ],
                    ),
                  ),

                  SizedBox(height: 30),

                  ElevatedButton(
                    onPressed: () {
                      saveUser();
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          "Register",
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight(500),
                          ),
                        ),
                        Icon(Icons.app_registration, color: textColor),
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
