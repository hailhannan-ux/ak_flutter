import 'package:flutter/material.dart';
import 'dashboard.dart';
import 'control.dart';
import 'graph.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  int index = 0;

  final pages = [
    const DashboardPage(),
    const ControlPage(),
    const GraphPage(),
  ];

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: pages[index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: "Dashboard"),
          NavigationDestination(icon: Icon(Icons.tune), label: "Control"),
          NavigationDestination(icon: Icon(Icons.show_chart), label: "Graph"),
        ],
      ),
    );
  }
}