import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {

  final db = FirebaseDatabase.instance.ref();

  String temp="0", hum="0", light="0", wind="0", rain="No Rain";
  int r1=0,r2=0,r3=0;
  String ai="Waiting AI...";

  bool alertShown = false;

  // ✅ FLAGS (IMPORTANT)
  bool tempReady=false;
  bool humReady=false;
  bool lightReady=false;
  bool windReady=false;
  bool rainReady=false;

  final model = FirebaseAI.googleAI().generativeModel(
    model: 'gemini-1.5-flash',
  );

  @override
  void initState() {
    super.initState();

    db.child("MobileIoT/Sensor/temperature").onValue.listen((e){
      temp = e.snapshot.value.toString();
      tempReady = true;
      checkAndRunAI();
      setState(() {});
    });

    db.child("MobileIoT/Sensor/humidity").onValue.listen((e){
      hum = e.snapshot.value.toString();
      humReady = true;
      checkAndRunAI();
      setState(() {});
    });

    db.child("MobileIoT/Sensor/light").onValue.listen((e){
      light = e.snapshot.value.toString();
      lightReady = true;
      checkAndRunAI();
      setState(() {});
    });

    db.child("MobileIoT/Sensor/wind").onValue.listen((e){
      wind = e.snapshot.value.toString();
      windReady = true;
      checkAndRunAI();
      setState(() {});
    });

    db.child("MobileIoT/Sensor/rain1").onValue.listen((e){
      r1=int.tryParse(e.snapshot.value.toString())??0;
      updateRain();
    });

    db.child("MobileIoT/Sensor/rain2").onValue.listen((e){
      r2=int.tryParse(e.snapshot.value.toString())??0;
      updateRain();
    });

    db.child("MobileIoT/Sensor/rain3").onValue.listen((e){
      r3=int.tryParse(e.snapshot.value.toString())??0;
      updateRain();
    });
  }

  // ✅ WEATHER LOGIC
  bool isBadWeather() {
    double t = double.tryParse(temp) ?? 0;
    double w = double.tryParse(wind) ?? 0;
    int l = int.tryParse(light) ?? 0;

    bool rainDetected = rain.contains("Raining");
    bool cloudy = l < 2000;
    bool windy = w > 8.0;
    bool cold = t < 25.0;

    return rainDetected || cloudy || windy || cold;
  }

  // ✅ ALERT
  void showAlert(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("⚠ Warning"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          )
        ],
      ),
    );
  }

  // ✅ RAIN UPDATE
  void updateRain(){
    rain = (r1 < 1800 || r2 < 1800 || r3 < 1800)
        ? "Raining 🌧"
        : "No Rain ☀";

    rainReady = true;

    bool badWeather = isBadWeather();

    if (badWeather && !alertShown) {
      showAlert("⚠ Bad Weather Detected!");
      alertShown = true;
    }

    if (!badWeather) {
      alertShown = false;
    }

    setState(() {});
    checkAndRunAI(); // 🔥 trigger AI
  }

  // ✅ IMPORTANT: RUN AI ONLY WHEN ALL READY
  void checkAndRunAI() {
    if (tempReady && humReady && lightReady && windReady && rainReady) {
      getAI();

      tempReady=false;
      humReady=false;
      lightReady=false;
      windReady=false;
      rainReady=false;
    }
  }

  // ✅ AI FUNCTION (FULL SENSOR)
  Future<void> getAI() async {
    try {

      final response = await model.generateContent([
        Content.text(
            "Temperature: $temp, Humidity: $hum, Light: $light, Wind: $wind, Rain: $rain. "
                "If bad weather say close, otherwise open. Answer only open or close."
        )
      ]);

      if (response.text == null || response.text!.isEmpty) {
        throw Exception("Empty AI response");
      }

      String decision = response.text!.toLowerCase();

      if (decision.contains("close")) {
        decision = "close";
      } else {
        decision = "open";
      }

      await FirebaseDatabase.instance
          .ref("MobileIoT/AI/decision")
          .set(decision);

      setState(() {
        ai = "AI: $decision";
      });

    } catch (e) {
      print("AI ERROR: $e"); // 👈 VERY IMPORTANT

      setState(() {
        ai = "AI Error";
      });
    }
  }

  // ✅ UI CARD
  Widget card(String t,String v,IconData i){
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      width:150,height:130,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
            colors:[Color(0xFF6C5CE7),Color(0xFF00CEC9)]
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children:[
          const SizedBox(height:20),
          Icon(i,color:Colors.white),
          const SizedBox(height:5),
          Text(t,style: const TextStyle(color: Colors.white)),
          Text(v,style: const TextStyle(color: Colors.white,fontSize:16)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
        actions: [

          // 🔓 LOGOUT
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();

              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
              );
            },
          ),
        ],
      ),

      body: Column(
        children: [

          const SizedBox(height:20),

          // 🌤 IMAGE
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            child: Image.asset(
              isBadWeather()
                  ? "assets/rain.png"
                  : "assets/sun.png",
              key: ValueKey(isBadWeather()),
              height: 120,
            ),
          ),

          const SizedBox(height: 10),

          // 🌡 STATUS TEXT
          Text(
            isBadWeather() ? "⚠ Bad Weather" : "✅ Good Weather",
            style: TextStyle(
              color: isBadWeather() ? Colors.red : Colors.green,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height:20),

          // 🎯 CAROUSEL
          CarouselSlider(
            options: CarouselOptions(
              height: 200,
              enlargeCenterPage: true,
              autoPlay: true,
            ),
            items: [
              card("Temp", "$temp °C", Icons.thermostat),
              card("Humidity", "$hum %", Icons.water),
              card("Light", light, Icons.wb_sunny),
              card("Wind", wind, Icons.air),
              card("Rain", rain, Icons.cloud),
              card("AI", ai, Icons.smart_toy),
            ],
          )
        ],
      ),
    );
  }
}