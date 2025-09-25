import 'dart:async';
import 'package:flutter/material.dart';
import 'package:interest_app/route/routes.dart';
import 'package:interest_app/screens/authentication/ui/loginpage.dart';
import 'package:interest_app/style/textstyle.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3),
            () => Navigator.pushNamed(context,InterestRoutes.login));
  }


  // Future<void> _checkIfLoggedIn() async {
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   bool? isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
  //
  //   if (isLoggedIn) {
  //     // If user is already logged in, navigate to Dashboard
  //     Navigator.pushNamedAndRemoveUntil(
  //       context,
  //       HariRoutes.dashboard,  // Your target route
  //           (Route<dynamic> route) => false,  // This removes all previous routes from the stack
  //     );
  //
  //   }
  //   else{
  //     Navigator.pushNamed(context, HariRoutes.loginpage);
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 18, 19, 83),
      body: Stack(
        children: [
          // Container(
          //   decoration: BoxDecoration(
          //     gradient: LinearGradient(
          //       begin: Alignment.topLeft,
          //       end: Alignment.bottomRight,
          //       colors: [
          //         Colors.yellow.shade100,
          //         Colors.orange.shade50,
          //         Colors.yellow.shade50,
          //         Colors.orange.shade100,
          //       ],
          //     ),
          //   ),
          // ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 250,
                    height: 250,
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/logo1.jpeg',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 30,
              ),
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.center,
              //   children: [
              //     Text(
              //       'Welcome to',
              //       style:
              //       InterestTextStyle.splashheading(color: Colors.orange),
              //     )
              //   ],
              // ),
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.center,
              //   children: [
              //     Text(
              //       'Jeeva Finance',
              //       style:
              //       InterestTextStyle.splashheading(color: Colors.orange),
              //     )
              //   ],
              // ),
            ],
          )
        ],
      ),
    );
  }
}
