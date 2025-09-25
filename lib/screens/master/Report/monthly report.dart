import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../route/routes.dart';
import '../../../style/textstyle.dart';
import 'monthlyreportover.dart';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../route/routes.dart';
import '../../../style/textstyle.dart';
import 'monthlyreportover.dart';

class MonthlyReport extends StatefulWidget {
  const MonthlyReport({super.key});

  @override
  State<MonthlyReport> createState() => _MonthlyReportState();
}

class _MonthlyReportState extends State<MonthlyReport> {
  int selectedMonth = DateTime.now().month;
  String selectedYear = '2024'; // Default selected year
  final List<String> year = ['2024', '2025', '2026']; // Available years
  final List<String> monthNames = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  @override
  void initState() {
    super.initState();
    _loadSelectedMonth();
    _loadSelectedYear();
  }

  // Load the selected month from SharedPreferences
  Future<void> _loadSelectedMonth() async {
    final prefs = await SharedPreferences.getInstance();
    final storedMonth = prefs.getInt('selectedMonth') ?? DateTime.now().month;
    setState(() {
      selectedMonth = storedMonth;
    });
  }

  // Load the selected year from SharedPreferences
  Future<void> _loadSelectedYear() async {
    final prefs = await SharedPreferences.getInstance();
    final storedYear = prefs.getString('selectedYear') ?? '2024';
    setState(() {
      selectedYear = storedYear;
    });
  }

  // Save the selected month to SharedPreferences
  Future<void> _saveSelectedMonth(int month) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('selectedMonth', month);
  }

  // Save the selected year to SharedPreferences
  Future<void> _saveSelectedYear(String year) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selectedYear', year);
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
          icon: const Icon(
            Icons.arrow_back_ios,
            color: Colors.white,
          ),
        ),
        title: Text(
          'Monthly Report',
          style: InterestTextStyle.headingLarge(color: Colors.white),
        ),
        centerTitle: true,
        toolbarHeight: 50,
        automaticallyImplyLeading: false,
        backgroundColor: Color.fromARGB(255, 18, 19, 83),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomRight: Radius.circular(30),
            bottomLeft: Radius.circular(30),
          ),
        ),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: DropdownButton<String>(
              value: selectedYear,
              onChanged: (String? newYear) {
                setState(() {
                  selectedYear = newYear!;
                });
                _saveSelectedYear(selectedYear); // Save the selected year
              },
              items: year.map<DropdownMenuItem<String>>((String year) {
                return DropdownMenuItem<String>(
                  value: year,
                  child: Text(year),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(40),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: 12,
              itemBuilder: (BuildContext context, int index) {
                final int month = index + 1; // Months are 1-based
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedMonth = month;
                    });
                    _saveSelectedMonth(month); // Save the selected month
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => OverAllMonthlyReport(
                          selectedMonth: month.toString(),
                          selectedYear: selectedYear, // Pass the selected year
                        ),
                      ),
                    );
                  },
                  child: Card(
                    elevation: 3,
                    color: selectedMonth == month
                        ? Color.fromARGB(255, 18, 19, 83)
                        : Colors.white,
                    child: Center(
                      child: Text(
                        monthNames[index],
                        style: TextStyle(
                          fontSize: 16,
                          color: selectedMonth == month
                              ? Colors.white
                              : Colors.black,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// class MonthlyReport extends StatefulWidget {
//   const MonthlyReport({super.key});
//
//   @override
//   State<MonthlyReport> createState() => _MonthlyReportState();
// }
//
// class _MonthlyReportState extends State<MonthlyReport> {
//   int selectedMonth = DateTime.now().month;
//   final List<String>year=['2024','2025','2026'];
//   final List<String> monthNames = [
//     'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
//     'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
//   ];
//
//   @override
//   void initState() {
//     super.initState();
//     _loadSelectedMonth();
//   }
//
//   // Load the selected month from SharedPreferences
//   Future<void> _loadSelectedMonth() async {
//     final prefs = await SharedPreferences.getInstance();
//     final storedMonth = prefs.getInt('selectedMonth') ?? DateTime.now().month;
//     setState(() {
//       selectedMonth = storedMonth;
//     });
//   }
//
//   // Save the selected month to SharedPreferences
//   Future<void> _saveSelectedMonth(int month) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setInt('selectedMonth', month);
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
//             Navigator.pushNamed(context, InterestRoutes.dashboard);
//           },
//           icon: const Icon(
//             Icons.arrow_back_ios,
//             color: Colors.white,
//           ),
//         ),
//         title: Text(
//           'Monthly Report',
//           style: InterestTextStyle.headingLarge(color: Colors.white),
//         ),
//         centerTitle: true,
//         toolbarHeight: 50,
//         automaticallyImplyLeading: false,
//         backgroundColor:Color.fromARGB(255, 18, 19, 83),
//         shape: const RoundedRectangleBorder(
//           borderRadius: BorderRadius.only(
//             bottomRight: Radius.circular(30),
//             bottomLeft: Radius.circular(30),
//           ),
//         ),
//       ),
//       body: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           const SizedBox(height: 10),
//           Expanded(
//             child: GridView.builder(
//               padding: const EdgeInsets.all(40),
//               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 3,
//                 crossAxisSpacing: 10,
//                 mainAxisSpacing: 10,
//               ),
//               itemCount: 12,
//               itemBuilder: (BuildContext context, int index) {
//                 final int month = index + 1; // Months are 1-based
//                 return GestureDetector(
//                   onTap: () {
//                     setState(() {
//                       selectedMonth = month;
//                     });
//                     _saveSelectedMonth(month); // Save the selected month
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => OverAllMonthlyReport(selectedMonth: month.toString()),
//                       ),
//                     );
//                   },
//                   child: Card(
//                     elevation: 3,
//
//                     color: selectedMonth == month ?Color.fromARGB(255, 18, 19, 83) : Colors.white,
//                     child: Center(
//                       child: Text(
//                         monthNames[index],
//                         style: TextStyle(
//                           fontSize: 16,
//                           color: selectedMonth == month
//                               ? Colors.white
//                               : Colors.black,
//                         ),
//                       ),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
// }
