import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "your-api-key",
        appId: "your-app-id",
        messagingSenderId: "your-sender-id",
        projectId: "your-project-id",
        // Only include these if you're using them:
        // authDomain: "your-project.firebaseapp.com",
        // storageBucket: "your-project.appspot.com",
        // measurementId: "G-XXXXXXXXXX",
      ),
    );
    runApp(BiometricAttendanceApp());
  } catch (e) {
    // Fallback if Firebase fails
    print("Firebase initialization failed: $e");
    runApp(const MaterialApp(
      home: Scaffold(
        body: Center(
          child: Text('Firebase initialization failed. Please check configuration.'),
        ),
      ),
    ));
  }
}

class BiometricAttendanceApp extends StatelessWidget {
  const BiometricAttendanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Biometric Attendance System',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        useMaterial3: true,
      ),
      home: LoginPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}