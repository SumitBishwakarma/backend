import 'package:flutter/material.dart';
import 'package:velox/theme/theme.dart';
import 'package:velox/screens/home_screen.dart';
// import 'firebase_options.dart'; // TODO: Generate this

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // await Firebase.initializeApp(
  //   options: DefaultFirebaseOptions.currentPlatform,
  // );
  // Skipping Firebase init for now until we have the options file generated or manually added.
  // The user provided config in PRD, I should probably use that if I can't run flutterfire configure.
  // But for now let's just run the UI.

  runApp(const VeloxApp());
}

class VeloxApp extends StatelessWidget {
  const VeloxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Velox',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const HomeScreen(),
    );
  }
}
