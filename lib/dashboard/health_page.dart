import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import '/services/database_helper.dart'; 

class HealthPage extends StatefulWidget {
  const HealthPage({super.key});

  @override
  HealthDashboardPageState createState() => HealthDashboardPageState();
}

class HealthDashboardPageState extends State<HealthPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _animalIdController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  String _selectedRecordType = 'vaccination';
  List<Map<String, dynamic>> healthRecords = [];

  final dateFormatter = MaskTextInputFormatter(
    mask: '##-##-##',
    filter: {"#": RegExp(r'[0-9]')},
  );

  @override
  void initState() {
    super.initState();
    _loadHealthRecords();
  }

  Future<void> _loadHealthRecords() async {
    final data = await DatabaseHelper.instance.getAllHealthRecords();
    setState(() {
      healthRecords = data;
    });
  }

  Future<void> _addHealthRecord() async {
    if (_formKey.currentState!.validate()) {
      await DatabaseHelper.instance.insertHealthRecord({
        'animal_id': _animalIdController.text,
        'record_type': _selectedRecordType,
        'description': _descriptionController.text,
        'date': _dateController.text,
      });

      _animalIdController.clear();
      _descriptionController.clear();
      _dateController.clear();
      // ignore: use_build_context_synchronously
      Navigator.of(context).pop();
      _loadHealthRecords();
    }
  }

  Future<void> _deleteHealthRecord(int id) async {
    await DatabaseHelper.instance.deleteHealthRecord(id);
    _loadHealthRecords();
  }

  String? _validateDate(String? value) {
    if (value == null || value.isEmpty) return 'Please enter a date';
    final regex = RegExp(r'^\d{2}-\d{2}-\d{2}$');
    if (!regex.hasMatch(value)) return 'Enter date as DD-MM-YY';

    try {
      final parts = value.split('-');
      final day = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final year = int.parse(parts[2]);
      final fullYear = 2000 + year;
      final date = DateTime(fullYear, month, day);
      if (date.day != day || date.month != month || date.year != fullYear) {
        return 'Invalid calendar date';
      }
    } catch (e) {
      return 'Invalid date';
    }
    return null;
  }

  void _showAddHealthRecordDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Add Health Record',
            style: TextStyle(color: Color(0xFF0e4632), fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _animalIdController,
                    decoration: const InputDecoration(
                      labelText: 'Animal ID',
                      labelStyle: TextStyle(color: Color(0xFF0e4632)),
                    ),
                    validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(5),
                    ],
                  ),
                  DropdownButtonFormField<String>(
                    value: _selectedRecordType,
                    decoration: const InputDecoration(
                      labelText: 'Record Type',
                      labelStyle: TextStyle(color: Color(0xFF0e4632)),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'vaccination', child: Text('Vaccination')),
                      DropdownMenuItem(value: 'disease', child: Text('Disease')),
                      DropdownMenuItem(value: 'checkup', child: Text('Check-up')),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _selectedRecordType = value);
                    },
                  ),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      labelStyle: TextStyle(color: Color(0xFF0e4632)),
                    ),
                    validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                  ),
                  TextFormField(
                    controller: _dateController,
                    inputFormatters: [dateFormatter],
                    validator: _validateDate,
                    decoration: InputDecoration(
                      labelText: 'Date (DD-MM-YY)',
                      labelStyle: const TextStyle(color: Color(0xFF0e4632)),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.calendar_today, color: Color(0xFF0e4632)),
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
                            setState(() {
                              _dateController.text =
                                  "${pickedDate.day.toString().padLeft(2, '0')}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.year.toString().substring(2)}";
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
                _formKey.currentState?.reset();
                _animalIdController.clear();
                _descriptionController.clear();
                _dateController.clear();
                Navigator.of(context).pop();
              },
              child: const Text('Cancel', style: TextStyle(color: Color(0xFF0e4632),)),
            ),
            ElevatedButton(
              onPressed: _addHealthRecord,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0e4632)),
              child: const Text('Add Record', style: TextStyle(color: Color.fromRGBO(253, 253, 253, 1),)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.monitor_heart_outlined, color: Color(0xFF0e4632)), 
                SizedBox(width: 8), 
                const Text(
                  'Health Dashboard',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF0e4632)),
                ),  
              ],
            ),
            const SizedBox(height: 5),
            const Text(
              'Track vaccinations, diseases, and health check-ups.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Expanded(
                          child: Text(
                            'Health Records',
                            style: TextStyle(
                              fontSize: 18,
                              color: Color.fromRGBO(14, 70, 50, 1),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: _showAddHealthRecordDialog, 
                          child: const Icon(Icons.add_circle_outline, size: 22, color: Color.fromRGBO(14, 70, 50, 1)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width,
                        child: DataTable(
                          headingRowColor: WidgetStateProperty.all(const Color.fromRGBO(14, 70, 50, 1)),
                          headingRowHeight: 36,
                          dataRowMinHeight: 34,
                          columnSpacing: 18, 
                          headingTextStyle: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                          columns: const [
                            DataColumn(label: Text('ID', style: TextStyle(fontSize: 12))),
                            DataColumn(label: Text('Type', style: TextStyle(fontSize: 12))),
                            DataColumn(label: Text('Description', style: TextStyle(fontSize: 12))),
                            DataColumn(label: Text('Date', style: TextStyle(fontSize: 12))),
                          ],
                          rows: healthRecords.map((record) {
                            return DataRow(
                              cells: [
                                DataCell(Text(record['animal_id'] ?? '', style: const TextStyle(fontSize: 12))),
                                DataCell(Text(record['record_type'] ?? '', style: const TextStyle(fontSize: 12))),
                                DataCell(
                                  SizedBox(
                                    width: 60, 
                                    child: Text(
                                      record['description'] ?? '',
                                      style: const TextStyle(fontSize: 12),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                      softWrap: false,
                                    ),
                                  ),
                                ),
                                DataCell(Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(record['date'] ?? ''),
                                    const SizedBox(width: 22),
                                    GestureDetector(
                                      onTap: () => _deleteHealthRecord(record['id']),
                                      child: const Icon(Icons.delete, size: 14, color: Colors.red),
                                    )
                                  ],
                                )),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
