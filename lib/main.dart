import 'package:flutter/material.dart';

import 'screens/login_screen.dart';
import 'services/data_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DataStore.instance.init();
  runApp(const DoctorsVitalsApp());
}

class DoctorsVitalsApp extends StatelessWidget {
  const DoctorsVitalsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Doctors Vitals',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}
