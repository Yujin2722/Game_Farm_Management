// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/database_helper.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  ReportDashboardState createState() => ReportDashboardState();
}

class ReportDashboardState extends State<ReportsPage> {
  int vaccinationCount = 0;
  int diseaseCount = 0;
  int healthCheckupCount = 0;
  int completedBreeding = 0;
  int pendingBreeding = 0;
  int feedQuantity = 0;
  int medicineQuantity = 0;
  int equipmentQuantity = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final healthRecords = await DatabaseHelper.instance.getAllHealthRecords();
    final breedingSchedules = await DatabaseHelper.instance.getAllSchedules();
    final inventoryItems = await DatabaseHelper.instance.getAllInventoryItems();

    setState(() {
      vaccinationCount =
          healthRecords.where((r) => r['record_type'] == 'vaccination').length;
      diseaseCount =
          healthRecords.where((r) => r['record_type'] == 'disease').length;
      healthCheckupCount =
          healthRecords.where((r) => r['record_type'] == 'health_checkup').length;

      final now = DateTime.now();
      completedBreeding = breedingSchedules
      .where((r) {
        try {
          final expectedDate = parseDDMMYY(r['expectedBirth']);
          return expectedDate.isBefore(now);
        } catch (_) {
          return false;
        }
      })
      .length;
      pendingBreeding = breedingSchedules.length - completedBreeding;

      feedQuantity = inventoryItems
          .where((i) => i['category'] == 'Feeds')
          .fold(0, (sum, item) => sum + int.tryParse(item['quantity'])!);
      medicineQuantity = inventoryItems
          .where((i) => i['category'] == 'Medicine')
          .fold(0, (sum, item) => sum + int.tryParse(item['quantity'])!);
      equipmentQuantity = inventoryItems
          .where((i) => i['category'] == 'Equipment')
          .fold(0, (sum, item) => sum + int.tryParse(item['quantity'])!);
    });
  }

    DateTime parseDDMMYY(String dateStr) {
    final parts = dateStr.split('-');
    if (parts.length != 3) throw FormatException('Invalid date format');
    final day = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final year = 2000 + int.parse(parts[2]); 
    return DateTime(year, month, day);
  }

  Widget buildPieChart(List<PieChartSectionData> sections) {
    final totalValue = sections.fold<double>(0, (sum, item) => sum + item.value);

    if (totalValue == 0) {
      return PieChart(PieChartData(
        sections: [
          PieChartSectionData(
            value: 1,
            color: Colors.grey[300], 
            showTitle: false,
          ),
        ],
        centerSpaceRadius: 0,
        sectionsSpace: 0,
        startDegreeOffset: 0,
        borderData: FlBorderData(show: false),
        pieTouchData: PieTouchData(enabled: false),
      ));
    }

    return PieChart(PieChartData(
      sections: sections,
      centerSpaceRadius: 0,
      sectionsSpace: 0,
      startDegreeOffset: 0,
      borderData: FlBorderData(show: false),
      pieTouchData: PieTouchData(enabled: false),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            const Center(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_chart_outlined, color: Color(0xFF0e4632)),
                      SizedBox(width: 8),
                      Text(
                        'Reports Dashboard',
                        style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0e4632)),
                      ),
                    ],
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Overview of health records, breeding schedules, and inventory usage.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Records',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color.fromRGBO(14, 70, 50, 1),
                  ),
                ),
                GestureDetector(
                  onTap: _loadData,
                  child: const Icon(
                    Icons.refresh,
                    color: Color(0xFF0e4632),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            _buildCombinedCard(
              title: 'Breeding Records',
              lines: [
                'Completed Breeding: $completedBreeding',
                'Pending Breeding: $pendingBreeding',
                'Total Breeding: ${completedBreeding + pendingBreeding}',
              ],
              icons: [
                Icons.egg_alt,
                Icons.egg,
                Icons.check_circle,
              ],
              colors: [
                Color.fromRGBO(14, 70, 50, 1), 
                Color.fromRGBO(239, 108, 0, 1), 
                Color.fromRGBO(41, 121, 255, 1), 
              ],
              chart: buildPieChart([
                PieChartSectionData(
                    value: completedBreeding.toDouble(),
                    color: const Color.fromRGBO(14, 70, 50, 1),
                    showTitle: false,),
                PieChartSectionData(
                    value: pendingBreeding.toDouble(),
                    color: const Color.fromRGBO(239, 108, 0, 1),
                    showTitle: false,),
              ]),
            ),
            const SizedBox(height: 6),
            _buildCombinedCard(
              title: 'Health Records',
              lines: [
                'Vaccination Records: $vaccinationCount',
                'Disease Records: $diseaseCount',
                'Check-up Records: $healthCheckupCount',
              ],
              icons: [
                Icons.vaccines,
                Icons.coronavirus,
                Icons.health_and_safety,
              ],
              colors: [
                Color.fromRGBO(14, 70, 50, 1), 
                Color.fromRGBO(239, 108, 0, 1), 
                Color.fromRGBO(41, 121, 255, 1), 
              ],
              chart: buildPieChart([
                PieChartSectionData(
                    value: vaccinationCount.toDouble(),
                    color: const Color.fromRGBO(14, 70, 50, 1),
                    showTitle: false,),
                PieChartSectionData(
                    value: diseaseCount.toDouble(),
                    color: const Color.fromRGBO(239, 108, 0, 1),
                    showTitle: false,),
                PieChartSectionData(
                    value: healthCheckupCount.toDouble(),
                    color: const Color.fromRGBO(41, 121, 255, 1),
                    showTitle: false,),
              ]),
            ),
            const SizedBox(height: 6),
            _buildCombinedCard(
              title: 'Inventory Items',
              lines: [
                'Feeds: $feedQuantity',
                'Medicine: $medicineQuantity',
                'Equipment: $equipmentQuantity',
              ],
              icons: [
                Icons.rice_bowl,         
                Icons.medication_rounded,  
                Icons.build, 
              ],
              colors: [
                Color.fromRGBO(14, 70, 50, 1), 
                Color.fromRGBO(239, 108, 0, 1), 
                Color.fromRGBO(41, 121, 255, 1), 
              ],
              chart: buildPieChart([
                PieChartSectionData(
                    value: feedQuantity.toDouble(),
                    color: const Color.fromRGBO(14, 70, 50, 1),
                    showTitle: false,),
                PieChartSectionData(
                    value: medicineQuantity.toDouble(),
                    color: const Color.fromRGBO(239, 108, 0, 1),
                    showTitle: false,),
                PieChartSectionData(
                    value: equipmentQuantity.toDouble(),
                    color: const Color.fromRGBO(41, 121, 255, 1),
                    showTitle: false,),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCombinedCard({
    required String title,
    required List<String> lines,
    required List<IconData> icons,
    required Widget chart,
    required List<Color> colors,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF34495E),
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (int i = 0; i < lines.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          icons[i],
                          size: 18,
                          color: colors[i], 
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  "${lines[i].split(':')[0]}:",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: colors[i], 
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                lines[i].split(':').length > 1
                                    ? lines[i].split(':')[1].trim()
                                    : '',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: colors[i], 
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 15),
            Flexible(
              flex: 2,
              child: SizedBox(
                width: 200,
                height: 120,
                child: chart,
              ),
            ),
          ],
        ),
      ),
    );
  }
}