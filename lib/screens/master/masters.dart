// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:interest_app/screens/master/Pending%20List/Monhth%20List.dart';
// import 'package:interest_app/screens/master/add%20amounttype.dart';
// import 'package:interest_app/screens/master/monthpendinguser.dart';
// import '../../components/bottomnavigation.dart';
// import '../../route/routes.dart';
// import '../../style/textstyle.dart';
// import 'Report/monthly report.dart';
//
// class Reports extends StatefulWidget {
//   const Reports({super.key});
//
//   @override
//   State<Reports> createState() => _ReportsState();
// }
//
// class _ReportsState extends State<Reports> {
//   String _search = '';
//   final search = TextEditingController();
//
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//         backgroundColor: Colors.white,
//         appBar: AppBar(
//           title: Text(
//             'MASTER',
//             style: InterestTextStyle.headingLarge(color: Colors.white),
//           ),
//           centerTitle: true,
//           toolbarHeight: 50,
//           automaticallyImplyLeading: false,
//           backgroundColor: Color.fromARGB(255, 253, 154, 2),
//           shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.only(
//                   bottomRight: Radius.circular(30),
//                   bottomLeft: Radius.circular(30))),
//         ),
//         body: Column(
//           children: [
//             SizedBox(
//               height: 20,
//             ),
//             GestureDetector(
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (context) => AmountType()
//                   ),
//                 );
//               },
//               child: Padding(
//                 padding:
//                     const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
//                 child: Container(
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(20),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.3),
//                         blurRadius: 8,
//                         offset: Offset(2, 4),
//                       ),
//                     ],
//                     gradient: LinearGradient(
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                       colors: [
//                         Colors.yellow.shade100,
//                         Colors.orange.shade50,
//                         Colors.yellow.shade50,
//                         Colors.orange.shade100,
//                       ],
//                     ),
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                     children: [
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           SizedBox(height: 15),
//                           Padding(
//                             padding: const EdgeInsets.symmetric(horizontal: 20),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.start,
//                               children: [
//                                 Icon(Icons.money,
//                                     color: Colors.orange, size: 25),
//                                 SizedBox(width: 10),
//                                 Text(
//                                   'Add Amount Type',
//                                   style: InterestTextStyle.headingMedium(
//                                       color: Colors.black),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           SizedBox(height: 15),
//                         ],
//                       ),
//                       IconButton(
//                         icon:
//                             Icon(Icons.arrow_forward_ios, color: Colors.black),
//                         onPressed: () {Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                               builder: (context) => AmountType()
//                           ),
//                         );},
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//             SizedBox(
//               height: 20,
//             ),
//             GestureDetector(
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (context) => MonthlyReport()
//                   ),
//                 );
//               },
//               child: Padding(
//                 padding:
//                 const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
//                 child: Container(
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(20),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.3),
//                         blurRadius: 8,
//                         offset: Offset(2, 4),
//                       ),
//                     ],
//                     gradient: LinearGradient(
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                       colors: [
//                         Colors.yellow.shade100,
//                         Colors.orange.shade50,
//                         Colors.yellow.shade50,
//                         Colors.orange.shade100,
//                       ],
//                     ),
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                     children: [
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           SizedBox(height: 15),
//                           Padding(
//                             padding: const EdgeInsets.symmetric(horizontal: 20),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.start,
//                               children: [
//                                 Icon(Icons.event_note_sharp,
//                                     color: Colors.orange, size: 25),
//                                 SizedBox(width: 10),
//                                 Text(
//                                   'Monthly Reports',
//                                   style: InterestTextStyle.headingMedium(
//                                       color: Colors.black),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           SizedBox(height: 15),
//                         ],
//                       ),
//                       IconButton(
//                         icon:
//                         Icon(Icons.arrow_forward_ios, color: Colors.black),
//                         onPressed: () {Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                               builder: (context) => MonthlyReport()
//                           ),
//                         );},
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//             SizedBox(
//               height: 20,
//             ),
//             GestureDetector(
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                       builder: (context) => MonthList()
//                   ),
//                 );
//               },
//               child: Padding(
//                 padding:
//                 const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
//                 child: Container(
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(20),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.3),
//                         blurRadius: 8,
//                         offset: Offset(2, 4),
//                       ),
//                     ],
//                     gradient: LinearGradient(
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                       colors: [
//                         Colors.yellow.shade100,
//                         Colors.orange.shade50,
//                         Colors.yellow.shade50,
//                         Colors.orange.shade100,
//                       ],
//                     ),
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                     children: [
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           SizedBox(height: 15),
//                           Padding(
//                             padding: const EdgeInsets.symmetric(horizontal: 20),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.start,
//                               children: [
//                                 Icon(Icons.event_note_sharp,
//                                     color: Colors.orange, size: 25),
//                                 SizedBox(width: 10),
//                                 Text(
//                                   'Month Pending Users',
//                                   style: InterestTextStyle.headingMedium(
//                                       color: Colors.black),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           SizedBox(height: 15),
//                         ],
//                       ),
//                       IconButton(
//                         icon:
//                         Icon(Icons.arrow_forward_ios, color: Colors.black),
//                         onPressed: () {Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                               builder: (context) => MonthlyReport()
//                           ),
//                         );},
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//     );
//   }
//
//   Future<void> _deleteUser(String userId) async {
//     try {
//       DocumentSnapshot doc = await FirebaseFirestore.instance
//           .collection('JF(AddUser)')
//           .doc(userId)
//           .get();
//
//       if (doc.exists) {
//         await FirebaseFirestore.instance
//             .collection('JF(AddUser)')
//             .doc(userId)
//             .delete();
//
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('User deleted successfully')),
//         );
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('User does not exist')),
//         );
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Failed to delete user: $e')),
//       );
//     }
//   }
//
//   void _showDeleteConfirmationDialog(BuildContext context, String userId) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text("Delete User"),
//         content: Text("Are you sure you want to delete this user?"),
//         actions: [
//           TextButton(
//             child: Text("Cancel"),
//             onPressed: () => Navigator.of(context).pop(),
//           ),
//           TextButton(
//             child: Text("Delete"),
//             onPressed: () async {
//               Navigator.of(context).pop(); // Close the dialog
//               await _deleteUser(userId); // Call the function to delete the user
//             },
//           ),
//         ],
//       ),
//     );
//   }
//
// }
//
// class box extends StatelessWidget {
//   final String username;
//   final String phone;
//
//   const box({
//     super.key,
//     required this.username,
//     required this.phone,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () {
//         Navigator.pushNamed(context, InterestRoutes.viewuser);
//       },
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 20),
//         child: SizedBox(
//           width: double.infinity,
//           child: Card(
//             color: Colors.orange,
//             shadowColor: Colors.red,
//             shape:
//                 RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 SizedBox(
//                   height: 10,
//                 ),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(
//                       Icons.person,
//                       size: 25,
//                       color: Colors.white,
//                     ),
//                     Text(
//                       "${username}",
//                       style: InterestTextStyle.heading(color: Colors.white),
//                     ),
//                   ],
//                 ),
//                 SizedBox(
//                   height: 10,
//                 ),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(
//                       Icons.call,
//                       color: Colors.white,
//                       size: 25,
//                     ),
//                     SizedBox(
//                       width: 5,
//                     ),
//                     Text(
//                       '$phone',
//                       style: InterestTextStyle.heading(color: Colors.white),
//                     ),
//                   ],
//                 ),
//                 SizedBox(
//                   height: 10,
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
