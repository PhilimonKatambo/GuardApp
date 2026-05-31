import 'package:flutter/material.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class ThemeProvider extends ChangeNotifier {

  Color backColor1 = const Color(0xFF041038);
  Color textColor = const Color(0xFFffffff);
  Color cardColor = const Color(0xff101c42);
  Color iconColor = const Color(0xff1c74a1);

  void changeTheme(){
    notifyListeners();
  }
}

class UserProvider extends ChangeNotifier {

  Map<String, dynamic>? user = {};

  bool get isLoggedIn => user != null;

  void setUser(Map<String, dynamic> userData) {
    user = userData;
    notifyListeners();
  }

  void logout() {
    user = null;
    notifyListeners();
  }
}

class SocketService with ChangeNotifier {
  late IO.Socket socket;
  bool isConnected = false;

  void connect() {
    socket = IO.io(
      'http://192.168.8.22:5000',
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .build(),
    );

    socket.connect();

    socket.onConnect((_) {
      isConnected = true;
      notifyListeners();
      print("Connected");
    });

    socket.onDisconnect((_) {
      isConnected = false;
      notifyListeners();
      print("Disconnected");
    });
  }

  void disconnect() {
    socket.disconnect();
    socket.dispose();
  }
}