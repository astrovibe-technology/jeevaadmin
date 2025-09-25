import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart'; // For formatting dates

import '../../../route/routes.dart';
import '../../../style/textstyle.dart';
import '../widget/dashboardcard.dart';

class PaidAmounts extends StatefulWidget {
  @override
  _PaidAmountsState createState() => _PaidAmountsState();
}

class _PaidAmountsState extends State<PaidAmounts> {
  Map<String, double> totalPaidAmountByType = {}; // Map to store sum by amountType
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchTotalPaidAmountsForCurrentMonth(); // Fetch data on screen load
  }

  /// Fetch and calculate total paid amounts for the current month grouped by amountType
  Future<void> fetchTotalPaidAmountsForCurrentMonth() async {
    try {
      // Get the start and end dates of the current month
      DateTime now = DateTime.now();
      DateTime startOfMonth = DateTime(now.year, now.month, 1);
      DateTime endOfMonth = DateTime(now.year, now.month + 1, 1).subtract(const Duration(seconds: 1));

      // Query Firestore for documents with timestamps within the current month
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('JF(MonthlyPayment)')
          .where('timestamp', isGreaterThanOrEqualTo: startOfMonth)
          .where('timestamp', isLessThanOrEqualTo: endOfMonth)
          .get();

      Map<String, double> totals = {};

      for (var doc in querySnapshot.docs) {
        String amountType = doc['amountType'];

        // Handle both String and numeric types for 'amount'
        double paidAmount;
        if (doc['amount'] is String) {
          paidAmount = double.tryParse(doc['amount']) ?? 0.0;
        } else {
          paidAmount = (doc['amount'] as num).toDouble();
        }

        // Add the paid amount to the corresponding amountType
        if (totals.containsKey(amountType)) {
          totals[amountType] = totals[amountType]! + paidAmount;
        } else {
          totals[amountType] = paidAmount;
        }
      }

      setState(() {
        totalPaidAmountByType = totals;
        isLoading = false;
      });
    } catch (e) {
      print('Error fetching data: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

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
          'PAID AMOUNTS',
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
      body: RefreshIndicator(
        onRefresh: ()async{
          fetchTotalPaidAmountsForCurrentMonth();
        },
        child: isLoading
            ? Center(child: CircularProgressIndicator())
            : ListView.builder(
          itemCount: totalPaidAmountByType.length,
          itemBuilder: (context, index) {
            String amountType = totalPaidAmountByType.keys.elementAt(index);
            double totalAmount = totalPaidAmountByType[amountType]!;
            return Column(
              children: [
                SizedBox(height: 20),
                GestureDetector(
                  onTap: () {},
                  child: DashboardCard1(
                    icon: Icons.account_balance_wallet_outlined,
                    title: 'Paid Amount - $amountType',
                    count: '₹ ${totalAmount.toStringAsFixed(2)}',
                  ),
                ),
                SizedBox(height: 10),
              ],
            );
          },
        ),
      ),
    );
  }
}
