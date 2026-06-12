import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'pages/form.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id', null);
  runApp(const LapanganApp());
}

class LapanganApp extends StatelessWidget {
  const LapanganApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pelaporan Lapangan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1A1A2E)),
        scaffoldBackgroundColor: const Color(0xFFF0ECE6),
      ),
      home: const FormPage(),
    );
  }
}