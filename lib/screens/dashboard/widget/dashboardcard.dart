import 'package:flutter/material.dart';
import 'package:interest_app/style/textstyle.dart';

class DashboardCard1 extends StatelessWidget {
  final IconData icon;
  final String title;
  final dynamic count;
  const DashboardCard1(
      {super.key,
      required this.icon,
      required this.title,
      required this.count});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 8,
                offset: Offset(2, 4),
              ),
            ],
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                Colors.blue.shade50,
                Colors.white,
                Colors.blue.shade50,
                Colors.white,
              ],
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Icon(
                icon,
                size: 30,
                color: Color.fromARGB(255, 18, 19, 83),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${title}',
                    style:
                        InterestTextStyle.headingLarge(color: Colors.black),
                  ),
                  SizedBox(height: 5,),
                  Text(
                    '${count}',
                    style: InterestTextStyle.heading(color: Colors.black),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DashboardCard2 extends StatelessWidget {
  final IconData icon;
  final String title;
  final dynamic count;
  const DashboardCard2(
      {super.key,
        required this.icon,
        required this.title,
        required this.count});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 8,
                offset: Offset(2, 4),
              ),
            ],
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.yellow.shade100,
                Colors.orange.shade50,
                Colors.yellow.shade50,
                Colors.orange.shade100,
              ],
            ),

          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${title}',
                    style:
                    InterestTextStyle.headingLarge(color: Colors.black),
                  ),
                  Text(
                    '${count}',
                    style: InterestTextStyle.heading(color: Colors.black),
                  ),
                ],
              ),
              Icon(
                icon,
                size: 70,
                color: Color.fromARGB(255, 253, 154, 2),
              ),

            ],
          ),
        ),
      ),
    );
  }
}

class DashboardCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final dynamic count;
  final Color color;
  final double width;
  final double height;
  const DashboardCard(
      {super.key,
        required this.icon,
        required this.title,
        required this.count, required this.color, required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Container(
        width: width,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 8,
                offset: Offset(2, 4),
              ),
            ],
            color: color
          // gradient: LinearGradient(
          //   begin: Alignment.topLeft,
          //   end: Alignment.bottomRight,
          //   colors: [
          //     Colors.yellow.shade100,
          //     Colors.orange.shade50,
          //     Colors.yellow.shade50,
          //     Colors.orange.shade100,
          //   ],
          // ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [

            Padding(
              padding: const EdgeInsets.only(left: 20),
              child: Row(
                children: [
                  Text(
                    '${count}',
                    style: InterestTextStyle.heading(color: Colors.black),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 20),
              child: Row(
                children: [
                  Text(
                    '${title}',
                    style: InterestTextStyle.headingMedium(color: Colors.black),
                  ),
                ],
              ),
            ),
            SizedBox(height: 10,),
            Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(
                    icon,
                    size: 35,
                    color: Color.fromARGB(255, 253, 154, 2),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CustomCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final dynamic count;
  final Color color;
  final double width;
  final double height;
  const CustomCard(
      {super.key,
        required this.icon,
        required this.title,
        required this.count, required this.color, required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return  SizedBox(
      height: 150,
      width: 180,
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 10,
        color: color,
        child: Column(
          children: [
          SizedBox(height: 10,),
        Padding(
          padding: const EdgeInsets.only(right: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CircleAvatar(
                backgroundColor: Colors.white54,
                child: Icon(icon,color: Colors.white,),
              )
            ],
          ),
        ),
            SizedBox(height: 10,),
            Padding(
              padding: const EdgeInsets.only(left: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text('${title}',style: InterestTextStyle.splashheading(color: Colors.white),)
                ],
              ),
            ),
            SizedBox(height: 10,),
            Padding(
              padding: const EdgeInsets.only(left: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text('${count}',style: InterestTextStyle.splashheading(color: Colors.white),)
                ],
              ),
            ),

          ],
        ),
      ),
    );
  }
}

