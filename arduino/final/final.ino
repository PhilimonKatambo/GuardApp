#include <ESP8266WiFi.h>

const char* ssid = "vampire"; // "Bars";
const char* password = "vampire0"; //"TheWarge9012";

WiFiServer server(80);

void setup() {
  Serial.begin(115200);
  WiFi.begin(ssid, password);

  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
  }

  server.begin();
}

void loop() {
  WiFiClient client = server.available();

  if (client) {
    String request = client.readStringUntil('\r');
    client.flush();

    if (request.indexOf("/LED=ON") != -1) {
      digitalWrite(5, HIGH);
    }
    if (request.indexOf("/LED=OFF") != -1) {
      digitalWrite(5, LOW);
    }

    client.println("HTTP/1.1 200 OK");
    client.println("Content-Type: text/html");
    client.println("");

    client.println("<a href=\"/LED=ON\">ON</a><br>");
    client.println("<a href=\"/LED=OFF\">OFF</a><br>");
  }
}