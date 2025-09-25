import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:interest_app/route/routes.dart';
import 'package:interest_app/style/textstyle.dart';
import 'package:pinput/pinput.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final pinController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 20),
          child:
          Column(
            children: [
              const SizedBox(height: 50,),
              Container(
                height: 260,
                width: 390,
                decoration: const BoxDecoration(
                    image: DecorationImage(
                        image: AssetImage(
                          'assets/images/bglogo1.png',
                        ))
                ),
              ),
              const SizedBox(height: 20),
               Text(
                'Enter Your Pin',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.bold,
                  fontSize: 20.sp,
                  color:Color.fromARGB(255, 18, 19, 83),
                ),
              ),
              const SizedBox(
                height: 30,
              ),

              Pinput(
                controller: pinController,
                keyboardType: TextInputType.number,
                length: 4,
                showCursor: true,
                defaultPinTheme: PinTheme(
                  width: 55,
                  height: 55,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color:const Color.fromARGB(255, 18, 19, 83),
                    ),
                  ),
                  textStyle: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 25,
                    fontWeight: FontWeight.w600,
                    color:Color.fromARGB(255, 18, 19, 83),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.length != 4) {
                    return 'Enter your four digit pin';
                  }
                  return null;
                },
                onCompleted: (value) {
                  setState(() {});
                },
              ),

              const SizedBox(
                height: 50.0,
              ),
              SizedBox(
                  height: 50,
                  width: 300,
                  child: ElevatedButton(
                    onPressed: () {
                      if (pinController.text == '1317') {
                        ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(duration:Duration(seconds: 1),content: Text('Login Successfully',style: InterestTextStyle.titleLarge(color: Colors.white),),backgroundColor: Colors.green,));
                        Navigator.pushReplacementNamed(
                            context, InterestRoutes.dashboard);
                      } else if (pinController.text == ''){
                        ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Enter Your Pin',style: InterestTextStyle.titleLarge(color: Colors.white),),backgroundColor: Colors.red,));
                      }
                      else {
                        ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Invalid Pin',style: InterestTextStyle.titleLarge(color: Colors.white),),backgroundColor: Colors.red,));
                      }
                    },
                    child: Text(
                      'Login',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 20),
                    ),
                    style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        backgroundColor: Color.fromARGB(255, 18, 19, 83),
                        foregroundColor: Colors.white),
                  ))
            ],
          ),
        ),
      ),
    );
  }
}

