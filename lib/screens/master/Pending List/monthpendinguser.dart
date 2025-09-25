import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../route/routes.dart';
import '../../../style/textstyle.dart';



class MonthPendingUsers extends StatefulWidget {
  final String selectedMonth;
  final String selectedYear;// Month passed as a string (e.g., "Jan", "Feb")
  const MonthPendingUsers({super.key, required this.selectedMonth, required this.selectedYear});

  @override
  State<MonthPendingUsers> createState() => _MonthPendingUsersState();
}
class _MonthPendingUsersState extends State<MonthPendingUsers> {
  late int selectedMonth;
  late int selectedYear;
  // int selectedYear = DateTime.now().year;
  String? selectedAmountType;
  List<String> amountTypes = [];
  final List<String> monthNames = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
  final MonthlyReportService _reportService = MonthlyReportService();

  @override
  void initState() {
    super.initState();
    selectedMonth = int.tryParse(widget.selectedMonth) ?? DateTime.now().month;
    selectedYear = int.tryParse(widget.selectedYear) ?? DateTime.now().year;

    _loadAmountTypes();
  }

  Future<void> _loadAmountTypes() async {
    final snapshot = await FirebaseFirestore.instance.collection('JF(AmountType)').get();
    setState(() {
      amountTypes = snapshot.docs.map((doc) => doc['amount'] as String).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leadingWidth: 80,
        leading: IconButton(
          onPressed: () {
            Navigator.pushNamed(context, InterestRoutes.monthlist);
          },
          icon: Icon(
            Icons.arrow_back_ios,
            color: Colors.white,
          ),
        ),
        title: Text('Month Pending Users', style: InterestTextStyle.headingLarge(color: Colors.white)),
        centerTitle: true,
        backgroundColor: Color.fromARGB(255, 18, 19, 83),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: 20),
          Text('Selected Month & Year: ${monthNames[selectedMonth - 1]} , $selectedYear', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          if (amountTypes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey, width: 2),
                ),
                child: DropdownButton<String>(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  value: selectedAmountType,
                  hint: Text("Select Amount Type"),
                  isExpanded: true,
                  onChanged: (newValue) {
                    setState(() {
                      selectedAmountType = newValue;
                    });
                  },
                  items: amountTypes.map((String value) {
                    return DropdownMenuItem<String>(value: value, child: Text(value));
                  }).toList(),
                ),
              ),
            ),
          const SizedBox(height: 20),
          Expanded(
            child: FutureBuilder<List<MonthlyReportData>>(
              future: _reportService.getPendingUsers(selectedMonth, selectedYear, selectedAmountType ?? ''),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(child: Text('No pending users for this month.', style: InterestTextStyle.headingMedium(color: Colors.black)));
                } else {
                  final pendingUsers = snapshot.data!;
                  return SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          headingRowColor: MaterialStateProperty.all(Color.fromARGB(255, 18, 19, 83)),
                          border: TableBorder.all(color: Color.fromARGB(255, 18, 19, 83),),
                          columns: [
                            DataColumn(label: Text('S.No', style: InterestTextStyle.titleLarge(color: Colors.white))),
                            DataColumn(label: Text('Name', style: InterestTextStyle.titleLarge(color: Colors.white))),
                            DataColumn(label: Text('Amount', style: InterestTextStyle.titleLarge(color: Colors.white))),
                          ],
                          rows: pendingUsers.map((user) {
                            return DataRow(cells: [
                              DataCell(Text('${pendingUsers.indexOf(user) + 1}', style: InterestTextStyle.titleLarge(color: Colors.black))),
                              DataCell(Text(user.name, style: InterestTextStyle.titleLarge(color: Colors.black))),
                              DataCell(Text(user.amount, style: InterestTextStyle.titleLarge(color: Colors.black))),
                            ]);
                          }).toList(),
                        ),
                      ),
                    ),
                  );
                }
              },
            ),
          ),
          SizedBox(height: 20,),
        ],
      ),
    );
  }
}

class MonthlyReportData {
  final String name;
  final String amount;
  final String description;
  final Timestamp timestamp;

  MonthlyReportData({
    required this.name,
    required this.amount,
    required this.description,
    required this.timestamp,
  });
}

