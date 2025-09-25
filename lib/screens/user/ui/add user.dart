import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:interest_app/route/routes.dart';
import '../../../components/amount dropdown.dart';
import '../../../style/textstyle.dart';

class AddUser extends StatefulWidget {
  const AddUser({super.key});

  @override
  State<AddUser> createState() => _AddUserState();
}

class _AddUserState extends State<AddUser> {
  final _newuser = GlobalKey<FormState>();
  final Name = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();
  final amount = TextEditingController();

  String? selectedAmountType;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leadingWidth: 80,
        leading: IconButton(onPressed: (){Navigator.pushNamed(context, InterestRoutes.listuser);}, icon: Icon(Icons.arrow_back_ios,color: Colors.white,)),
        title: Text('ADD NEW USER', style: InterestTextStyle.headingLarge(color: Colors.white)),
        centerTitle: true,
        toolbarHeight: 50,
        automaticallyImplyLeading: false,
        backgroundColor: Color.fromARGB(255, 18, 19, 83),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.only(bottomRight: Radius.circular(0), bottomLeft: Radius.circular(0))),
      ),
      body: SingleChildScrollView(
        child: Container(
          child: Column(
            children: [
              SizedBox(height: 30),
              Form(
                key: _newuser,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: TextFormField(
                        keyboardType: TextInputType.text,
                        controller: Name,
                        decoration: InputDecoration(
                            hintText: "User Name",
                            hintStyle: InterestTextStyle.titleSmall(color: Colors.black),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10)
                        ),
                        focusNode: FocusNode(),
                        validator: (value) {
                          if (value != null && value.isEmpty) {
                            return "Enter User Name";
                          }
                        },
                      ),
                    ),
                    SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: TextFormField(
                        keyboardType: TextInputType.numberWithOptions(),
                        controller: phone,
                        decoration: InputDecoration(
                            hintText: "Phone Number",
                            hintStyle: InterestTextStyle.titleSmall(color: Colors.black),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10)
                        ),
                        focusNode: FocusNode(),
                        validator: (value) {
                          if (value != null && value.isEmpty) {
                            return "Enter Your Mobile Number";
                          }
                          if (value?.length != 10) {
                            return 'Mobile Number Must be 10 Digits';
                          }
                        },
                      ),
                    ),
                    SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: TextFormField(
                        maxLines: 3,
                        keyboardType: TextInputType.streetAddress,
                        controller: address,
                        decoration: InputDecoration(
                            hintText: "Address",
                            hintStyle: InterestTextStyle.titleSmall(color: Colors.black),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10)
                        ),
                        focusNode: FocusNode(),
                        validator: (value) {
                          if (value != null && value.isEmpty) {
                            return "Enter Your Address";
                          }
                        },
                      ),
                    ),
                    SizedBox(height: 20),
                    // Dropdown to select AmountType
                    FutureBuilder<QuerySnapshot>(
                      future: FirebaseFirestore.instance.collection('JF(AmountType)').get(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return CircularProgressIndicator();
                        }
        
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return Text('No Amount Types available');
                        }
        
                        List<String> amountTypes = [];
                        snapshot.data!.docs.forEach((doc) {
                          amountTypes.add(doc['amount']); // Assuming 'amount' is the field name
                        });
        
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10), // Set border radius
                              border: Border.all(color: Colors.grey, width: 2), // Set border color and width
                            ),
                            child: DropdownButton<String>(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              borderRadius: BorderRadius.circular(10), // Optional: additional border radius
                              value: selectedAmountType,
                              hint: Text("Select Amount Type"),
                              isExpanded: true,
                              onChanged: (newValue) {
                                setState(() {
                                  selectedAmountType = newValue;
                                });
                              },
                              items: amountTypes.map((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),
                            ),
                          ),
                        );
                      },
                    ),
        
                    SizedBox(height: 20),
                  ],
                ),
              ),
              SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ElevatedButton(
                    onPressed: () async {
                      if (_newuser.currentState?.validate() ?? false) {
                        try {
                          // Await the customer ID generation
                          String customerId = await generateCustomerId();

                          // Add the user to Firestore
                          await FirebaseFirestore.instance.collection('JF(AddUser)').doc('${Name.text}').set({
                            'userId': customerId,
                            'username': Name.text.toString(),
                            'mobile': phone.text.toString(),
                            'address': address.text.toString(),
                            'amountType': selectedAmountType ?? 'DefaultType',
                            'timestamp': FieldValue.serverTimestamp(),
                          });

                          // Show success toast
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("User Added Successfully")));

                          // Clear the input fields
                          Name.clear();
                          phone.clear();
                          address.clear();
                          amount.clear();

                          // Navigate to the user list page
                          Navigator.pushNamed(context, InterestRoutes.listuser);
                        } catch (error) {
                          // Show error toast
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("failed to Add User${error}")));
                        }
                      }
                    },

                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 25, vertical: 16),
                    textStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange),
                    backgroundColor: Colors.green,
                    elevation: 5,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child:Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.send, color: Colors.white), // Replace with your desired icon
                      SizedBox(width: 8), // Spacing between the icon and the text
                      Text(
                        "Submit",
                        style: InterestTextStyle.titleLarge(color: Colors.white),
                      ),
                    ],
                  )

                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Future<String> generateCustomerId() async {
    const String prefix = 'JF';

    try {
      // Fetch the last user from Firestore
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('JF(AddUser)')
          .orderBy('userId', descending: true)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        // Get the last userId and extract the numeric part
        String lastUserId = snapshot.docs.first['userId'] ?? '';

        if (lastUserId.startsWith(prefix)) {
          int lastNumber = int.tryParse(lastUserId.substring(prefix.length)) ?? 0;

          // Increment the number and format it with leading zeros
          int newNumber = lastNumber + 1;
          String newId = '$prefix${newNumber.toString().padLeft(2, '0')}';
          return newId;
        } else {
          // Handle unexpected userId format
          throw FormatException('Invalid userId format in Firestore: $lastUserId');
        }
      } else {
        // If no user exists, start from 01
        return '${prefix}01';
      }
    } catch (e) {
      debugPrint('Error generating customer ID: $e');
      // Return a fallback ID or rethrow the error as needed
      return '${prefix}01'; // Consider whether this fallback is acceptable in your case
    }
  }


}
