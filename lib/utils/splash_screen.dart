
import 'package:flutter/material.dart';
import 'package:infokos/utils/login_role.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../views/pemilik/main_pemilik_screen.dart';
import '../views/pencari/main_pencari_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    mulaiSplashScreen();
  }

 mulaiSplashScreen() async {
    var duration = const Duration(seconds: 2);

    SharedPreferences prefs = await SharedPreferences.getInstance();

    // Check if the user is already logged in


    // If the user is not logged in, navigate to the LoginScreen
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) {
        return const LoginRoleScreen();
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Container(
            child: Stack(
          children: [
            Positioned(
                left: 0,
                right: 0,
                top: 0,
                bottom: 70,
                child: SizedBox(
                    height: 110,
                    width: 110,
                    child: Image.asset("assets/images/logo.png"))),
            Positioned(
                left: 0,
                right: 0,
                top: 95,
                bottom: 0,
                child: SizedBox(
                    height: 110,
                    width: 110,
                    child: Image.asset("assets/images/infokos.png"))),
          ],
        )),
      ),
    );
  }
}
