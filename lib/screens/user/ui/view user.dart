import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../style/textstyle.dart';

class ViewUser extends StatefulWidget {
  final String username;
  final String mobile;
  final String address;
  final String userid;
  final String amountType;

  const ViewUser({
    super.key,
    required this.username,
    required this.mobile,
    required this.address,
    required this.userid,
    required this.amountType,
  });

  @override
  State<ViewUser> createState() => _ViewUserState();
}

class _ViewUserState extends State<ViewUser> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  String? paymentType;
  final CollectionReference paymentsCollection =
  FirebaseFirestore.instance.collection('JF(MonthlyPayment)');

  @override
  void initState() {
    super.initState();
    nameController.text = widget.username;
    mobileController.text = widget.mobile;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leadingWidth: 80,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(
            Icons.arrow_back_ios,
            color: Colors.white,
          ),
        ),
        title: Text(
          'VIEW USER',
          style: InterestTextStyle.headingLarge(color: Colors.white),
        ),
        centerTitle: true,
        toolbarHeight: 50,
        automaticallyImplyLeading: false,
        backgroundColor: Color.fromARGB(255, 18, 19, 83),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomRight: Radius.circular(0),
            bottomLeft: Radius.circular(0),
          ),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              width: double.infinity,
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
                      Colors.blue.shade50,
                      Colors.white,
                    ],
                  ),
                ),
                child: Column(
                  children: [
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Column(
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.person, size: 25, color: Colors.deepOrange),
                                SizedBox(width: 5),
                                Text(widget.username, style: InterestTextStyle.headingMedium(color: Colors.black)),
                              ],
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.call, size: 25, color: Colors.deepOrange),
                                SizedBox(width: 5),
                                Text(widget.mobile, style: InterestTextStyle.headingMedium(color: Colors.black)),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Column(
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.maps_home_work_rounded, size: 25, color: Colors.deepOrange),
                                SizedBox(width: 5),
                                Text(widget.address, style: InterestTextStyle.headingMedium(color: Colors.black)),
                              ],
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.money, size: 25, color: Colors.deepOrange),
                                SizedBox(width: 3),
                                Text(widget.amountType, style: InterestTextStyle.headingMedium(color: Colors.black)),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 30),
          StreamBuilder<QuerySnapshot>(
            stream: paymentsCollection.where('userId', isEqualTo: widget.userid).snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Center(
                  child: Text(
                    'No payments found.',
                    style: TextStyle(fontSize: 16, color: Colors.black),
                  ),
                );
              }

              List<QueryDocumentSnapshot> documents = snapshot.data!.docs;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: MaterialStateProperty.all(const Color.fromARGB(255, 18, 19, 83)),
                    border: TableBorder.all(color: const Color.fromARGB(255, 18, 19, 83)),
                    columns: [
                      DataColumn(
                          label: Text(
                            'S.No',
                            style: InterestTextStyle.titleSmall(color: Colors.white),
                          )),
                      DataColumn(
                          label: Text(
                            'Date',
                            style: InterestTextStyle.titleSmall(color: Colors.white),
                          )),
                      DataColumn(
                          label: Text(
                            'Amount',
                            style: InterestTextStyle.titleSmall(color: Colors.white),
                          )),
                      DataColumn(
                          label: Text(
                            'Type',
                            style: InterestTextStyle.titleSmall(color: Colors.white),
                          )),
                      DataColumn(
                          label: Text(
                            'Action',
                            style: InterestTextStyle.titleSmall(color: Colors.white),
                          )),
                    ],
                    rows: documents.map((QueryDocumentSnapshot<Object?> document) {
                      Map<String, dynamic> data = document.data() as Map<String, dynamic>;

                      // Handle timestamp field safely
                      DateTime? date;
                      if (data['timestamp'] is Timestamp) {
                        date = (data['timestamp'] as Timestamp).toDate();
                      } else if (data['timestamp'] is String) {
                        date = DateTime.tryParse(data['timestamp']);
                      }

                      String formattedDate =
                      date != null ? "${date.day}/${date.month}/${date.year}" : 'N/A';

                      int serialNumber = documents.indexOf(document) + 1;

                      return DataRow(
                        cells: [
                          DataCell(Text(
                            '$serialNumber',
                            style: InterestTextStyle.titleSmall(color: Colors.black),
                          )),
                          DataCell(Text(
                            formattedDate,
                            style: InterestTextStyle.titleSmall(color: Colors.black),
                          )),
                          DataCell(Text(
                            '₹ ${data['amount']?.toString() ?? '0'}',
                            style: InterestTextStyle.titleSmall(color: Colors.black),
                          )),
                          DataCell(Text(
                            '${data['paymentType']?.toString() ?? 'N/A'}',
                            style: InterestTextStyle.titleSmall(color: Colors.black),
                          )),
                          DataCell(IconButton(
                            icon: Icon(Icons.delete_rounded, color: Colors.red),
                            onPressed: () async {
                              // Confirm deletion
                              bool confirmDelete = await showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    backgroundColor: Colors.white,
                                    title: const Text("Delete Payment"),
                                    content: const Text("Are you sure you want to delete this payment?"),
                                    actions: [
                                      ElevatedButton(

                                        onPressed: () => Navigator.of(context).pop(false),
                                        child: const Text("Cancel"),
                                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red,foregroundColor: Colors.white),
                                      ),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green,foregroundColor: Colors.white),

                                        onPressed: () => Navigator.of(context).pop(true),
                                        child: const Text("Delete"),
                                      ),
                                    ],
                                  );
                                },
                              );

                              if (confirmDelete) {
                                // Delete the document from Firestore
                                await paymentsCollection.doc(document.id).delete();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("Payment deleted successfully!")),
                                );
                              }
                            },
                          )),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.small(
        backgroundColor: Colors.green,
        onPressed: () {
          showPopup(context);
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void showPopup(BuildContext context) {
    DateTime selectedDate = DateTime.now(); // Default to current date
    TimeOfDay selectedTime = TimeOfDay.now(); // Default to current time

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder( // Use StatefulBuilder to manage state inside the dialog
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              title: const Text("Add Payment"),
              actions: [
                Container(
                  height: 390,
                  width: double.infinity,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                        child: TextFormField(
                          controller: nameController,
                          decoration: const InputDecoration(hintText: "Customer Name"),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                        child: TextFormField(
                          controller: mobileController,
                          decoration: const InputDecoration(hintText: "Mobile No"),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                        child: TextFormField(
                          keyboardType: const TextInputType.numberWithOptions(),
                          controller: amountController,
                          decoration: const InputDecoration(hintText: "Amount"),
                        ),
                      ),
                      const SizedBox(height: 10),

                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(color: Colors.grey, width: 1),
                        ),
                        child: DropdownButton<String>(
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          value: paymentType,
                          hint: const Text('Select Payment Type'),
                          items: ['Cash', 'GPay'].map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            setState(() {
                              paymentType = newValue;
                            });
                          },
                        ),
                      ),
                      SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () async {
                          // Show the date picker
                          DateTime? pickedDate = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2101),
                          );

                          if (pickedDate != null && pickedDate != selectedDate) {
                            setState(() {
                              selectedDate = pickedDate; // Update the selected date
                            });
                          }
                        },
                        child: Text("Select Date: ${DateFormat.yMMMd().format(selectedDate)}"),
                      ),
                      SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () async {
                          String customerName = nameController.text.trim();
                          String finalAmount = amountController.text.trim();
                          String mobile = mobileController.text.trim();

                          if (customerName.isNotEmpty && finalAmount.isNotEmpty) {
                            // Combine the selected date and time
                            DateTime currentDateTime = DateTime(
                              selectedDate.year,
                              selectedDate.month,
                              selectedDate.day,
                              selectedTime.hour,
                              selectedTime.minute,
                            );

                            try {
                              // Add payment details to Firestore
                              DocumentReference docRef = await paymentsCollection.add({
                                'userId': widget.userid.toString(),
                                'amountType': widget.amountType.toString(),
                                'mobile': mobile.toString(),
                                'username': customerName.toString(),
                                'amount': finalAmount.toString(),
                                'paymentType': paymentType.toString(),
                                'timestamp': currentDateTime, // Firestore Timestamp
                              });

                              // Fetch the added document to verify
                              DocumentSnapshot snapshot = await docRef.get();

                              if (snapshot.exists) {
                                var responseData = snapshot.data();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text("Payment added successfully! ID: ${docRef.id}")),
                                );

                                // Print or log the response data for debugging
                                debugPrint("Added Payment Data: $responseData");
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("Failed to retrieve the added payment.")),
                                );
                              }

                              // Optionally close the popup after submission
                              Navigator.of(context).pop();
                            } catch (error) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Failed to add payment: $error")),
                              );
                            }
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Please fill in all fields.")),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.send, color: Colors.white), // Replace with your desired icon
                            Text(
                              "Submit",
                              style: InterestTextStyle.titleLarge(color: Colors.white),
                            ),
                          ],
                        ),
                      ),

                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }}

