#include <ESP8266WiFi.h>
#include <ESP8266HTTPClient.h>
#include <WiFiClient.h>
#include <Wire.h>
#include <ArduinoJson.h>

#define TRIG 14
#define ECHO 12

const char* ssid = "TheFxck";         //"Bad!";          // "vampire"; // "Bars";
const char* password = "warge70500";  //"Bros1050";  //vampire0"; //"TheWarge9012";


WiFiServer server(80);

int pinn = 4;
int flamePin = 5;
int analoPin = A0;
int pirPin = 4;

int ledPin = 13;
int BuzzerPin = 16;


void sendData(String path, String json) {
  String url = "http://192.168.8.22:5000/" + String(path);
  const char* servername = url.c_str();

  WiFiClient client;
  HTTPClient http;

  http.begin(client, servername);
  http.addHeader("Content-Type", "application/json");

  int httpResponseCode = http.POST(json);
  http.end();
}

void getCommand() {

  WiFiClient client;
  HTTPClient http;

  http.begin(client, "http://192.168.8.22:5000/command");

  int code = http.GET();

  if (code > 0) {

    String response = http.getString();

    Serial.println(response);

    StaticJsonDocument<200> doc;
    deserializeJson(doc, response);

    String cmd = doc["command"];

    if (cmd == "Allow") {
      digitalWrite(ledPin, HIGH);
    }
    else if(cmd == "Deny"){
      digitalWrite(ledPin, LOW);
      alert();
    }else{
      digitalWrite(ledPin, LOW);
    }
  }

  http.end();
}

void setup() {
  Serial.begin(115200);
  WiFi.begin(ssid, password);

  pinMode(pinn, OUTPUT);
  pinMode(flamePin, INPUT);
  pinMode(analoPin, INPUT);
  pinMode(TRIG, OUTPUT);
  pinMode(ECHO, INPUT);
  pinMode(pirPin, INPUT);
  pinMode(ledPin, OUTPUT);

  pinMode(BuzzerPin, OUTPUT);

  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
  }

  Serial.println(WiFi.localIP());
  server.begin();
}

void alert() {
  for (int i = 0; i <= 5; i++) {
    tone(BuzzerPin, 500);
    digitalWrite(ledPin, HIGH);
    delay(500);
    noTone(BuzzerPin);
    digitalWrite(ledPin, LOW);
    delay(500);
  }
}

// <<<=================================Flame Script=====================================>>>
void flame() {
  int flame = digitalRead(flamePin);
  int flameAnalog = analogRead(analoPin);


  String flameJson = "{\"flame\":" + String(flame) + ",\"flameAnalog\":" + String(flameAnalog) + "}";
  sendData("/flame", flameJson);

  if (flame == LOW) {
    alert();
  }
}

// <<<===========================UltraSonic scripts=========================>>>
void ultraSonic() {
  long duration;
  float distance;

  digitalWrite(TRIG, LOW);
  delayMicroseconds(2);
  digitalWrite(TRIG, HIGH);
  delayMicroseconds(10);
  digitalWrite(TRIG, LOW);

  duration = pulseIn(ECHO, HIGH);
  distance = (duration * 0.034) / 2;

  String UltraJson = "{\"distance\":" + String(distance) + ",\"duration\":" + String(duration) + "}";
  sendData("/ultrasonic", UltraJson);

  if (distance <= 5) {
  }
}

void motionSensor() {
  int state = digitalRead(pirPin);
  int stateAna = analogRead(pirPin);

  String motionJson = "{\"state\":" + String(state) + ",\"voltage\":" + String(stateAna) + "}";
  sendData("/motion", motionJson);

  if (state == HIGH) {
    alert();
  }
  // delay(500);
}



void loop() {
  flame();
  ultraSonic();
  motionSensor();
  getCommand();
  delay(2000);
}
