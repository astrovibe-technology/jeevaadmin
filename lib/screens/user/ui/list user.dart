import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:interest_app/screens/user/ui/view%20user.dart';
import '../../../components/bottomnavigation.dart';
import '../../../route/routes.dart';
import '../../../style/textstyle.dart';


class ListUsers extends StatefulWidget {
  final String? username;
  final String? userid;
  final String? address;
  final String? mobile;
  final String? amountType;
  const ListUsers(
      {super.key,
      this.username,
      this.userid,
      this.address,
      this.mobile,
      this.amountType});

  @override
  State<ListUsers> createState() => _ListUsersState();
}



class _ListUsersState extends State<ListUsers> {
  TextEditingController _searchController = TextEditingController();
  String searchQuery = "";

  final CollectionReference amountTypeCollection =
  FirebaseFirestore.instance.collection('JF(AmountType)');
  final CollectionReference addUserCollection =
  FirebaseFirestore.instance.collection('JF(AddUser)');

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int current_index = 1;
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
        title: Text(
          'USERS LIST',
          style: InterestTextStyle.headingLarge(color: Colors.white),
        ),
        centerTitle: true,
        toolbarHeight: 50,
        automaticallyImplyLeading: false,
        backgroundColor: Color.fromARGB(255, 18, 19, 83),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomRight: Radius.circular(0),
            bottomLeft: Radius.circular(0),
          ),
        ),
      ),
      body: Column(
        children: [
          SizedBox(height: 15,),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: _searchController,
              onChanged: (query) {
                setState(() {
                  searchQuery = query.toLowerCase();
                });
              },
              decoration: InputDecoration(
                contentPadding: EdgeInsets.symmetric(horizontal: 10,vertical: 10),
                labelText: 'Search User',
                prefixIcon: Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();  // Clear the TextField
                    setState(() {
                      searchQuery = "";  // Clear the search query
                    });
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          SizedBox(height: 15,),
          Expanded(
            child: FutureBuilder<QuerySnapshot>(
              future: amountTypeCollection.get(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Text(
                      'No Amount Types available',
                      style: InterestTextStyle.headingSmall(color: Colors.black),
                    ),
                  );
                }

                // Create a list of tabs from Firestore data
                List<Widget> tabs = snapshot.data!.docs.map((doc) {
                  return Tab(text: doc['amount']);
                }).toList();

                return DefaultTabController(
                  length: snapshot.data!.docs.length,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal:20),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Color.fromARGB(255, 18, 19, 83),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: TabBar(
                            tabAlignment: TabAlignment.start,
                            dividerColor: Colors.white,
                            labelStyle:
                            InterestTextStyle.headingMedium(color: Colors.white),
                            unselectedLabelStyle:
                            InterestTextStyle.headingMedium(color: Colors.black),
                            indicatorPadding:
                            EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                            labelColor: Color.fromARGB(255, 18, 19, 83),
                            indicator: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            indicatorSize: TabBarIndicatorSize.tab,
                            unselectedLabelColor: Colors.white,
                            isScrollable: true,
                            tabs: tabs,
                          ),
                        ),
                      ),
                      Expanded(
                        child: TabBarView(
                          children: snapshot.data!.docs.map((doc) {
                            return StreamBuilder<QuerySnapshot>(
                              stream: addUserCollection
                                  .where('amountType', isEqualTo: doc['amount'])
                                  .snapshots(),
                              builder: (context, userSnapshot) {
                                if (userSnapshot.connectionState == ConnectionState.waiting) {
                                  return Center(child: CircularProgressIndicator());
                                }

                                if (!userSnapshot.hasData || userSnapshot.data!.docs.isEmpty) {
                                  return Center(
                                    child: Text('No users found for this amount type'),
                                  );
                                }

                                var users = userSnapshot.data!.docs;

                                // Filter the users based on search query
                                var filteredUsers = users.where((doc) {
                                  final data = doc.data() as Map<String, dynamic>;
                                  final username = data['username'].toLowerCase();
                                  return username.contains(searchQuery);
                                }).toList();

                                return Column(
                                  children: [
                                    SizedBox(height: 10),
                                    Expanded(
                                      child: ListView.builder(
                                        itemCount: filteredUsers.length,
                                        itemBuilder: (context, index) {
                                          final doc = filteredUsers[index];
                                          final data = doc.data() as Map<String, dynamic>;
                                          final username = data['username'];
                                          final mobile = data['mobile'];
                                          final address = data['address'];
                                          final userid = data['userId'];
                                          final amountType = data['amountType'];

                                          return GestureDetector(
                                            onTap: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) => ViewUser(
                                                    username: username,
                                                    mobile: mobile,
                                                    address: address,
                                                    userid: userid,
                                                    amountType: amountType,
                                                  ),
                                                ),
                                              );
                                            },
                                            child: Padding(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 30, vertical: 5),
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  borderRadius: BorderRadius.circular(20),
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
                                                child: Row(
                                                  mainAxisAlignment:
                                                  MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Column(
                                                      crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                      children: [
                                                        SizedBox(height: 15),
                                                        Padding(
                                                          padding:
                                                          const EdgeInsets.symmetric(
                                                              horizontal: 20),
                                                          child: Row(
                                                            children: [
                                                              Icon(Icons.person,
                                                                  size: 25,
                                                                  color: Colors.orange),
                                                              Text(
                                                                username,
                                                                style: InterestTextStyle
                                                                    .heading(
                                                                    color: Colors
                                                                        .black),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        SizedBox(height: 10),
                                                        Padding(
                                                          padding:
                                                          const EdgeInsets.symmetric(
                                                              horizontal: 20),
                                                          child: Row(
                                                            children: [
                                                              Icon(Icons.call,
                                                                  color: Color.fromARGB(
                                                                      255, 18, 19, 83),
                                                                  size: 25),
                                                              SizedBox(width: 5),
                                                              Text(
                                                                mobile,
                                                                style: InterestTextStyle
                                                                    .heading(
                                                                    color: Colors
                                                                        .black),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        SizedBox(height: 15),
                                                      ],
                                                    ),
                                                    Padding(
                                                      padding:
                                                      const EdgeInsets.only(right: 20),
                                                      child: IconButton(
                                                        icon: Icon(
                                                          Icons.delete,
                                                          color: Colors.red,
                                                          size: 25,
                                                        ),
                                                        onPressed: () {
                                                          _showDeleteConfirmationDialog(
                                                              context, userid);
                                                        },
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          }).toList(),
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
      floatingActionButton: FloatingActionButton.small(
        backgroundColor: Colors.green,
        onPressed: () {
          Navigator.pushNamed(context, '/adduser');
        },
        child: Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
      bottomNavigationBar: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: BottomNavigationBar(
              currentIndex: current_index,
              onTap: OnTapped,
              backgroundColor: Color.fromARGB(255, 18, 19, 83),
              selectedItemColor: Colors.orange,
              unselectedItemColor: Colors.white,
              type: BottomNavigationBarType.fixed,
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
              height: 3,
              color: Color.fromARGB(255, 18, 19, 83),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmationDialog(BuildContext context, String userId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text("Delete User"),
        content: Text("Are you sure you want to delete this user?"),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
            child: Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              await deleteUserData(userId);
              Navigator.pop(context);
              setState(() {}); // Refresh the UI after deletion
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: Text("Delete"),
          ),
        ],
      ),
    );
  }

  Future<void> deleteUserData(String userId) async {
    WriteBatch batch = FirebaseFirestore.instance.batch();

    try {
      // AddUser collection
      QuerySnapshot addUserSnapshot = await FirebaseFirestore.instance
          .collection('JF(AddUser)')
          .where('userId', isEqualTo: userId)
          .get();

      for (QueryDocumentSnapshot doc in addUserSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // MonthlyPayment collection
      QuerySnapshot monthlyPaymentSnapshot = await FirebaseFirestore.instance
          .collection('JF(MonthlyPayment)')
          .where('userId', isEqualTo: userId)
          .get();

      for (QueryDocumentSnapshot doc in monthlyPaymentSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // Commit batch operation
      await batch.commit();

      print('User data deleted successfully in batch.');
    } catch (e) {
      print('Error deleting user data in batch: $e');
    }
  }
}



class box extends StatelessWidget {
  final String username;
  final String phone;

  const box({
    super.key,
    required this.username,
    required this.phone,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, InterestRoutes.viewuser);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: SizedBox(
          width: double.infinity,
          child: Card(
            color: Colors.orange,
            shadowColor: Colors.red,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: 10,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.person,
                      size: 25,
                      color: Colors.white,
                    ),
                    Text(
                      "${username}",
                      style: InterestTextStyle.heading(color: Colors.white),
                    ),
                  ],
                ),
                SizedBox(
                  height: 10,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.call,
                      color: Colors.white,
                      size: 25,
                    ),
                    SizedBox(
                      width: 5,
                    ),
                    Text(
                      '$phone',
                      style: InterestTextStyle.heading(color: Colors.white),
                    ),
                  ],
                ),
                SizedBox(
                  height: 10,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
