import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:flutter/services.dart';

class UserGuidePdfPage extends StatefulWidget {
  const UserGuidePdfPage({super.key});

  @override
  State<UserGuidePdfPage> createState() => _UserGuidePdfPageState();
}

class _UserGuidePdfPageState extends State<UserGuidePdfPage> {
  String? localPath;

  @override
  void initState() {
    super.initState();
    loadPdfFromAssets();
  }

  Future<void> loadPdfFromAssets() async {
    final byteData = await rootBundle.load('assets/user_guide.pdf'); 
    final file = File('${(await getTemporaryDirectory()).path}/user_guide.pdf');
    await file.writeAsBytes(byteData.buffer.asUint8List(), flush: true);
    setState(() {
      localPath = file.path;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("User Guide", style: TextStyle(color: Color.fromRGBO(14, 70, 50, 1)),), backgroundColor: const Color.fromARGB(255, 255, 255, 255),),
      body: localPath == null
          ? const Center(child: CircularProgressIndicator())
          : PDFView(filePath: localPath!),
    );
  }
}