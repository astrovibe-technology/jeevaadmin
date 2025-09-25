import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:interest_app/screens/user/ui/view%20user.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../components/bottomnavigation.dart';
import '../../../route/routes.dart';
import '../../../style/textstyle.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PaidUsers extends StatefulWidget {
  final String? username;
  final String? userid;
  final String? address;
  final String? mobile;
  final String? amountType;
  const PaidUsers(
      {super.key,
        this.username,
        this.userid,
        this.address,
        this.mobile,
        this.amountType});

  @override
  State<PaidUsers> createState() => _PaidUsersState();
}

class _PaidUsersState extends State<PaidUsers> {
  List<Map<String, dynamic>> paidUsers = [];
  List<Map<String, dynamic>> pendingUsers = [];
    @override
  void initState() {
    super.initState();
    fetchUserDetails();
  }

  Future<void> fetchUserDetails() async {
    final PaymentStatusCounter counter = PaymentStatusCounter();
    Map<String, Map<String, List<Map<String, dynamic>>>> result =
    await counter.getPaidAndPendingUserDetails();

    setState(() {
      paidUsersByAmountType = result['paidUsers']!;
    });
  }

  Map<String, List<Map<String, dynamic>>> paidUsersByAmountType = {};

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
          'PAID USERS',
          style: InterestTextStyle.headingSmall(color: Colors.white),
        ),
        centerTitle: true,
        toolbarHeight: 50,
        automaticallyImplyLeading: false,
        backgroundColor: Color.fromARGB(255, 18, 19, 83),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
                bottomRight: Radius.circular(30),
                bottomLeft: Radius.circular(30))),
      ),
      body: DefaultTabController(
        length: paidUsersByAmountType.keys.length,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(15),
              child: Container(
                decoration: BoxDecoration(
                    color:Color.fromARGB(255, 18, 19, 83),
                    borderRadius: BorderRadius.circular(10)
                ),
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
                  tabs: paidUsersByAmountType.keys
                      .map((amountType) => Tab(text: amountType))
                      .toList(),
                ),
              ),
            ),

            Expanded(
              child: TabBarView(
                children: paidUsersByAmountType.keys.map((amountType) {
                  List<Map<String, dynamic>> users = paidUsersByAmountType[amountType]!;

                  return Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Paid Users (${users.length})',
                          style: InterestTextStyle.headingMedium(color: Colors.black),
                        ),
                        SizedBox(height: 20,),
                        Expanded(
                          child: ListView.builder(
                            itemCount: users.length,
                            itemBuilder: (context, index) {
                              final user = users[index];
                              return SizedBox(
                                height: 80,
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
                                            leading: Icon(Icons.verified, color: Colors.green,size: 30,),
                                            title: Text(user['username'],style: InterestTextStyle.headingSmall(color: Colors.black),),
                                            subtitle: Text(user['mobile'],style: InterestTextStyle.titleLarge(color: Colors.black),),
                                            trailing:IconButton(onPressed: (){launch('tel:${user['mobile']}');}, icon: Icon(Icons.phone_in_talk,color: Colors.deepOrange,size: 30,)),
                                          ),

                                        ],
                                      ),
                                    ),

                                  ],
                                ),
                              );
                              return Card(
                                elevation: 5,
                                margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                                child: ListTile(
                                  leading: Icon(Icons.verified, color: Colors.green),
                                  title: Text(user['username']),
                                  subtitle: Text(user['mobile']),
                                  trailing: IconButton(
                                    onPressed: () {
                                      launch('tel:${user['mobile']}');
                                    },
                                    icon: Icon(Icons.phone_in_talk),
                                  ),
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

      for (var doc in monthlyPaymentSnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final userId = data['userId'] as String;
        final amountType = data['amountType'] as String;

        if (!paidUserIdsByAmountType.containsKey(amountType)) {
          paidUserIdsByAmountType[amountType] = {};
        }
        paidUserIdsByAmountType[amountType]!.add(userId);
      }

      Map<String, List<Map<String, dynamic>>> paidUsersByAmountType = {};
      Map<String, List<Map<String, dynamic>>> pendingUsersByAmountType = {};

      for (var doc in addUserSnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final userId = data['userId'] as String;

        paidUserIdsByAmountType.forEach((amountType, userIds) {
          if (!paidUsersByAmountType.containsKey(amountType)) {
            paidUsersByAmountType[amountType] = [];
            pendingUsersByAmountType[amountType] = [];
          }

          if (userIds.contains(userId)) {
            paidUsersByAmountType[amountType]!.add({
              'username': data['username'],
              'mobile': data['mobile'],
              'userId': userId,
            });
          } else {
            pendingUsersByAmountType[amountType]!.add({
              'username': data['username'],
              'mobile': data['mobile'],
              'userId': userId,
            });
          }
        });
      }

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
