import 'package:flutter/material.dart';
import 'login_page.dart';
import 'home_page.dart';
import 'session_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Reset session untuk testing (optional)
  // await SessionService().logout();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campus Portal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),

      // FIX: Selalu mulai dari Login Page dulu
      home: LoginPage(),

      /*
      // Nanti setelah testing, bisa pakai ini:
      home: FutureBuilder<bool>(
        future: SessionService().isLoggedIn(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return snapshot.data == true ? HomePage() : LoginPage();
        },
      ),
      */
    );
  }
}