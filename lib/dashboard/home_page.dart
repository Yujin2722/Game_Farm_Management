import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home_dashboard_page.dart';
import 'breeding_page.dart';
import 'health_page.dart';
import 'inventory_page.dart';
import 'reports_page.dart';
import 'customers_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? username;
  int _selectedIndex = 0;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _loadUsername();
    _pageController = PageController();
  }

  Widget _buildImageIcon(String assetPath, int index) {
    final isSelected = _selectedIndex == index;
    final color = isSelected
        ? const Color.fromRGBO(14, 70, 50, 1) 
        : const Color.fromARGB(255, 84, 103, 89);                    

    return ColorFiltered(
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      child: Image.asset(
        assetPath,
        width: MediaQuery.of(context).size.width * 0.07,
        height: MediaQuery.of(context).size.width * 0.07,
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _loadUsername() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      username = prefs.getString('username') ?? 'User';
    });
  }

  void _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _pageController.jumpToPage(index);
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = const Color.fromRGBO(14, 70, 50, 1);

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(4.0),
          child: Image.asset('assets/images/logo.png'),
        ),
        titleSpacing: 0,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Game Farm Management',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: _logout,
              color: Colors.white,
            ),
          ],
        ),
        backgroundColor: primaryColor,
      ),
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        children: [
          HomeDashboardPage(
            onNavigateToPage: _onItemTapped,
          ),
          const BreedingPage(),
          const HealthPage(),
          const InventoryPage(),
          const ReportsPage(),
          const CustomersPage(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        iconSize: MediaQuery.of(context).size.width * 0.09,
        currentIndex: _selectedIndex,
        selectedItemColor: const Color.fromRGBO(14, 70, 50, 1),
        unselectedItemColor: const Color.fromARGB(255, 84, 103, 89),
        selectedLabelStyle: GoogleFonts.poppins(
          fontSize: MediaQuery.of(context).size.width * 0.03,
          fontWeight: FontWeight.w500,
        ),
        unselectedLabelStyle: GoogleFonts.poppins(
          fontSize: MediaQuery.of(context).size.width * 0.03,
          fontWeight: FontWeight.w400,
        ),
        onTap: _onItemTapped,
        items: [
          BottomNavigationBarItem(
            icon: _buildImageIcon('assets/images/home.png', 0),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: _buildImageIcon('assets/images/breeding.png', 1),
            label: 'Breeding',
          ),
          BottomNavigationBarItem(
            icon: _buildImageIcon('assets/images/health.png', 2),
            label: 'Health',
          ),
          BottomNavigationBarItem(
            icon: _buildImageIcon('assets/images/inventory.png', 3),
            label: 'Inventory',
          ),
          BottomNavigationBarItem(
            icon: _buildImageIcon('assets/images/reports.png', 4),
            label: 'Reports',
          ),
          BottomNavigationBarItem(
            icon: _buildImageIcon('assets/images/customers.png', 5),
            label: 'Users',
          ),
        ],
      ),
    );
  }
}
