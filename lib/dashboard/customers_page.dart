import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import '/services/database_helper.dart';

class CustomersPage extends StatefulWidget {
  const CustomersPage({super.key});

  @override
  CustomersPageDashboardState createState() => CustomersPageDashboardState();
}

class CustomersPageDashboardState extends State<CustomersPage> {
  List<Map<String, dynamic>> transactions = [];

  final _formKey = GlobalKey<FormState>();
  final _imageController = TextEditingController();
  final _productController = TextEditingController();
  final _priceController = TextEditingController();
  final _dateController = TextEditingController();
  final _ownerController = TextEditingController();
  String? _imageFileName;
  Uint8List? _imageData;
  bool _showImageError = false;

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      _imageData = await picked.readAsBytes();
      _imageFileName = picked.name;
      _imageController.text = _imageFileName!;
      setState(() {});
    }
  }

  void _addTransaction(StateSetter setStateDialog) async {
    bool formValid = _formKey.currentState!.validate();
    bool imageSelected = _imageData != null;

    setState(() {
      _showImageError = !imageSelected;
    });
    setStateDialog(() {});

    if (!formValid || !imageSelected) return;

    final transaction = {
      'image': base64Encode(_imageData!),
      'product': _productController.text,
      'price': _priceController.text,
      'date': _dateController.text,
      'owner': _ownerController.text,
    };

    await DatabaseHelper.instance.insertTransaction(transaction);
    await _loadTransactionsFromDB();

    _productController.clear();
    _priceController.clear();
    _dateController.clear();
    _ownerController.clear();
    _imageController.clear();
    _imageData = null;
    _imageFileName = null;
    _showImageError = false;

    // ignore: use_build_context_synchronously
    Navigator.pop(context);
  }

  void _deleteTransaction(int index) async {
    final transactionId = transactions[index]['id'] as int?;
    if (transactionId != null) {
      await DatabaseHelper.instance.deleteTransaction(transactionId);
      await _loadTransactionsFromDB();
    } else {
      // fallback: just remove from list if no id (unlikely)
      setState(() {
        transactions.removeAt(index);
      });
    }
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

  final dateFormatter = MaskTextInputFormatter(
    mask: '##-##-##',
    filter: {"#": RegExp(r'[0-9]')},
  );

  @override
  void initState() {
    super.initState();
    _loadTransactionsFromDB();
  }

  Future<void> _loadTransactionsFromDB() async {
    final data = await DatabaseHelper.instance.getAllTransactions();
    setState(() {
      transactions = data;
    });
  }

  void _openAddTransactionDialog() {
  showDialog(
    context: context,
    builder: (_) => StatefulBuilder(
      builder: (BuildContext context, StateSetter setStateDialog) {
        return AlertDialog(
          title: Text(
            "Add New Transaction",
            style: TextStyle(color: Color(0xFF0e4632), fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _imageController,
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: 'Upload Image',
                          labelStyle: TextStyle(color: Color(0xFF0e4632)),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: _showImageError ? Colors.red : Color(0xFF0e4632),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: _showImageError ? Colors.red : Color(0xFF0e4632), width: 2),
                          ),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.upload_file, color: Color(0xFF0e4632)),
                            onPressed: () async {
                              final picker = ImagePicker();
                              final picked = await picker.pickImage(source: ImageSource.gallery);
                              if (picked != null) {
                                _imageData = await picked.readAsBytes();
                                _imageFileName = picked.name;
                                _imageController.text = _imageFileName!;
                                setState(() => _showImageError = false);
                                setStateDialog(() {}); 
                              }
                            },
                            tooltip: 'Upload Image',
                          ),
                        ),
                        cursorColor: Color(0xFF0e4632),
                      ),
                      if (_showImageError)
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0, left: 4.0),
                          child: Text(
                            'Please select an image',
                            style: TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                TextFormField(
                  controller: _productController,
                  decoration: InputDecoration(labelText: 'Breed of Gamefowl', labelStyle: TextStyle(color: Color(0xFF0e4632)),),
                  validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                  inputFormatters: [
                      LengthLimitingTextInputFormatter(11),
                  ],
                ),
                TextFormField(
                  controller: _priceController,
                  decoration: InputDecoration(labelText: 'Price', labelStyle: TextStyle(color: Color(0xFF0e4632)),),
                  validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                  inputFormatters: [
                      LengthLimitingTextInputFormatter(5),
                  ],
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
                TextFormField(
                  controller: _ownerController,
                  decoration: InputDecoration(labelText: 'Buyer', labelStyle: TextStyle(color: Color(0xFF0e4632)),),
                  validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                  inputFormatters: [
                      LengthLimitingTextInputFormatter(20),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () {
                _formKey.currentState?.reset();
                _productController.clear();
                _priceController.clear();
                _dateController.clear();
                _ownerController.clear();
                _imageController.clear();
                _showImageError = false;
                Navigator.of(context).pop();
              },
              child: const Text('Cancel', style: TextStyle(color: Color(0xFF0e4632),)),
            ),
          ElevatedButton(
            onPressed: () => _addTransaction(setStateDialog),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0e4632)),
              child: const Text('Add Transaction', style: TextStyle(color: Color.fromRGBO(253, 253, 253, 1),)),
          )
        ],
      );
    }
  ));
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF9F9F9),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person, color: Color(0xFF0e4632)), 
                  SizedBox(width: 8), 
                  Text(
                    'Transaction Dashboard.',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color.fromRGBO(14, 70, 50, 1),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              const Text('Transaction history and recent purchases.', textAlign: TextAlign.center,),
              SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent Purchases',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color.fromRGBO(14, 70, 50, 1),
                    ),
                  ),
                  GestureDetector(
                    onTap: _openAddTransactionDialog,
                    child: const Icon(
                      Icons.add_circle_outline,
                      size: 22,
                      color: Color(0xFF0e4632),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10),
              Expanded(
                child: transactions.isEmpty
                    ? Center(child: Text("No transactions yet"))
                    : GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 6,
                        mainAxisSpacing: 6,
                        childAspectRatio: 0.6,
                      ),
                      itemCount: transactions.length,
                      itemBuilder: (context, index) {
                        final transaction = transactions[index];
                        return Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          elevation: 4,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start, // Align text to left
                            children: [
                              Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
                                    child: Image.memory(
                                      base64Decode(transaction['image']),
                                      width: double.infinity,
                                      height: 80,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: GestureDetector(
                                      onTap: () => _deleteTransaction(index),
                                      child: Container(
                                        padding: EdgeInsets.all(3),
                                        decoration: BoxDecoration(
                                          color: Colors.black54,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.close,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Padding(
                                padding: const EdgeInsets.all(6.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start, 
                                  children: [
                                    Center(
                                      child: Text(
                                        transaction['product'],
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: Color(0xFF0e4632),
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      "Sold For: ${transaction['price']}",
                                      style: TextStyle(fontSize: 12, color: Colors.black),
                                    ),
                                    Text(
                                      "Date: ${transaction['date']}",
                                      style: TextStyle(fontSize: 12, color: Colors.black),
                                    ),
                                    Text(
                                      "Owner: ${transaction['owner']}",
                                      style: TextStyle(fontSize: 12, color: Color(0xFF0e4632)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    )
              ),
            ],
          ),
        ),
      ),
    );
  }
}
