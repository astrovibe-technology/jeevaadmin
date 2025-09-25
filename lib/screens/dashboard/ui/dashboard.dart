import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:interest_app/route/routes.dart';
import 'package:interest_app/screens/dashboard/ui/paiduser.dart';
import 'package:interest_app/screens/dashboard/ui/pendinguser.dart';
import 'package:interest_app/screens/dashboard/ui/paidamounts.dart';
import 'package:interest_app/screens/dashboard/ui/usercounts.dart';
import 'package:interest_app/style/textstyle.dart';
import '../../../components/bottomnavigation.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  int userCount = 0;
  double totalAmount = 0;
  int paidUserCount = 0;
  int pendingUserCount = 0;

  int current_index = 0;

  void OnTapped(int index) {
    setState(() {
      current_index = index;
    });

    switch (index) {
      case 0:
        Navigator.pushNamed(context, InterestRoutes.dashboard);
        break;
      case 1:
        Navigator.pushNamed(context, InterestRoutes.listuser);
        break;
      case 2:
        Navigator.pushNamed(context, InterestRoutes.amounttype);
        break;
      case 3:
        Navigator.pushNamed(context, InterestRoutes.allocatemoney);
        break;
    }
  }

  @override
  void initState() {
    super.initState();
    _getUserCount();
    fetchUserCounts();
  }

  Future<void> _getUserCount() async {
    final QuerySnapshot result =
    await _firestore.collection('JF(AddUser)').get();
    setState(() {
      userCount = result.docs.length;
    });
  }

  Future<double> calculateTotalAmountForCurrentMonth() async {
    try {
      DateTime now = DateTime.now();
      DateTime firstDayOfMonth = DateTime(now.year, now.month, 1);
      DateTime lastDayOfMonth = DateTime(now.year, now.month + 1, 1);

      QuerySnapshot snapshot = await _firestore
          .collection('JF(MonthlyPayment)')
          .where('timestamp',
          isGreaterThanOrEqualTo: Timestamp.fromDate(firstDayOfMonth))
          .where('timestamp',
          isLessThanOrEqualTo: Timestamp.fromDate(lastDayOfMonth))
          .get();

      double total = 0.0;

      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        double amount = double.tryParse(data['amount'].toString()) ?? 0.0;
        total += amount;
      }

      return total;
    } catch (e) {
      debugPrint('Error calculating amount: $e');
      return 0.0;
    }
  }

  Future<void> fetchUserCounts() async {
    final counter = PaymentStatusCounter();
    Map<String, int> result = await counter.countPaidAndPendingUsers();
    setState(() {
      paidUserCount = result['paidUsers']!;
      pendingUserCount = result['pendingUsers']!;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        toolbarHeight: 60,
        automaticallyImplyLeading: false,
        backgroundColor: const Color.fromARGB(255, 18, 19, 83),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomRight: Radius.circular(30),
            bottomLeft: Radius.circular(30),
          ),
        ),
        leading: Builder(
          builder: (context) {
            return IconButton(
              onPressed: () => Scaffold.of(context).openDrawer(),
              icon: const Icon(Icons.sort),
            );
          },
        ),
        title: Text(
          "Jeeva Finance",
          style: InterestTextStyle.heading(color: Colors.white),
        ),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration:
              const BoxDecoration(color: Color.fromARGB(255, 18, 19, 83)),
              child: Center(
                child: CircleAvatar(
                  radius: 40,
                  backgroundImage: AssetImage('assets/images/logo1.png'),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home, color: Color.fromARGB(255, 18, 19, 83)),
              title: const Text('Monthly Report'),
              onTap: () => Navigator.pushNamed(context, InterestRoutes.report),
            ),
            ListTile(
              leading: const Icon(Icons.pending, color: Color.fromARGB(255, 18, 19, 83)),
              title: const Text(' Pending Report'),
              onTap: () => Navigator.pushNamed(context, InterestRoutes.monthlist),
            ),
            ListTile(
              leading: const Icon(Icons.settings, color: Color.fromARGB(255, 18, 19, 83)),
              title: const Text('Profile'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Color.fromARGB(255, 18, 19, 83)),
              title: const Text('Logout'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: DashboardCard(
                      icon: Icons.people,
                      title: 'Total Users',
                      value: '$userCount',
                      color: const Color.fromARGB(255, 18, 19, 83),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FutureBuilder<double>(
                      future: calculateTotalAmountForCurrentMonth(),
                      builder: (context, snapshot) {
                        double total = snapshot.data ?? 0.0;
                        return DashboardCard(
                          icon: Icons.attach_money,
                          title: 'Paid Amount',
                          value: "₹ ${total.toStringAsFixed(2)}",
                          color: const Color.fromARGB(255, 18, 19, 83),
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () =>
                          Navigator.push(context, MaterialPageRoute(builder: (_) => PaidUsers())),
                      child: DashboardCard(
                        icon: Icons.check_circle,
                        title: 'Paid Users',
                        value: '$paidUserCount',
                        color: Colors.green,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () =>
                          Navigator.push(context, MaterialPageRoute(builder: (_) => PendingUsers())),
                      child: DashboardCard(
                        icon: Icons.warning,
                        title: 'Pending Users',
                        value: '$pendingUserCount',
                        color: Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: current_index,
        onTap: OnTapped,
        backgroundColor: const Color.fromARGB(255, 18, 19, 83),
        selectedItemColor: Colors.orange,
        unselectedItemColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.person_add), label: 'Add User'),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance), label: 'Amount Type'),
          BottomNavigationBarItem(icon: Icon(Icons.save), label: 'Allocate'),
        ],
      ),
    );
  }
}

class DashboardCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const DashboardCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: color,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(color: Colors.white)),
            const SizedBox(height: 5),
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class PaymentStatusCounter {
  Future<Map<String, int>> countPaidAndPendingUsers() async {
    try {
      final firestore = FirebaseFirestore.instance;
      final now = DateTime.now();

      final addUserSnapshot = await firestore.collection('JF(AddUser)').get();
      final paymentSnapshot = await firestore
          .collection('JF(MonthlyPayment)')
          .where('timestamp',
          isGreaterThanOrEqualTo: DateTime(now.year, now.month, 1))
          .where('timestamp',
          isLessThan: DateTime(now.year, now.month + 1, 1))
          .get();

      Set<String> paidIds = paymentSnapshot.docs
          .map((e) => (e.data() as Map<String, dynamic>)['userId'] as String)
          .toSet();

      Set<String> totalIds = addUserSnapshot.docs
          .map((e) => (e.data() as Map<String, dynamic>)['userId'] as String)
          .toSet();

      return {
        'paidUsers': paidIds.length,
        'pendingUsers': totalIds.difference(paidIds).length,
      };
    } catch (e) {
      debugPrint("Error: $e");
      return {'paidUsers': 0, 'pendingUsers': 0};
    }
  }
}
