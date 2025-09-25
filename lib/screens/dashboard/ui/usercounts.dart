import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:interest_app/route/routes.dart';
import 'package:interest_app/screens/dashboard/ui/paiduser.dart';
import 'package:interest_app/screens/dashboard/ui/pendinguser.dart';
import 'package:interest_app/screens/dashboard/widget/dashboardcard.dart';
import 'package:interest_app/screens/user/ui/list%20user.dart';
import 'package:interest_app/style/textstyle.dart';
import '../../../components/bottomnavigation.dart';

class overalldash extends StatefulWidget {
  const overalldash({super.key});

  @override
  State<overalldash> createState() => _overalldashState();
}

class _overalldashState extends State<overalldash> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  int userCount = 0;
  double totalAmount = 0;
  int paidUserCount = 0;
  int pendingUserCount = 0;
  FirebaseService firebaseService = FirebaseService();
  final CollectionReference paymentsCollection =
  FirebaseFirestore.instance.collection('JF(MonthlyPayment)');


  @override
  void initState() {
    super.initState();
    _getUserCount();
    fetchUserCounts();
    fetchUserCountBasedOnAmountType().then((counts) {
      setState(() {
        amountTypeCounts = counts;
      });
    });
  }
  Map<String, int> amountTypeCounts = {};


  Future<void> _getUserCount() async {
    final QuerySnapshot result = await _firestore.collection('JF(AddUser)').get();
    final List<DocumentSnapshot> documents = result.docs;
    setState(() {
      userCount = documents.length;
    });
  }
  Future<Map<String, int>> fetchUserCountBasedOnAmountType() async {
    try {
      // Reference to the 'JF(AmountType)' collection
      final CollectionReference amountTypeCollection =
      FirebaseFirestore.instance.collection('JF(AddUser)');

      // Fetch all documents from the collection
      QuerySnapshot snapshot = await amountTypeCollection.get();

      // Initialize a map to store the count of users for each amount type
      Map<String, int> userCountByAmountType = {};

      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

        String amountType = data['amountType'] ?? 'Unknown';

        // Update the count for the current amountType
        if (userCountByAmountType.containsKey(amountType)) {
          userCountByAmountType[amountType] = userCountByAmountType[amountType]! + 1;
        } else {
          userCountByAmountType[amountType] = 1;
        }
      }

      return userCountByAmountType;
    } catch (e) {
      print('Error fetching user count based on amount type: $e');
      return {};
    }
  }


  Future<double> calculateTotalAmountForCurrentMonth() async {
    // Get the current date
    DateTime now = DateTime.now();
    // Get the first and last day of the current month
    DateTime firstDayOfMonth = DateTime(now.year, now.month, 1);
    DateTime lastDayOfMonth = DateTime(now.year, now.month + 1, 0);

    // Fetch payments within the current month
    QuerySnapshot snapshot = await paymentsCollection
        .where('timestamp', isGreaterThanOrEqualTo: firstDayOfMonth)
        .where('timestamp', isLessThanOrEqualTo: lastDayOfMonth)
        .get();

    double totalAmount = 0.0;
    double paidUserCount = 0;
    double pendingUserCount = 0;
    for (var document in snapshot.docs) {
      Map<String, dynamic> data = document.data() as Map<String, dynamic>;
      double amount = double.tryParse(data['amount'].toString()) ?? 0.0;
      totalAmount += amount;
    }

    return totalAmount;
  }

  Future<void> fetchUserCounts() async {
    final PaymentStatusCounter counter = PaymentStatusCounter();
    Map<String, int> result = await counter.countPaidAndPendingUsers();

    setState(() {
      paidUserCount = result['paidUsers']!;
      pendingUserCount = result['pendingUsers']!;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pushNamed(context, InterestRoutes.dashboard);
          },
          icon: Icon(
            Icons.arrow_back_ios,
            color: Colors.white,
          ),
        ),
        title: Text(
          'USER COUNTS',
          style: InterestTextStyle.headingLarge(color: Colors.white),
        ),
        centerTitle: true,
        toolbarHeight: 50,
        automaticallyImplyLeading: false,
        backgroundColor: Color.fromARGB(255, 18, 19, 83),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomRight: Radius.circular(30),
            bottomLeft: Radius.circular(30),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 20),
            // Display user counts for each amountType dynamically
            ...amountTypeCounts.entries.map((entry) {
              return Column(
                children: [
                  GestureDetector(
                    onTap: () {},
                    child: DashboardCard1(
                      icon: Icons.account_balance_wallet,
                      title: 'Users with ${entry.key}',
                      count: entry.value,
                    ),
                  ),
                  SizedBox(height: 20),
                ],
              );
            }).toList(),
          ],
        ),
      ),

    );
  }

}

class FirebaseService {
  final CollectionReference users =
  FirebaseFirestore.instance.collection('JF(AddUser)');

  // ... (your existing code)

  Future<double> getTotalAmount() async {
    QuerySnapshot<Object?> snapshot =
    await users.get(); // Fetch all documents from the collection

    double totalAmount = 0;

    snapshot.docs.forEach((doc) {
      // Calculate total amount by summing up all amounts in documents
      totalAmount += doc['amount'];
    });

    return totalAmount;
  }

  Future<double> getBalaceAmount() async {
    QuerySnapshot<Object?> snapshot =
    await users.get(); // Fetch all documents from the collection

    double balanceAmount = 0;

    snapshot.docs.forEach((doc) {
      // Calculate total amount by summing up all amounts in documents
      balanceAmount += doc['balance_amount'];
    });

    return balanceAmount;
  }

  Future<double> getPaidAmount() async {
    QuerySnapshot<Object?> snapshot =
    await users.get(); // Fetch all documents from the collection

    double paidAmount = 0;

    snapshot.docs.forEach((doc) {
      // Calculate total amount by summing up all amounts in documents
      paidAmount += doc['payed_amount'];
    });

    return paidAmount;
  }
}



class PaymentStatusCounter {
  Future<Map<String, int>> countPaidAndPendingUsers() async {
    try {
      final FirebaseFirestore firestore = FirebaseFirestore.instance;
      final currentMonth = DateTime.now().month;
      final currentYear = DateTime.now().year;

      // Fetch all users from the AddUser collection
      QuerySnapshot addUserSnapshot = await firestore.collection('JF(AddUser)').get();

      // Fetch all payments for the current month from the MonthlyPayment collection
      QuerySnapshot monthlyPaymentSnapshot = await firestore
          .collection('JF(MonthlyPayment)')
          .where('timestamp', isGreaterThanOrEqualTo: DateTime(currentYear, currentMonth, 1))
          .where('timestamp', isLessThan: DateTime(currentYear, currentMonth + 1, 1))
          .get();

      // Create a set of userIds who have made payments
      Set<String> paidUserIds = monthlyPaymentSnapshot.docs
          .map((doc) => (doc.data() as Map<String, dynamic>)['userId'] as String)
          .toSet();

      // Create a set of all userIds from the AddUser collection
      Set<String> totalUserIds = addUserSnapshot.docs
          .map((doc) => (doc.data() as Map<String, dynamic>)['userId'] as String)
          .toSet();

      // Calculate pending users (users in AddUser but not in MonthlyPayment)
      Set<String> pendingUserIds = totalUserIds.difference(paidUserIds);

      // Return the counts
      return {
        'paidUsers': paidUserIds.length,
        'pendingUsers': pendingUserIds.length,
      };
    } catch (e) {
      print('Error counting users: $e');
      return {'paidUsers': 0, 'pendingUsers': 0};
    }
  }
}

