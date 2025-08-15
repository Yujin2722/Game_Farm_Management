import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gamefarm/services/user_guide_pdf_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeDashboardPage extends StatefulWidget {
  final void Function(int)? onNavigateToPage;

  const HomeDashboardPage({super.key, this.onNavigateToPage});

  @override
  State<HomeDashboardPage> createState() => _HomeDashboardPageState();
}

class _HomeDashboardPageState extends State<HomeDashboardPage> {
  String? username;

  @override
  void initState() {
    super.initState();
    _loadUsername();
  }

  void _loadUsername() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      username = prefs.getString('username') ?? 'User';
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            height: 150,
            margin: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              image: const DecorationImage(
                image: AssetImage('assets/images/fowlfight.gif'),
                fit: BoxFit.cover,
              ),
            ),
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Welcome, ${username ?? "User"}',
                  style: GoogleFonts.poppins(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Choose a module below to get started.',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Modules',
              textAlign: TextAlign.start,
              style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: const Color.fromRGBO(14, 70, 50, 1), 
            ),
          ),
          const SizedBox(height: 4),

          Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15.0),
                child: Row(
                  children: [
                    // Breeding Card
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          widget.onNavigateToPage?.call(1); 
                        },
                        child: Card(
                          color: const Color.fromRGBO(14, 70, 50, 1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Image.asset(
                                  'assets/images/breeding.png',
                                  height: 80,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    // Health Card
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          widget.onNavigateToPage?.call(2); 
                        },
                        child: Card(
                          color: const Color.fromRGBO(14, 70, 50, 1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Image.asset(
                                  'assets/images/health.png',
                                  height: 80,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 2), 

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15.0),
                child: Row(
                  children: [
                    // Inventory Card
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          widget.onNavigateToPage?.call(3); 
                        },
                        child: Card(
                          color: const Color.fromRGBO(14, 70, 50, 1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Image.asset(
                                  'assets/images/inventory.png',
                                  height: 80,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    // Reports Card
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          widget.onNavigateToPage?.call(4); // Navigate to Reports
                        },
                        child: Card(
                          color: const Color.fromRGBO(14, 70, 50, 1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Image.asset(
                                  'assets/images/reports.png',
                                  height: 80,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15.0),
                child: Row(
                  children: [
                    // Users
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          widget.onNavigateToPage?.call(5); 
                        },
                        child: Card(
                          color: const Color.fromRGBO(14, 70, 50, 1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Image.asset(
                                  'assets/images/customers.png',
                                  height: 80,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    // Reports Card
                    Expanded(
                      child: InkWell(
                         onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const UserGuidePdfPage()),
                          );
                        },
                        child: Card(
                          color: const Color.fromRGBO(239, 108, 0, 1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Image.asset(
                                  'assets/images/guide.png',
                                  height: 80,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}