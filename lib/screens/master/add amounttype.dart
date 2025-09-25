import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../route/routes.dart';
import '../../style/textstyle.dart';

class AmountType extends StatefulWidget {
  const AmountType({super.key});
  @override
  State<AmountType> createState() => _AmountTypeState();
}
class _AmountTypeState extends State<AmountType> {
  final _formkey=GlobalKey<FormState>();
  final CollectionReference AmountTypeCollection =
  FirebaseFirestore.instance.collection('JF(AmountType)');
final amount=TextEditingController();
  int current_index = 2;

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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        leadingWidth: 80,

        title: Text(
          'AMOUNT TYPE',
          style: InterestTextStyle.headingLarge(color: Colors.white),
        ),
        centerTitle: true,
        toolbarHeight: 50,
        automaticallyImplyLeading: false,
        backgroundColor:Color.fromARGB(255, 18, 19, 83),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            // bottomRight: Radius.circular(30),
            // bottomLeft: Radius.circular(30),
          ),
        ),
      ),
      body: Column(
        children: [
          SizedBox(height: 30,),
          Form(
            key: _formkey,
            child: Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 20),
              child: TextFormField(
                keyboardType: TextInputType.text,
                controller: amount,
                decoration: InputDecoration(
                    prefixIcon: Icon(Icons.currency_rupee_sharp),
                    hintText: "Amount Type",
                    hintStyle: InterestTextStyle.titleSmall(color: Colors.black),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5)),
                    contentPadding:
                    EdgeInsets.symmetric(horizontal: 10, vertical: 10)),
                focusNode: FocusNode(),
                validator: (value){
                  if(value!=null&&value.isEmpty){
                    return "Enter Amount";
                  }
                },
              ),
            ),
          ),
          SizedBox(height: 20,),
          SizedBox(
            height:50,
              width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ElevatedButton.icon(
                onPressed: () {
                  if (_formkey.currentState?.validate() ?? false) {
                    FirebaseFirestore.instance.collection('JF(AmountType)').add({
                      'amount': amount.text.toString(),
                      'timestamp': FieldValue.serverTimestamp()
                    }).then((value) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("User Added Successfully")));

                      amount.clear();
                    });
                  }
                },
                icon: Icon(Icons.add, color: Colors.white), // Icon added here
                label: Text(
                  'Add Type',
                  style: InterestTextStyle.headingMedium(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ),

            SizedBox(height: 20),
          Divider(height: 10,),
          SizedBox(height: 20),
          StreamBuilder<QuerySnapshot>(
            stream: AmountTypeCollection.orderBy('timestamp', descending: true).snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(child: Text('No Amount found.',style: InterestTextStyle.headingSmall(color: Colors.black),));
              }

              List<QueryDocumentSnapshot> documents = snapshot.data!.docs;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: MaterialStateProperty.all(Color.fromARGB(255, 18, 19, 83)),
                    border: TableBorder.all(color:Color.fromARGB(255, 18, 19, 83),),
                    columns: [
                      DataColumn(
                        label: Text(
                          'SNo',
                          style: InterestTextStyle.titleLarge(color: Colors.white),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'Date',
                          style: InterestTextStyle.titleLarge(color: Colors.white),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'Amount',
                          style: InterestTextStyle.titleLarge(color: Colors.white),
                        ),
                      ),  DataColumn(
                        label: Text(
                          'Delete',
                          style: InterestTextStyle.titleLarge(color: Colors.white),
                        ),
                      ),
                    ],
                    rows: List.generate(documents.length, (index) {
                      DocumentSnapshot document = documents[index];
                      Map<String, dynamic> data = document.data() as Map<String, dynamic>;

                      // Convert timestamp to readable date
                      DateTime? date = data['timestamp'] != null
                          ? (data['timestamp'] as Timestamp).toDate()
                          : null;
                      String formattedDate =
                      date != null ? "${date.day}/${date.month}/${date.year}" : 'N/A';

                      return DataRow(
                        cells: [
                          // Serial Number for each row
                          DataCell(Text(
                            '${index + 1}', // Adding serial number starting from 1
                            style: InterestTextStyle.titleLarge(color: Colors.black),

                          )),
                          DataCell(Text(
                            formattedDate,
                            style: InterestTextStyle.titleLarge(color: Colors.black),

                          )),
                          DataCell(Text(
                            '₹ ${data['amount'] ?? 0}',
                            style: InterestTextStyle.titleLarge(color: Colors.black),

                          )),DataCell(IconButton(onPressed: ()async{ await document.reference.delete();
                          }, icon: Icon(Icons.delete,color: Colors.red,))),
                        ],
                      );
                    }),
                  ),
                ),
              );

            },
          ),
        ],
      ),
      bottomNavigationBar: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: BottomNavigationBar(
              currentIndex: current_index, // Set the initial position
              onTap: OnTapped, // Handle tap event
              backgroundColor: Color.fromARGB(255, 18, 19, 83), // Background color
              selectedItemColor: Colors.orange, // Selected item color
              unselectedItemColor: Colors.white, // Unselected item color
              type: BottomNavigationBarType
                  .fixed, // Makes sure the items stay evenly spaced
              items: const <BottomNavigationBarItem>[
                BottomNavigationBarItem(
                  icon: Icon(Icons.home),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person_rounded),
                  label: 'Add User',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.account_balance),
                  label: 'Amount Type',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.save),
                  label: 'Allocate person',
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: (MediaQuery.of(context).size.width / 4) * current_index,
            child: Container(
              width: MediaQuery.of(context).size.width / 4,
              height: 3, // Height of the line
              color: Color.fromARGB(255, 18, 19, 83), // Color of the line
            ),
          ),
        ],
      ),

    );
  }
}
