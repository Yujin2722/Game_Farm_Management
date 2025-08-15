import 'package:flutter/material.dart';
//import 'package:flutter/rendering.dart' show debugPaintSizeEnabled;
import 'dashboard/home_page.dart';
import 'services/splash_screen.dart';
import 'dashboard/login_page.dart';
import 'dashboard/breeding_page.dart';
import 'dashboard/health_page.dart';
import 'dashboard/inventory_page.dart';
import 'dashboard/reports_page.dart';
import 'dashboard/customers_page.dart';

void main() {
  //debugPaintSizeEnabled = true;
  runApp(const GamefowlFarmApp());
}

class GamefowlFarmApp extends StatelessWidget {
  const GamefowlFarmApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gamefowl Farm Management',
      theme: ThemeData(primarySwatch: Colors.green,),
      home: const SplashScreen(), 
      routes: {
        '/home': (context) => const HomePage(),
        '/login': (context) => const LoginPage(),
        '/breeding': (context) => const BreedingPage(),
        '/health': (context) => const HealthPage(),
        '/inventory': (context) => const InventoryPage(),
        '/reports': (context) => const ReportsPage(),
        '/users': (context) => const CustomersPage(),
      }
    );
  }
}