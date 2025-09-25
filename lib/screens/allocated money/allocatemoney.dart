import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../components/bottomnavigation.dart';
import '../../route/routes.dart';
import '../../style/textstyle.dart';

class AllocateMoney extends StatefulWidget {
  final String? username;
  final String? userid;
  final String? address;
  final String? mobile;
  final String? amountType;

  const AllocateMoney({
    Key? key,
    this.username,
    this.userid,
    this.address,
    this.mobile,
    this.amountType,
  }) : super(key: key);

  @override
  State<AllocateMoney> createState() => _AllocateMoneyState();
}

class _AllocateMoneyState extends State<AllocateMoney> {
  final CollectionReference amountTypeCollection =
      FirebaseFirestore.instance.collection('JF(AmountType)');
  final CollectionReference paymentsCollection =
      FirebaseFirestore.instance.collection('JF(CollectionList)');
  int current_index = 3;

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
      appBar: _buildAppBar(),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.small(
        backgroundColor: Colors.green,
        onPressed: () => _showAllocateMoneyPopup(context),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      bottomNavigationBar: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: BottomNavigationBar(
              currentIndex: current_index, // Set the initial position
              onTap: OnTapped, // Handle tap event
              backgroundColor: Color.fromARGB(255, 18, 19, 83),// Background color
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
              color:Color.fromARGB(255, 18, 19, 83), // Color of the line
            ),
          ),
        ],
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: Text(
        'ALLOCATE MONEY',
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
    );
  }

  Widget _buildBody() {
    return FutureBuilder<QuerySnapshot>(
      future: amountTypeCollection.get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('No Amount Types available'));
        }

        return DefaultTabController(
          length: snapshot.data!.docs.length,
          child: Column(
            children: [
              _buildTabBar(snapshot.data!.docs),
              const SizedBox(height: 15),
              _buildTabBarView(snapshot.data!.docs),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTabBar(List<QueryDocumentSnapshot> docs) {
    return Padding(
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
          tabs: docs.map((doc) => Tab(text: doc['amount'])).toList(),
        ),
      ),
    );
  }


  Widget _buildTabBarView(List<QueryDocumentSnapshot> docs) {
    return Expanded(
      child: TabBarView(
        children: docs.map((doc) {
          return SingleChildScrollView(
            child: FutureBuilder<QuerySnapshot>(
              future: paymentsCollection
                  .where('amountType', isEqualTo: doc['amount'])
                  .get(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
            
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                      child: Text('No users found for this amount type'));
                }
            
                return _buildDataTable(snapshot.data!.docs);
              },
            ),
          );
        }).toList(),
      ),
    );
  }
  Widget _buildDataTable(List<QueryDocumentSnapshot> users) {
    // Combine all users data into a single list
    List<Map<String, dynamic>> allUsersData = [];
    for (var doc in users) {
      allUsersData.add(doc.data() as Map<String, dynamic>);
    }

    // Return a single DataTable for all users
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        
        child: DataTable(
          border: TableBorder.all( color:Color.fromARGB(255, 18, 19, 83)),
          headingRowColor: MaterialStateProperty.all(Color.fromARGB(255, 18, 19, 83)),
          columns: _buildDataColumns(),
          rows: _buildDataRows(allUsersData),
        ),
      ),
    );
  }

  List<DataColumn> _buildDataColumns() {
    return  [
      DataColumn(label: Text('SNo', style: InterestTextStyle.titleLarge(color: Colors.white),)),
      DataColumn(label: Text('Date' ,style: InterestTextStyle.titleLarge(color: Colors.white),),),
      DataColumn(label: Text('Name', style: InterestTextStyle.titleLarge(color: Colors.white),)),
      DataColumn(label: Text('Amount', style: InterestTextStyle.titleLarge(color: Colors.white),)),
      DataColumn(label: Text('Type', style: InterestTextStyle.titleLarge(color: Colors.white),)),
    ];
  }

  List<DataRow> _buildDataRows(List<Map<String, dynamic>> usersData) {
    return usersData.asMap().entries.map((entry) {
      int index = entry.key;
      Map<String, dynamic> data = entry.value;

      String formattedDate = data['timestamp'] != null
          ? (data['timestamp'] as Timestamp).toDate().toString().split(' ')[0]
          : 'N/A';

      return DataRow(
        cells: [
          DataCell(Text('${index + 1}',style: InterestTextStyle.titleLarge(color: Colors.black),)),
          DataCell(Text(formattedDate,style: InterestTextStyle.titleLarge(color: Colors.black),)),
          DataCell(Text(data['username'] ?? 'N/A',style: InterestTextStyle.titleLarge(color: Colors.black),)),
          DataCell(Text('₹ ${data['amount'] ?? '0'}',style: InterestTextStyle.titleLarge(color: Colors.black),)),
          DataCell(Text(' ${data['paymentType'] ?? '0'}',style: InterestTextStyle.titleLarge(color: Colors.black),)),
        ],
      );
    }).toList();
  }


  void _showAllocateMoneyPopup(BuildContext context) {
    final _formKey = GlobalKey<FormState>();
    final TextEditingController amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text("Allocate Money"),
          content: _buildPopupContent(context, _formKey, amountController),
        );
      },
    );
  }

  Widget _buildSubmitButton(
      BuildContext dialogContext,
      GlobalKey<FormState> formKey,
      String? customerName,
      TextEditingController amountController,
      String? selectedAmountType, String? paymentType,  DateTime selectedDate,// Default to current date
  TimeOfDay selectedTime) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(backgroundColor: Colors.green,foregroundColor: Colors.white),
      onPressed: () {
        if (formKey.currentState?.validate() ?? false) {
          if (selectedAmountType == null || customerName == null) {
            ScaffoldMessenger.of(dialogContext).showSnackBar(
              const SnackBar(
                content: Text('Please select both Amount Type and Customer Name'),
              ),
            );
            return;
          }
          DateTime currentDateTime = DateTime(
            selectedDate.year,
            selectedDate.month,
            selectedDate.day,
            selectedTime.hour,
            selectedTime.minute,
          );
          // Use the username as the document ID
          FirebaseFirestore.instance
              .collection('JF(CollectionList)') // Set username as the document ID
              .add({
            'username': customerName,
            'amount': amountController.text,
            'amountType': selectedAmountType,
            'paymentType':paymentType,
            'timestamp': currentDateTime,
          })
              .then((value) {
            // Close the dialog after successful submission
            Navigator.pop(dialogContext);

            // Trigger a rebuild to fetch new data
            setState(() {});

            ScaffoldMessenger.of(dialogContext).showSnackBar(
              const SnackBar(content: Text('Money allocated successfully')),
            );
          })
              .catchError((error) {
            ScaffoldMessenger.of(dialogContext).showSnackBar(
              SnackBar(content: Text('Failed to allocate money: $error')),
            );
          });
        }
      },

      child: Row(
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
    );
  }

  Widget _buildPopupContent(BuildContext dialogContext,
      GlobalKey<FormState> formKey, TextEditingController amountController) {
    String? selectedAmountType;
    String? selectedCustomerName;
    String? paymentType; // To store the selected payment type
    DateTime selectedDate = DateTime.now(); // Default to current date
    TimeOfDay selectedTime = TimeOfDay.now();
    return StatefulBuilder(
      builder: (context, setState) {
        return SizedBox(
          height: 380,
          child: Form(
            key: formKey,
            child: Column(
              children: [
                _buildAmountTypeDropdown(selectedAmountType, (value) {
                  setState(() {
                    selectedAmountType = value;
                    selectedCustomerName = null; // Reset customer name
                  });
                }),
                SizedBox(height: 15,),
                if (selectedAmountType != null)
                  _buildCustomerNameDropdown(
                    selectedAmountType!,
                    selectedCustomerName,
                        (value) {
                      setState(() {
                        selectedCustomerName = value;
                      });
                    },
                  ),
                _buildTextField("Final Amount", amountController, isNumber: true),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5), // Set border radius
                    border: Border.all(color: Colors.grey, width: 1), // Set border color and width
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
                const SizedBox(height: 20),
                _buildSubmitButton(
                    dialogContext,
                    formKey,
                    selectedCustomerName,
                    amountController,
                    selectedAmountType,paymentType,selectedDate,selectedTime),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAmountTypeDropdown(
      String? selectedAmountType, Function(String?) onChanged) {
    return FutureBuilder<QuerySnapshot>(
      future: amountTypeCollection.get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const CircularProgressIndicator();

        List<String> amountTypes =
        snapshot.data!.docs.map((doc) => doc['amount'] as String).toList();

        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5), // Set border radius
            border: Border.all(color: Colors.grey, width: 1), // Set border color and width
          ),
          child: DropdownButton<String>(
            padding: EdgeInsets.symmetric(horizontal: 10),
            borderRadius: BorderRadius.circular(10),
            value: selectedAmountType,
            hint: const Text("Select Amount Type"),
            isExpanded: true,
            onChanged: onChanged,
            items: amountTypes.map((type) {
              return DropdownMenuItem(
                value: type,
                child: Text(type),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildCustomerNameDropdown(
      String amountType,
      String? selectedCustomerName,
      Function(String?) onChanged,
      ) {
    return FutureBuilder<QuerySnapshot>(
      future: FirebaseFirestore.instance
          .collection('JF(AddUser)')
          .where('amountType', isEqualTo: amountType)
          .get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const CircularProgressIndicator();

        // Fetch customer names from AddUser
        List<String> addUserCustomerNames = snapshot.data!.docs
            .map((doc) => doc['username'] as String)
            .toList();

        // Fetch customer names from CollectionList
        return FutureBuilder<QuerySnapshot>(
          future: FirebaseFirestore.instance.collection('JF(CollectionList)').get(),
          builder: (context, collectionSnapshot) {
            if (!collectionSnapshot.hasData) return const CircularProgressIndicator();

            // Fetch customer names from CollectionList
            List<String> collectionListCustomerNames = collectionSnapshot.data!.docs
                .map((doc) => doc['username'] as String)
                .toList();

            // Filter names not in CollectionList
            List<String> filteredCustomerNames = addUserCustomerNames
                .where((name) => !collectionListCustomerNames.contains(name))
                .toList();

            return Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5), // Set border radius
                border: Border.all(color: Colors.grey, width: 1), // Set border color and width
              ),
              child: DropdownButton<String>(
                value: selectedCustomerName,
                hint: const Text("Select Customer Name"),
                isExpanded: true,
                onChanged: onChanged,
                items: filteredCustomerNames.map((name) {
                  return DropdownMenuItem(
                    value: name,
                    child: Text(name),
                  );
                }).toList(),
              ),
            );
          },
        );
      },
    );
  }


  Widget _buildTextField(String hint, TextEditingController controller,
      {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: TextFormField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(hintText: hint,border: OutlineInputBorder(borderRadius: BorderRadius.circular(5),)),
      ),
    );
  }


}

