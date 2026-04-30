import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class ControlPage extends StatefulWidget {
  const ControlPage({super.key});

  @override
  State<ControlPage> createState() => _ControlPageState();
}

class _ControlPageState extends State<ControlPage> {

  final db = FirebaseDatabase.instance.ref();

  bool openState=false;
  bool buzzer=false;

  // 🔥 ADD THIS (AUTO MODE)
  bool autoMode = true;

  @override
  void initState(){
    super.initState();

    db.child("MobileIoT/Actuator/buzzer").onValue.listen((e){
      setState(()=> buzzer = e.snapshot.value==true);
    });

    // 🔥 LISTEN MODE FROM FIREBASE
    db.child("MobileIoT/Actuator/mode").onValue.listen((e){
      setState(() {
        autoMode = e.snapshot.value == "auto";
      });
    });
  }

  void open(){
    db.child("MobileIoT/Actuator/motor").set("open");
    setState(()=> openState=true);
  }

  void close(){
    db.child("MobileIoT/Actuator/motor").set("close");
    setState(()=> openState=false);
  }

  void toggle(bool v){
    db.child("MobileIoT/Actuator/buzzer").set(v);
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2C),
      appBar: AppBar(title: const Text("Control")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children:[

            // 🏠 IMAGE (animated)
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: Image.asset(
                openState ? "assets/open.png" : "assets/close.png",
                key: ValueKey(openState),
                height: 150,
              ),
            ),

            const SizedBox(height:20),

            AnimatedContainer(
              duration: const Duration(milliseconds:500),
              height:150,width:150,
              decoration: BoxDecoration(
                color: openState?Colors.green:Colors.red,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  openState?"OPEN":"CLOSED",
                  style: const TextStyle(color: Colors.white,fontSize:20),
                ),
              ),
            ),

            const SizedBox(height:30),

            // 🔥 AUTO MODE SWITCH (NEW)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [

                const Text(
                  "Auto Mode",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Switch(
                  value: autoMode,
                  activeColor: Colors.green,
                  onChanged: (val) {
                    db.child("MobileIoT/Actuator/mode")
                        .set(val ? "auto" : "manual");

                    setState(() {
                      autoMode = val;
                    });
                  },
                ),

              ],
            ),

            const SizedBox(height:20),

            // 🔥 BUTTONS (DISABLED WHEN AUTO)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children:[
                ElevatedButton(
                  onPressed: autoMode ? null : open,
                  child: const Text("OPEN"),
                ),
                ElevatedButton(
                  onPressed: autoMode ? null : close,
                  child: const Text("CLOSE"),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // 🔔 BUZZER CONTROL (UNCHANGED)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [

                const Text(
                  "Mute Buzzer",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Switch(
                  value: buzzer,
                  activeColor: Colors.red,
                  onChanged: (val) {
                    FirebaseDatabase.instance
                        .ref("MobileIoT/Actuator/buzzer")
                        .set(val);

                    setState(() {
                      buzzer = val;
                    });
                  },
                ),

              ],
            )
          ],
        ),
      ),
    );
  }
}