class MonthlyReportService {
  Future<List<MonthlyReportData>> getPendingUsers(int selectedMonth, int selectedYear, String selectedAmountType) async {
    try {
      // Calculate the start and end date for the selected month and year
      DateTime startDate = DateTime(selectedYear, selectedMonth, 1);
      DateTime endDate = DateTime(selectedYear, selectedMonth + 1, 0, 23, 59, 59); // End of the selected month

      // Convert to Firestore Timestamps
      Timestamp startTimestamp = Timestamp.fromDate(startDate);
      Timestamp endTimestamp = Timestamp.fromDate(endDate);

      // Fetch users who have made payments in the selected month
      final paymentSnapshot = await FirebaseFirestore.instance
          .collection('JF(MonthlyPayment)')
          .where('timestamp', isGreaterThanOrEqualTo: startTimestamp)
          .where('timestamp', isLessThanOrEqualTo: endTimestamp)
          .get();

      // Get the list of userIds who have made payments
      List<String> paidUsers = paymentSnapshot.docs.map((doc) => doc['userId'] as String).toList();

      // Fetch all users from the AddUser collection
      final addUserSnapshot = await FirebaseFirestore.instance
          .collection('JF(AddUser)')
          .get();

      // Filter out users who have already made a payment and filter by selected amountType
      List<MonthlyReportData> pendingUsers = addUserSnapshot.docs
          .where((doc) => !paidUsers.contains(doc['userId'])) // Exclude users who have made a payment
          .where((doc) => doc['amountType'] == selectedAmountType) // Filter by selected amountType
          .map((doc) {
        return MonthlyReportData(
          name: doc['username'] ?? 'No Name', // Default name if missing
          amount: doc['amountType'] ?? '0', // Default amount if missing
          description: doc['amountType'] ?? 'No Description', // Default description if missing
          timestamp: doc['timestamp'] ?? Timestamp.now(), // Use current timestamp if missing
        );
      }).toList();

      return pendingUsers;
    } catch (e) {
      print("Error fetching pending users: $e");
      return [];
    }
  }
}


