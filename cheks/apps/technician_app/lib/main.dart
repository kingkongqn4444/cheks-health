import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cheks_ui/cheks_ui.dart';
import 'features/bookings/screens/technician_home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const ProviderScope(child: TechnicianApp()));
}

class TechnicianApp extends StatelessWidget {
  const TechnicianApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cheks Technician',
      theme: CheksTheme.light,
      debugShowCheckedModeBanner: false,
      home: const TechnicianHomeScreen(),
    );
  }
}