// class ViewUser extends StatefulWidget {
//   final String username;
//   final String mobile;
//   final String address;
//   final String userid;
//   final String amountType;
//
//
//   const ViewUser({
//     super.key,
//     required this.username,
//     required this.mobile,
//     required this.address, required this.userid, required this.amountType,
//   });
//
//   @override
//   State<ViewUser> createState() => _ViewUserState();
// }
//
// class _ViewUserState extends State<ViewUser> {
//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController amountController = TextEditingController();
//   final TextEditingController mobileController = TextEditingController();
//   String? paymentType;
//   final CollectionReference paymentsCollection =
//   FirebaseFirestore.instance.collection('JF(MonthlyPayment)');
//
//   @override
//   void initState() {
//     super.initState();
//     nameController.text = widget.username;
//     mobileController.text=widget.mobile;
//   }
//
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         leadingWidth: 80,
//         leading: IconButton(
//           onPressed: () {
//             Navigator.pop(context);
//           },
//           icon: Icon(
//             Icons.arrow_back_ios,
//             color: Colors.white,
//           ),
//         ),
//         title: Text(
//           'VIEW USER',
//           style: InterestTextStyle.headingLarge(color: Colors.white),
//         ),
//         centerTitle: true,
//         toolbarHeight: 50,
//         automaticallyImplyLeading: false,
//         backgroundColor:Color.fromARGB(255, 18, 19, 83),
//         shape: const RoundedRectangleBorder(
//           borderRadius: BorderRadius.only(
//             bottomRight: Radius.circular(0),
//             bottomLeft: Radius.circular(0),
//           ),
//         ),
//       ),
//       body: Column(
//         children: [
//           const SizedBox(height: 30),
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 20),
//             child: SizedBox(
//               width: double.infinity,
//               child: Container(
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(20),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.3),
//                       blurRadius: 8,
//                       offset: Offset(2, 4),
//                     ),
//                   ],
//                   gradient: LinearGradient(
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                     colors: [
//                       Colors.white,
//                       Colors.blue.shade50,
//                       Colors.blue.shade50,
//                       Colors.white,
//                     ],
//                   ),
//                 ),
//                 child: Column(
//                   children: [
//                     SizedBox(height: 10),
//                     Row(
//                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                       children: [
//                         Column(
//                           children: [
//                             Row(
//                               children: [
//                                 const Icon(Icons.person, size: 25,color:Colors.deepOrange),
//                                 SizedBox(width: 5,),
//                                 Text(widget.username, style: InterestTextStyle.headingMedium(color: Colors.black)),
//
//                               ],
//                             ),
//                           ],
//                         ),
//                         Column(
//                           children: [
//                             Row(
//                               children: [
//                                 const Icon(Icons.call, size: 25, color:Colors.deepOrange),
//                                 SizedBox(width: 5,),
//                                 Text(widget.mobile, style: InterestTextStyle.headingMedium(color: Colors.black)),
//
//                               ],
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                     SizedBox(height: 10),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                       children: [
//                         Column(
//                           children: [
//                             Row(
//                               children: [
//                                 const Icon(Icons.maps_home_work_rounded, size: 25,color:Colors.deepOrange),
//                                 SizedBox(width: 5,),
//                                 Text(widget.address, style: InterestTextStyle.headingMedium(color: Colors.black)),
//                               ],
//                             ),
//                           ],
//                         ),
//                         Column(
//                           children: [
//                             Row(
//                               children: [
//                                 const Icon(Icons.money, size: 25,color:Colors.deepOrange),
//                                 SizedBox(width: 3,),
//                                 Text(widget.amountType, style: InterestTextStyle.headingMedium(color: Colors.black)),
//                               ],
//                             ),
//                           ],
//                         ),
//
//                       ],
//                     ),
//                     SizedBox(height: 10),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(height: 30),
//           StreamBuilder<QuerySnapshot>(
//             stream: paymentsCollection.where('userId', isEqualTo: widget.userid).snapshots(),
//             builder: (context, snapshot) {
//               if (snapshot.connectionState == ConnectionState.waiting) {
//                 return const Center(child: CircularProgressIndicator());
//               }
//
//               if (snapshot.hasError) {
//                 return Center(child: Text('Error: ${snapshot.error}'));
//               }
//
//               if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//                 return const Center(
//                   child: Text(
//                     'No payments found.',
//                     style: TextStyle(fontSize: 16, color: Colors.black),
//                   ),
//                 );
//               }
//
//               List<QueryDocumentSnapshot> documents = snapshot.data!.docs;
//
//               return Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 20),
//                 child: SingleChildScrollView(
//                   scrollDirection: Axis.horizontal,
//                   child: DataTable(
//                     headingRowColor: MaterialStateProperty.all(const Color.fromARGB(255, 18, 19, 83)),
//                     border: TableBorder.all(color: const Color.fromARGB(255, 18, 19, 83)),
//                     columns:  [
//                     DataColumn(
//                                       label: Text(
//                                         'S.No',
//                                         style: InterestTextStyle.titleSmall(color: Colors.white),
//                                       )),
//                                   DataColumn(
//                                       label: Text(
//                                         'Date',
//                                         style: InterestTextStyle.titleSmall(color: Colors.white),
//                                       )),
//                                   DataColumn(
//                                       label: Text(
//                                         'Amount',
//                                         style: InterestTextStyle.titleSmall(color: Colors.white),
//                                       )),
//                                   DataColumn(
//                                       label: Text(
//                                         'Type',
//                                         style: InterestTextStyle.titleSmall(color: Colors.white),
//                                       )),
//                     ],
//                     rows: documents.map((QueryDocumentSnapshot<Object?> document) {
//                       Map<String, dynamic> data = document.data() as Map<String, dynamic>;
//
//                       // Handle timestamp field safely
//                       DateTime? date;
//                       if (data['timestamp'] is Timestamp) {
//                         date = (data['timestamp'] as Timestamp).toDate();
//                       } else if (data['timestamp'] is String) {
//                         date = DateTime.tryParse(data['timestamp']);
//                       }
//
//                       String formattedDate =
//                       date != null ? "${date.day}/${date.month}/${date.year}" : 'N/A';
//
//                       int serialNumber = documents.indexOf(document) + 1;
//
//                       return DataRow(
//                                         cells: [
//                                           DataCell(Text(
//                                             '$serialNumber',
//                                             style: InterestTextStyle.titleSmall(color: Colors.black),
//                                           )),
//                                           DataCell(Text(
//                                             formattedDate,
//                                             style: InterestTextStyle.titleSmall(color: Colors.black),
//                                           )),
//                                           DataCell(Text(
//                                             '₹ ${data['amount']?.toString() ?? '0'}',
//                                             style: InterestTextStyle.titleSmall(color: Colors.black),
//                                           )),
//                                           DataCell(Text(
//                                             '${data['paymentType']?.toString() ?? 'N/A'}',
//                                             style: InterestTextStyle.titleSmall(color: Colors.black),
//                                           )),
//                                         ],
//                                       );
//                     }).toList(),
//                   ),
//                 ),
//               );
//             },
//           )
//         ],
//       ),
//
//     floatingActionButton: FloatingActionButton.small(
//        backgroundColor: Colors.green,
//         onPressed: () {
//           showPopup(context);
//         },
//         child: const Icon(Icons.add, color: Colors.white),
//       ),
//     );
//   }
//   void showPopup(BuildContext context) {
//     DateTime selectedDate = DateTime.now(); // Default to current date
//     TimeOfDay selectedTime = TimeOfDay.now(); // Default to current time
//
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return StatefulBuilder( // Use StatefulBuilder to manage state inside the dialog
//           builder: (context, setState) {
//             return AlertDialog(
//               backgroundColor: Colors.white,
//               title: const Text("Add Payment"),
//               actions: [
//                 Container(
//                   height: 390,
//                   width: double.infinity,
//                   child: Column(
//                     children: [
//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
//                         child: TextFormField(
//                           controller: nameController,
//                           decoration: const InputDecoration(hintText: "Customer Name"),
//                         ),
//                       ),
//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
//                         child: TextFormField(
//                           controller: mobileController,
//                           decoration: const InputDecoration(hintText: "Mobile No"),
//                         ),
//                       ),
//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
//                         child: TextFormField(
//                           keyboardType: const TextInputType.numberWithOptions(),
//                           controller: amountController,
//                           decoration: const InputDecoration(hintText: "Amount"),
//                         ),
//                       ),
//                       const SizedBox(height: 10),
//
//                       Container(
//                         decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(5),
//                           border: Border.all(color: Colors.grey, width: 1),
//                         ),
//                         child: DropdownButton<String>(
//                           padding: EdgeInsets.symmetric(horizontal: 20),
//                           value: paymentType,
//                           hint: const Text('Select Payment Type'),
//                           items: ['Cash', 'GPay'].map((String value) {
//                             return DropdownMenuItem<String>(
//                               value: value,
//                               child: Text(value),
//                             );
//                           }).toList(),
//                           onChanged: (String? newValue) {
//                             setState(() {
//                               paymentType = newValue;
//                             });
//                           },
//                         ),
//                       ),
//                       SizedBox(height: 10),
//                       ElevatedButton(
//                         onPressed: () async {
//                           // Show the date picker
//                           DateTime? pickedDate = await showDatePicker(
//                             context: context,
//                             initialDate: selectedDate,
//                             firstDate: DateTime(2000),
//                             lastDate: DateTime(2101),
//                           );
//
//                           if (pickedDate != null && pickedDate != selectedDate) {
//                             setState(() {
//                               selectedDate = pickedDate; // Update the selected date
//                             });
//                           }
//                         },
//                         child: Text("Select Date: ${DateFormat.yMMMd().format(selectedDate)}"),
//                       ),
//                       SizedBox(height: 10),
//                       ElevatedButton(
//                         onPressed: () async {
//                           String customerName = nameController.text.trim();
//                           String finalAmount = amountController.text.trim();
//                           String mobile = mobileController.text.trim();
//
//                           if (customerName.isNotEmpty && finalAmount.isNotEmpty) {
//                             // Combine the selected date and time
//                             DateTime currentDateTime = DateTime(
//                               selectedDate.year,
//                               selectedDate.month,
//                               selectedDate.day,
//                               selectedTime.hour,
//                               selectedTime.minute,
//                             );
//
//                             try {
//                               // Add payment details to Firestore
//                               DocumentReference docRef = await paymentsCollection.add({
//                                 'userId': widget.userid.toString(),
//                                 'amountType': widget.amountType.toString(),
//                                 'mobile': mobile.toString(),
//                                 'username': customerName.toString(),
//                                 'amount': finalAmount.toString(),
//                                 'paymentType': paymentType.toString(),
//                                 'timestamp': currentDateTime, // Firestore Timestamp
//                               });
//
//                               // Fetch the added document to verify
//                               DocumentSnapshot snapshot = await docRef.get();
//
//                               if (snapshot.exists) {
//                                 var responseData = snapshot.data();
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   SnackBar(content: Text("Payment added successfully! ID: ${docRef.id}")),
//                                 );
//
//                                 // Print or log the response data for debugging
//                                 debugPrint("Added Payment Data: $responseData");
//                               } else {
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   const SnackBar(content: Text("Failed to retrieve the added payment.")),
//                                 );
//                               }
//
//                               // Optionally close the popup after submission
//                               Navigator.of(context).pop();
//                             } catch (error) {
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 SnackBar(content: Text("Failed to add payment: $error")),
//                               );
//                             }
//                           } else {
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               const SnackBar(content: Text("Please fill in all fields.")),
//                             );
//                           }
//                         },
//                         style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Icon(Icons.send, color: Colors.white), // Replace with your desired icon
//                             Text(
//                               "Submit",
//                               style: InterestTextStyle.titleLarge(color: Colors.white),
//                             ),
//                           ],
//                         ),
//                       ),
//
//                     ],
//                   ),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }
// }

