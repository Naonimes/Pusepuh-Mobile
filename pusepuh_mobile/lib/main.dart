// lib/main.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'presentation/controllers/auth_controller.dart';
import 'presentation/views/home_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Get.put(AuthController(), permanent: true);
  runApp(const PusepuhApp());
}

class PusepuhApp extends StatelessWidget {
  const PusepuhApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'pusepuh',
      theme: ThemeData(
        fontFamily: 'Poppins',
        primaryColor: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: HomePage(),
    );
  }
}