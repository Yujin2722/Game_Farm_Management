import 'package:flutter/material.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import '/services/database_helper.dart';

class BreedingPage extends StatefulWidget {
  const BreedingPage({super.key});

  @override
  BreedingDashboardPageState createState() => BreedingDashboardPageState();
}

class BreedingDashboardPageState extends State<BreedingPage> {
  List<Map<String, dynamic>> schedules = [];
  List<Map<String, dynamic>> history = [];

  final animal1Controller = TextEditingController();
  final animal2Controller = TextEditingController();
  final breedingDateController = TextEditingController();
  final expectedBirthController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final breedingDateFormatter = MaskTextInputFormatter(mask: '##-##-##');

  Future<void> _loadSchedules() async {
    final data = await DatabaseHelper.instance.getAllSchedules();

    List<Map<String, dynamic>> pending = [];
    List<Map<String, dynamic>> done = [];

    for (var item in data) {
      final dateParts = item['expectedBirth'].toString().split('-');
      final day = int.parse(dateParts[0]);
      final month = int.parse(dateParts[1]);
      final year = 2000 + int.parse(dateParts[2]);

      final expectedDate = DateTime(year, month, day);

      if (expectedDate.isBefore(DateTime.now())) {
      done.add({
        'animal1': item['animal1'].toString(),
        'animal2': item['animal2'].toString(),
        'breedingDate': item['breedingDate'].toString(),
        'expectedBirth': item['expectedBirth'].toString(),
        'id': item['id'],
      });
    } else {
      pending.add(item);
    }
  }

    setState(() {
      schedules = pending;
      history = done;
    });
  }

  String? validateDate(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a date';
    }

    final regex = RegExp(r'^\d{2}-\d{2}-\d{2}$');
    if (!regex.hasMatch(value)) {
      return 'Enter date as DD-MM-YY';
    }

    try {
      final parts = value.split('-');
      final day = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final year = int.parse(parts[2]);

      final fullYear = 2000 + year;

      final date = DateTime(fullYear, month, day);

      if (date.day != day || date.month != month || date.year != fullYear) {
        return 'Enter a valid calendar date';
      }

    } catch (e) {
      return 'Invalid date input';
    }