// class _MonthPendingUsersState extends State<MonthPendingUsers> {
//   late int selectedMonth;
//   int selectedYear = DateTime.now().year;
//   String? selectedAmountType;
//   List<String> amountTypes = [];
//   final List<String> monthNames = [
//     'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
//     'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
//   ];
//   final MonthlyReportService _reportService = MonthlyReportService();
//
//   @override
//   void initState() {
//     super.initState();
//     selectedMonth = int.tryParse(widget.selectedMonth) ?? DateTime.now().month;
//     _loadAmountTypes();
//   }
//
//
//
//   Future<void> _loadAmountTypes() async {
//     final snapshot = await FirebaseFirestore.instance.collection('JF(AmountType)').get();
//     setState(() {
//       amountTypes = snapshot.docs.map((doc) => doc['amount'] as String).toList();
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         leadingWidth: 80,
//         leading: IconButton(
//           onPressed: () {
//             Navigator.pushNamed(context, InterestRoutes.monthlist);
//           },
//           icon: Icon(
//             Icons.arrow_back_ios,
//             color: Colors.white,
//           ),
//         ),
//         title: Text('Month Pending Users', style: InterestTextStyle.headingLarge(color: Colors.white),),
//         centerTitle: true,
//         backgroundColor: const Color.fromARGB(255, 253, 154, 2),
//       ),
//       body: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           SizedBox(height: 20),
//           Text('Selected Month & Year: ${monthNames[selectedMonth - 1]} , $selectedYear', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//           const SizedBox(height: 20),
//           if (amountTypes.isNotEmpty)
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 20),
//               child: Container(
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(10),
//                   border: Border.all(color: Colors.grey, width: 2),
//                 ),
//                 child: DropdownButton<String>(
//                   value: selectedAmountType,
//                   hint: Text("Select Amount Type"),
//                   isExpanded: true,
//                   onChanged: (newValue) {
//                     setState(() {
//                       selectedAmountType = newValue;
//                     });
//                   },
//                   items: amountTypes.map((String value) {
//                     return DropdownMenuItem<String>(value: value, child: Text(value));
//                   }).toList(),
//                 ),
//
//               ),
//             ),
//           const SizedBox(height: 20),
//           Expanded(
//             child: FutureBuilder<List<MonthlyReportData>>(
//               future: _reportService.getPendingUsers(selectedMonth, selectedYear, selectedAmountType ?? ''),
//               builder: (context, snapshot) {
//                 if (snapshot.connectionState == ConnectionState.waiting) {
//                   return const Center(child: CircularProgressIndicator());
//                 } else if (snapshot.hasError) {
//                   return Center(child: Text('Error: ${snapshot.error}'));
//                 } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
//                   return  Center(child: Text('No pending users for this month.',style:InterestTextStyle.headingMedium(color: Colors.black),));
//                 } else {
//                   final pendingUsers = snapshot.data!;
//                   return Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 20),
//                     child: SingleChildScrollView(
//                       scrollDirection: Axis.horizontal,
//                       child: DataTable(
//                         headingRowColor: MaterialStateProperty.all(Color.fromARGB(255, 253, 154, 2).withOpacity(0.7)),
//                         columns: [
//                           DataColumn(label: Text('S.No',
//                               style: InterestTextStyle.titleLarge(color: Colors.black))),
//                           DataColumn(label: Text('Name',
//                               style: InterestTextStyle.titleLarge(color: Colors.black))),
//                           DataColumn(label: Text('Amount',
//                               style: InterestTextStyle.titleLarge(color: Colors.black))),
//                         ],
//                         rows: pendingUsers.map((user) {
//                           return DataRow(cells: [
//                             DataCell(Text('${pendingUsers.indexOf(user) + 1}',
//                                 style: InterestTextStyle.titleLarge(color: Colors.black))),
//                             DataCell(Text(user.name,
//                                 style: InterestTextStyle.titleLarge(color: Colors.black))),
//                             DataCell(Text(user.amount,
//                                 style: InterestTextStyle.titleLarge(color: Colors.black))),
//                           ]);
//                         }).toList(),
//                       ),
//                     ),
//                   );
//                 }
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
//
// class MonthlyReportData {
//   final String name; // Added name field
//   final String amount;
//   final String description;
//   final Timestamp timestamp;
//
//   MonthlyReportData({
//     required this.name,
//     required this.amount,
//     required this.description,
//     required this.timestamp,
//   });
// }
// class MonthlyReportService {
//   // Fetch users who have registered but haven't made a payment
//   Future<List<MonthlyReportData>> getPendingUsers(int selectedMonth, int selectedYear, String selectedAmountType) async {
//     try {
//       // Calculate the start and end date for the selected month and year
//       DateTime startDate = DateTime(selectedYear, selectedMonth, 1);
//       DateTime endDate = DateTime(selectedYear, selectedMonth + 1, 0, 23, 59, 59); // End of the selected month
//
//       // Convert to Firestore Timestamps
//       Timestamp startTimestamp = Timestamp.fromDate(startDate);
//       Timestamp endTimestamp = Timestamp.fromDate(endDate);
//
//       // Fetch users from the MonthlyPayment collection for the selected month and year
//       final paymentSnapshot = await FirebaseFirestore.instance
//           .collection('JF(MonthlyPayment)')
//           .where('timestamp', isGreaterThanOrEqualTo: startTimestamp)
//           .where('timestamp', isLessThanOrEqualTo: endTimestamp)
//           .get();
//
//       // Get the list of userIds who have made payments
//       List<String> paidUsers = paymentSnapshot.docs.map((doc) => doc['userId'] as String).toList();
//
//       // Fetch users from the AddUser collection for the selected month and year
//       final addUserSnapshot = await FirebaseFirestore.instance
//           .collection('JF(AddUser)')
//           .where('timestamp', isGreaterThanOrEqualTo: startTimestamp)
//           .where('timestamp', isLessThanOrEqualTo: endTimestamp)
//           .get();
//
//       // Filter out users who have already made a payment and filter by selected amountType
//       List<MonthlyReportData> pendingUsers = addUserSnapshot.docs
//           .where((doc) => !paidUsers.contains(doc['userId'])) // Exclude users who have made a payment
//           .where((doc) => doc['amountType'] == selectedAmountType) // Filter by selected amountType
//           .map((doc) {
//         return MonthlyReportData(
//           name: doc['username'] ?? 'No Name', // Default name if missing
//           amount: doc['amountType'] ?? '0', // Default amount if missing (use 'amountType' or change if needed)
//           description: doc['amountType'] ?? 'No Description', // Default description if missing (adjust if needed)
//           timestamp: doc['timestamp'] ?? Timestamp.now(), // Use current timestamp if missing
//         );
//       }).toList();
//
//       return pendingUsers;
//     } catch (e) {
//       // Handle any error that occurs during the fetching process
//       print("Error fetching pending users: $e");
//       return [];
//     }
//   }
// }


