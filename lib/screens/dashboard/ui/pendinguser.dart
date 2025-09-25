import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../route/routes.dart';
import '../../../style/textstyle.dart';


class PendingUsers extends StatefulWidget {
  final String? username;
  final String? userid;
  final String? address;
  final String? mobile;
  final String? amountType;
  const PendingUsers(
      {super.key,
        this.username,
        this.userid,
        this.address,
        this.mobile,
        this.amountType});

  @override
  State<PendingUsers> createState() => _PendingUsersState();
}

class _PendingUsersState extends State<PendingUsers> {

  List<Map<String, dynamic>> pendingUsers = [];
  Map<String, Map<String, List<Map<String, dynamic>>>> result = {};

  @override
  void initState() {
    super.initState();
    fetchUserDetails();
  }

  Future<void> fetchUserDetails() async {
    final PaymentStatusCounter counter = PaymentStatusCounter();

    // Safely get the result from the counter
    Map<String, Map<String, List<Map<String, dynamic>>>>? result =
    await counter.getPaidAndPendingUserDetails();

    if (result != null) {
      // Null-safe access to the keys of the result map
      pendingUsersByAmountType = result['pendingUsers'] ?? {}; // Default to an empty map if null
    } else {

      pendingUsersByAmountType = {};
    }

    setState(() {});
  }




  Map<String, List<Map<String, dynamic>>> pendingUsersByAmountType = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leadingWidth: 80,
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
          'PENDING USERS',
          style: InterestTextStyle.headingMedium(color: Colors.white),
        ),
        centerTitle: true,
        toolbarHeight: 50,
        automaticallyImplyLeading: false,
        backgroundColor:Color.fromARGB(255, 18, 19, 83),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
                bottomRight: Radius.circular(30),
                bottomLeft: Radius.circular(30))),
      ),
      body: DefaultTabController(
        length: pendingUsersByAmountType.keys.length,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(15),
              child: Container(
                decoration: BoxDecoration(color:Color.fromARGB(255, 18, 19, 83),
                  borderRadius: BorderRadius.circular(10),),
                child: TabBar(
                  tabAlignment: TabAlignment.start,
                  dividerColor: Colors.white,
                  labelStyle: InterestTextStyle.headingMedium(color: Colors.white),
                  unselectedLabelStyle:
                  InterestTextStyle.headingMedium(color: Colors.black),
                  indicatorPadding: EdgeInsets.symmetric(horizontal: 10,vertical: 10),
                  labelColor: Color.fromARGB(255, 18, 19, 83),
                  indicatorWeight: 0,
                  indicator: BoxDecoration(
                    color: Colors.white, // Background color for the selected tab
                    borderRadius: BorderRadius.circular(10), // Rounded corners for the indicator
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  unselectedLabelColor: Colors.white,
                  indicatorColor: Colors.orange,
                  isScrollable: true,
                  tabs: pendingUsersByAmountType.keys
                      .map((amountType) => Tab(text: amountType))
                      .toList(),
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                children: pendingUsersByAmountType.keys.map((amountType) {
                  List<Map<String, dynamic>> paidUsers =
                  pendingUsersByAmountType[amountType]!;
                  List<Map<String, dynamic>> pendingUsers =
                  pendingUsersByAmountType[amountType]!;

                  return Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pending Users (${pendingUsers.length})',
                          style: InterestTextStyle.headingMedium(color: Colors.black),
                        ),
                        SizedBox(height: 20),
                        Expanded(
                          child: ListView.builder(
                            itemCount: pendingUsers.length,
                            itemBuilder: (context, index) {
                              final user = pendingUsers[index];
                              return SizedBox(
                                height: 90,
                                child: Column(
                                  children: [
                                    Container(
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
                                            Colors.blue.shade100,
                                          ],
                                        ),
                                      ),
                                      child: Column(
                                        children: [

                                          ListTile(
                                            leading: Icon(Icons.pending_actions_sharp, color: Colors.red, size: 30),
                                            title: Text(user['username'],
                                                style: InterestTextStyle.headingSmall(color: Colors.black)),
                                            subtitle: Text(user['mobile'],
                                                style: InterestTextStyle.titleLarge(color: Colors.black)),
                                            trailing: IconButton(
                                                onPressed: () {
                                                  launch('tel:${user['mobile']}');
                                                },
                                                icon: Icon(Icons.phone_in_talk, color: Colors.deepOrange, size: 30)),
                                          ),

                                        ],
                                      ),
                                    ),

                                  ],
                                ),
                              );
                            },
                          ),
                        ),

                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}



class PaymentStatusCounter {
  Future<Map<String, Map<String, List<Map<String, dynamic>>>>> getPaidAndPendingUserDetails() async {
    try {
      final FirebaseFirestore firestore = FirebaseFirestore.instance;
      final currentMonth = DateTime.now().month;
      final currentYear = DateTime.now().year;

      // Fetch all users from the AddUser collection
      QuerySnapshot addUserSnapshot = await firestore.collection('JF(AddUser)').get();

      // Fetch all payments for the current month from the JF(MonthlyPayment) collection
      QuerySnapshot monthlyPaymentSnapshot = await firestore
          .collection('JF(MonthlyPayment)')
          .where('timestamp', isGreaterThanOrEqualTo: DateTime(currentYear, currentMonth, 1))
          .where('timestamp', isLessThan: DateTime(currentYear, currentMonth + 1, 1))
          .get();

      // Create a map of userId to payment status (Paid or not), grouped by amountType
      Map<String, Set<String>> paidUserIdsByAmountType = {};

      // Iterate over the MonthlyPayment collection to find which users have paid
      for (var doc in monthlyPaymentSnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final userId = data['userId'] as String;
        final amountType = data['amountType'] as String;

        if (!paidUserIdsByAmountType.containsKey(amountType)) {
          paidUserIdsByAmountType[amountType] = {};
        }
        paidUserIdsByAmountType[amountType]!.add(userId);
      }

      // Initialize maps to store users grouped by amountType
      Map<String, List<Map<String, dynamic>>> paidUsersByAmountType = {};
      Map<String, List<Map<String, dynamic>>> pendingUsersByAmountType = {};

      // Iterate over the AddUser collection to separate paid and pending users
      for (var doc in addUserSnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final userId = data['userId'] as String;
        final amountType = data['amountType'] as String;

        // Initialize the lists if they are not already initialized
        if (!paidUsersByAmountType.containsKey(amountType)) {
          paidUsersByAmountType[amountType] = [];
          pendingUsersByAmountType[amountType] = [];
        }

        // Check if the user has paid (based on userId in the MonthlyPayment collection)
        if (paidUserIdsByAmountType[amountType]?.contains(userId) ?? false) {
          paidUsersByAmountType.putIfAbsent(amountType, () => []).add({
            'username': data['username'],
            'mobile': data['mobile'],
            'userId': userId,
          });
        } else {
          pendingUsersByAmountType.putIfAbsent(amountType, () => []).add({
            'username': data['username'],
            'mobile': data['mobile'],
            'userId': userId,
          });
        }

      }

      // Return the result containing both paid and pending users, grouped by amountType
      return {
        'paidUsers': paidUsersByAmountType,
        'pendingUsers': pendingUsersByAmountType,
      };
    } catch (e) {
      print('Error fetching user details: $e');
      return {
        'paidUsers': {},
        'pendingUsers': {},
      };
    }
  }
}