    return null; 
  }

  void _clearControllers() {
    animal1Controller.clear();
    animal2Controller.clear();
    breedingDateController.clear();
    expectedBirthController.clear();
  }

  void _deleteSchedule(int id) async {
    await DatabaseHelper.instance.deleteSchedule(id);
    _loadSchedules();
  }

  @override
  void initState() {
    super.initState();
    _loadSchedules();
  }

  final dateFormatter = MaskTextInputFormatter(
    mask: '##/##/####',
    filter: {"#": RegExp(r'[0-9]')},
  );

  void _openAddScheduleDialog() {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(
        'Add Breeding Schedule',
        style: TextStyle(
          color: Color(0xFF0e4632),
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView( 
          scrollDirection: Axis.vertical,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: animal1Controller,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Required';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  labelText: 'First Gamefowl',
                  labelStyle: TextStyle(color: Color(0xFF0e4632)),
                ),
              ),
              TextFormField(
                controller: animal2Controller,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Required';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  labelText: 'Second Gamefowl',
                  labelStyle: TextStyle(color: Color(0xFF0e4632)),
                ),
              ),
              TextFormField(
                controller: breedingDateController,
                inputFormatters: [breedingDateFormatter],
                readOnly: false, 
                validator: validateDate,
                decoration: InputDecoration(
                  labelText: 'Breeding Date (DD-MM-YY)',
                  labelStyle: TextStyle(color: Color(0xFF0e4632), fontSize: 14),
                  suffixIcon: IconButton(
                    icon: Icon(Icons.calendar_today, color: Color(0xFF0e4632)),
                    onPressed: () async {
                      DateTime? pickedDate = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2101),
                        helpText: 'Select Date',
                        builder: (BuildContext context, Widget? child) {
                          return Center(
                            child: SizedBox(
                              width: 300,
                              height: 450,
                              child: Theme(
                                data: ThemeData.light().copyWith(
                                  colorScheme: ColorScheme.light(
                                    primary: Color(0xFF0e4632),
                                    onPrimary: Colors.white,
                                    onSurface: Color(0xFF0e4632),
                                  ),
                                  dialogTheme: DialogTheme(backgroundColor: Colors.white),
                                ),
                                child: MediaQuery(
                                  data: MediaQuery.of(context).copyWith(
                                    size: Size(300, 300), 
                                  ),
                                  child: child!,
                                ),
                              ),
                            ),
                          );
                        },
                      );
                      if (pickedDate != null) {
                        String formattedDate =
                            "${pickedDate.day.toString().padLeft(2, '0')}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.year.toString().substring(2)}";
                        setState(() {
                          breedingDateController.text = formattedDate;
                        });
                      }
                    },
                  ),
                ),
              ),
              SizedBox(height: 10),
              TextFormField(
                controller: expectedBirthController,
                inputFormatters: [breedingDateFormatter],
                readOnly: false, 
                validator: validateDate,
                decoration: InputDecoration(
                  labelText: 'Expected Birth (DD-MM-YY)',
                  labelStyle: TextStyle(color: Color.fromRGBO(14, 70, 50, 1), fontSize: 14),
                  suffixIcon: IconButton(
                    icon: Icon(Icons.calendar_today, color: Color(0xFF0e4632)),
                    onPressed: () async {
                      DateTime? pickedDate = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2101),
                        helpText: 'Select Date',
                        builder: (BuildContext context, Widget? child) {
                          return Center(
                            child: SizedBox(
                              width: 300,
                              height: 450,
                              child: Theme(
                                data: ThemeData.light().copyWith(
                                  colorScheme: ColorScheme.light(
                                    primary: Color(0xFF0e4632),
                                    onPrimary: Colors.white,
                                    onSurface: Color(0xFF0e4632),
                                  ),
                                  dialogTheme: DialogTheme(backgroundColor: Colors.white),
                                ),
                                child: MediaQuery(
                                  data: MediaQuery.of(context).copyWith(
                                    size: Size(300, 300), 
                                  ),
                                  child: child!,
                                ),
                              ),
                            ),
                          );
                        },
                      );
                      if (pickedDate != null) {
                        String formattedDate =
                            "${pickedDate.day.toString().padLeft(2, '0')}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.year.toString().substring(2)}";
                        setState(() {
                          expectedBirthController.text = formattedDate;
                        });
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            _clearControllers();
            Navigator.pop(context);
          },
          child: Text('Cancel', style: TextStyle(color: Colors.black)),
        ),
        ElevatedButton(
          onPressed: () async {
            if (_formKey.currentState!.validate()) {
              final newSchedule = {
                'animal1': animal1Controller.text,
                'animal2': animal2Controller.text,
                'breedingDate': breedingDateController.text,
                'expectedBirth': expectedBirthController.text,
              };

              await DatabaseHelper.instance.insertSchedule(newSchedule);
              await _loadSchedules();
              _clearControllers();
              // ignore: use_build_context_synchronously
              if (mounted) Navigator.pop(context);
            }
          },
          style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF0e4632)),
          child: Text('Save', style: TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.egg_outlined, color: Color(0xFF0e4632)), 
                      SizedBox(width: 8), 
                      Text(
                        'Breeding Dashboard',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color.fromRGBO(14, 70, 50, 1),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  const Text('Track breeding schedules and history.', textAlign: TextAlign.center,)
                ],
              ),
            ),
            SizedBox(height: 16),
            Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  'Breeding Schedules',
                  style: TextStyle(
                    fontSize: 18,
                    color: Color.fromRGBO(239, 108, 0, 1),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              GestureDetector(
                onTap: _openAddScheduleDialog,
                child: Icon(Icons.add_circle_outline, size: 22, color: Color(0xFF0e4632)),
              )
            ],
          ),
          schedules.isEmpty
          ? Padding(
              padding: EdgeInsets.zero,
              child: Text(
                'No breeding schedules available.',
                style: TextStyle(
                  color: Color(0xFF030303),
                ),
              ),
            )
            : Column(
              children: schedules.map((s) {
                return Container(
                  width: 340,
                  margin: EdgeInsets.symmetric(vertical: 4),
                  child: Card(
                    margin: EdgeInsets.zero,
                    child: Stack(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 5,
                              height: 70,
                              decoration: BoxDecoration(
                                color: const Color.fromRGBO(239, 108, 0, 1),
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(12),
                                  bottomLeft: Radius.circular(12),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(right: 40.0),
                                child: ListTile(
                                  title: Text('${s['animal1']} & ${s['animal2']}'),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Date: ${s['breedingDate']}'),
                                      Text('Expected Birth: ${s['expectedBirth']}'),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Positioned(
                          top: -10,
                          right: -6,
                          child: IconButton(
                            icon: Icon(Icons.close, color: const Color.fromRGBO(14, 70, 50, 1), size: 16),
                            padding: EdgeInsets.zero,
                            constraints: BoxConstraints(),
                            onPressed: () => _deleteSchedule(s['id']),
                          ),
                        ),
                        Positioned(
                          top: 34,
                          right: 4,
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Pending',
                              style: TextStyle(
                                color: const Color.fromRGBO(239, 108, 0, 1),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            SizedBox(height: 60),
            Text('Breeding History',
              style: TextStyle(
                fontSize: 18,
                color: Color.fromRGBO(14, 70, 50, 1),
                fontWeight: FontWeight.bold,
              ),
            ),
            ...history.isEmpty
            ? [Text('No breeding history available.')]
              : history.map((s) {
                    return Container(
                    width: 340,
                    margin: EdgeInsets.symmetric(vertical: 4),
                    child: Card(
                      margin: EdgeInsets.zero,
                      child: Stack(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 5,
                                height: 70, 
                                decoration: BoxDecoration(
                                  color: const Color.fromRGBO(14, 70, 50, 1),
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(12),
                                    bottomLeft: Radius.circular(12),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 40.0),
                                  child: ListTile(
                                    title: Text('${s['animal1']} & ${s['animal2']}'),
                                    subtitle: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Breeding Date: ${s['breedingDate']}'),
                                        Text('Date of Birth: ${s['expectedBirth']}'),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Positioned(
                            top: -10,
                            right: -6,
                            child: IconButton(
                              icon: Icon(Icons.close, color: const Color.fromRGBO(14, 70, 50, 1), size: 16),
                              padding: EdgeInsets.zero,
                              constraints: BoxConstraints(),
                              onPressed: () => _deleteSchedule(s['id']),
                            ),
                          ),
                          Positioned(
                            top: 34,
                            right: 4,
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.green.shade100,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Done',
                                style: TextStyle(
                                  color: Colors.green.shade800,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
              }).toList(),
            ],
          ),
        ),
      );
    }
  }
