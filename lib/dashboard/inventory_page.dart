import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import '/services/database_helper.dart'; 

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  InventoryDashboardState createState() => InventoryDashboardState();
}

class InventoryDashboardState extends State<InventoryPage> {
  final Map<String, List<Map<String, String>>> inventory = {
    'Feeds': [],
    'Medicine': [],
    'Equipment': [],
  };

  @override
  void initState() {
    super.initState();
    _loadInventoryFromDatabase();
  }

  void _loadInventoryFromDatabase() async {
  final items = await DatabaseHelper.instance.getAllInventoryItems();
  setState(() {
    inventory.forEach((key, value) => value.clear());

    for (var item in items) {
      final category = item['category'] as String;
      if (!inventory.containsKey(category)) continue;
      inventory[category]!.add({
        'item': item['item'],
        'quantity': item['quantity'],
        'date_added': item['date_added'],
        'id': item['id'].toString(),
      });
    }
  });
}

  Future<void> _addInventoryItem(Map<String, String> newItem) async {
    await DatabaseHelper.instance.insertInventoryItem(newItem);
    _loadInventoryFromDatabase();
  }

  Future<void> _deleteInventoryItem(String category, Map<String, String> item) async {
    final id = int.tryParse(item['id'] ?? '');
    if (id != null) {
      await DatabaseHelper.instance.deleteInventoryItem(id);
      _loadInventoryFromDatabase();
    }
  }

  final dateFormatter = MaskTextInputFormatter(
    mask: '##-##-##',
    filter: {"#": RegExp(r'[0-9]')},
  );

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

  void _showAddItemDialog() {
  final formKey = GlobalKey<FormState>();
  final TextEditingController itemController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController dateController = TextEditingController();

  String tempCategory = 'Feeds'; 

  showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text(
              'Add Inventory Item',
              style: TextStyle(
                color: Color(0xFF0e4632),
                fontWeight: FontWeight.bold,
              ),
            ),
            content: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      value: tempCategory,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        labelStyle: TextStyle(color: Color(0xFF0e4632)),
                      ),
                      items: inventory.keys
                          .map((cat) => DropdownMenuItem(
                                value: cat,
                                child: Text(cat),
                              ))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            tempCategory = value;
                          });
                        }
                      },
                    ),
                    TextFormField(
                      controller: itemController,
                      decoration: const InputDecoration(
                        labelText: 'Item Name',
                        labelStyle: TextStyle(color: Color(0xFF0e4632)),
                      ),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Required' : null,
                        inputFormatters: [
                        LengthLimitingTextInputFormatter(10),
                      ],
                    ),
                    TextFormField(
                      controller: quantityController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Quantity',
                        labelStyle: TextStyle(color: Color(0xFF0e4632)),
                      ),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Required' : null,
                          inputFormatters: [
                        LengthLimitingTextInputFormatter(4),
                      ],
                    ),
                    TextFormField(
                    controller: dateController,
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
                              dateController.text =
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
                  Navigator.of(context).pop();
                },
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Color(0xFF0e4632)),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0e4632),
                ),
                onPressed: () async {
                  if (formKey.currentState!.validate()) {
                    final newItem = {
                      'category': tempCategory,
                      'item': itemController.text,
                      'quantity': quantityController.text,
                      'date_added': dateController.text,
                    };                    
                    await _addInventoryItem(newItem);

                    // ignore: use_build_context_synchronously
                    Navigator.of(context).pop();
                  }
                },
                child: const Text(
                  'Add Item',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          );
        },
      );
    },
  );
}

  Widget _buildCategoryColumn(String category, List<Map<String, String>> items) {
  final Color sideColor;
  final Color textColor;

  switch (category) {
    case 'Feeds':
      sideColor = const Color.fromRGBO(14, 70, 50, 1);
      textColor = const Color.fromRGBO(14, 70, 50, 1);
      break;
    case 'Medicine':
      sideColor = const Color.fromRGBO(239, 108, 0, 1);
      textColor = const Color.fromRGBO(14, 70, 50, 1);
      break;
    case 'Equipment':
      sideColor = const Color.fromRGBO(41, 121, 255, 1);
      textColor = const Color.fromRGBO(14, 70, 50, 1);
      break;
    default:
      sideColor = const Color.fromRGBO(14, 70, 50, 1);
      textColor = const Color(0xFF0e4632);
  }

  IconData getCategoryIcon(String category) {
  switch (category) {
    case 'Feeds':
      return Icons.rice_bowl;
    case 'Medicine':
      return Icons.medication_rounded;
    case 'Equipment':
      return Icons.build_rounded;
    default:
      return Icons.category;
  }
}

  return Expanded(
    child: Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              getCategoryIcon(category),
              color: textColor,
              size: 16,
            ),
            const SizedBox(width: 4),
            Text(
              category,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ...items.map((item) => SizedBox(
          height: 95,
          width: 350, 
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  width: 5,
                  decoration: BoxDecoration(
                    color: sideColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      bottomLeft: Radius.circular(12),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${item['item']}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                        Text(
                          "${item['quantity']} units",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black87,
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Date Added:",
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  "${item['date_added']}",
                                  style: const TextStyle(
                                    color: Colors.black87,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(width: 13),
                                GestureDetector(
                                  onTap: () async {
                                    await _deleteInventoryItem(category, item);
                                  },
                                    child: const Icon(
                                      Icons.delete,
                                      size: 14,
                                      color: Colors.red,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        )),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    final categories = inventory.keys.toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.checklist_sharp, color: Color.fromRGBO(14, 70, 50, 1)), 
                  SizedBox(width: 8), 
                  const Text(
                    'Inventory Dashboard',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF0e4632)),
                  ),  
                ],
              ),
              const SizedBox(height: 5),
              const Text(
                "List and monitor stock levels of farm supplies.",
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      'Inventory Items',
                      style: TextStyle(
                        fontSize: 18,
                        color: Color.fromRGBO(14, 70, 50, 1),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: _showAddItemDialog,
                    child: Icon(Icons.add_circle_outline, size: 22, color: Color(0xFF0e4632)),
                  )
                ],
              ),
              SizedBox(height: 10), 
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: categories
                            .map((cat) => _buildCategoryColumn(cat, inventory[cat]!))
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}