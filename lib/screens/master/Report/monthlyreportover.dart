import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';  // Import the intl package for date formatting
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import '../../../route/routes.dart';
import '../../../style/textstyle.dart';
import 'package:pdf/widgets.dart' as pw;


class OverAllMonthlyReport extends StatefulWidget {
  final String selectedMonth;
  final String selectedYear;// Month passed as a string (e.g., "Jan", "Feb")
  const OverAllMonthlyReport({super.key, required this.selectedMonth, required this.selectedYear});

  @override
  State<OverAllMonthlyReport> createState() => _OverAllMonthlyReportState();
}

class _OverAllMonthlyReportState extends State<OverAllMonthlyReport> {
  late int selectedMonth;
  late int selectedYear;
//  int selectedYear = DateTime.now().year;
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

  Future<void> _generateAndDownloadPDF(List<MonthlyReportData> reportData) async {
    final imageData = await rootBundle.load('assets/images/bglogo1.png');
    final image = pw.MemoryImage(imageData.buffer.asUint8List());

    // Load Noto Sans Tamil font
    final tamilFont = pw.Font.ttf(
        await rootBundle.load('assets/fonts/NotoSansTamil-Regular.ttf'));

    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            // Header
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Center(child: pw.Image(image, height: 100)), // Adjust the image size
                pw.Center(
                  child: pw.Text(
                    'Jeeva Micro Finance',
                    style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
                  ),
                ),
                pw.Center(
                  child: pw.Text(
                    'Monthly Report',
                    style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Month & Year: ${monthNames[selectedMonth - 1]},$selectedYear',
                      style: pw.TextStyle(fontSize: 16),
                    ),
                    pw.Text(
                      'Amount Type: $selectedAmountType',
                      style: pw.TextStyle(fontSize: 16),
                    ),
                  ]
                ),

                pw.SizedBox(height: 20),
              ],
            ),

            // Table Data
            pw.Table.fromTextArray(
              headers: ['S.No.', 'Date', 'Name', 'Amount'],
              data: reportData.map((data) {
                return [
                  reportData.indexOf(data) + 1,
                  DateFormat('dd MMM yyyy').format(data.timestamp.toDate()),
                  data.description,
                  '\$${data.amount}',
                ];
              }).toList(),
              border: pw.TableBorder.all(color: PdfColors.orange400),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              cellStyle: pw.TextStyle(fontSize: 14),
              headerDecoration: pw.BoxDecoration(color: PdfColors.orange300),
              cellAlignment: pw.Alignment.centerLeft,
              columnWidths: {
                0: pw.FixedColumnWidth(50),
                1: pw.FixedColumnWidth(100),
                2: pw.FixedColumnWidth(150),
                3: pw.FixedColumnWidth(80),
              },
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }


  // Share Functionality
  Future<void> _shareReport(List<MonthlyReportData> reportData) async {
    // Generate PDF document
    final imageData = await rootBundle.load('assets/images/bglogo1.png');
    final image = pw.MemoryImage(imageData.buffer.asUint8List());

    // Load Noto Sans Tamil font
    final tamilFont = pw.Font.ttf(
        await rootBundle.load('assets/fonts/NotoSansTamil-Regular.ttf'));


    final pdf = pw.Document();


    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            // Header
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Center(child: pw.Image(image, height: 100)), // Adjust the image size
                pw.Center(
                  child: pw.Text(
                    'Jeeva Micro Finance',
                    style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
                  ),
                ),
                pw.Center(
                  child: pw.Text(
                    'Monthly Report',
                    style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'Month & Year: ${monthNames[selectedMonth - 1]},$selectedYear',
                        style: pw.TextStyle(fontSize: 16),
                      ),
                      pw.Text(
                        'Amount Type: $selectedAmountType',
                        style: pw.TextStyle(fontSize: 16),
                      ),
                    ]
                ),

                pw.SizedBox(height: 20),
              ],
            ),

            // Table Data
            pw.Table.fromTextArray(
              headers: ['S.No.', 'Date', 'Name', 'Amount'],
              data: reportData.map((data) {
                return [
                  reportData.indexOf(data) + 1,
                  DateFormat('dd MMM yyyy').format(data.timestamp.toDate()),
                  data.description,
                  '\$${data.amount}',
                ];
              }).toList(),
              border: pw.TableBorder.all(color: PdfColors.orange400),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              cellStyle: pw.TextStyle(fontSize: 14),
              headerDecoration: pw.BoxDecoration(color: PdfColors.orange300),
              cellAlignment: pw.Alignment.centerLeft,
              columnWidths: {
                0: pw.FixedColumnWidth(50),
                1: pw.FixedColumnWidth(100),
                2: pw.FixedColumnWidth(150),
                3: pw.FixedColumnWidth(80),
              },
            ),
          ];
        },
      ),
    );

    // Convert the PDF to a byte array
    final pdfBytes = await pdf.save();

    // Share the PDF using the share_plus package
    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'Monthly_Sales_Report.pdf',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: () {
              if (selectedAmountType != null) {
                // Fetch report data from the database before passing it to sharing functionality
                _reportService.getMonthlyReportData(selectedMonth, selectedYear, selectedAmountType!).then((reportData) {
                  if (reportData.isNotEmpty) {
                    _shareReport(reportData);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('No data available for this month.')));
                  }
                });
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please select an amount type first.')));
              }
            },
            icon: Icon(
              Icons.share,
              color: Colors.white,
            ),
          ),
          // Download Button
          IconButton(
            onPressed: () {
              if (selectedAmountType != null) {
                // Fetch report data from the database before passing it to PDF generation
                _reportService.getMonthlyReportData(selectedMonth, selectedYear, selectedAmountType!).then((reportData) {
                  if (reportData.isNotEmpty) {
                    _generateAndDownloadPDF(reportData);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('No data available for this month.')));
                  }
                });
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please select an amount type first.')));
              }
            },
            icon: Icon(
              Icons.download,
              color: Colors.white,
            ),
          ),
          // Share Button

        ],
        leadingWidth: 80,
        leading: IconButton(
          onPressed: () {
            Navigator.pushNamed(context, InterestRoutes.report);
          },
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
        ),
        title: Text('Monthly Report', style: InterestTextStyle.headingLarge(color: Colors.white)),
        centerTitle: true,
        toolbarHeight: 60,
        automaticallyImplyLeading: false,
        backgroundColor:Color.fromARGB(255, 18, 19, 83),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(bottomRight: Radius.circular(30), bottomLeft: Radius.circular(30)),
        ),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: 20),
          Text('Selected Month & Year: ${monthNames[selectedMonth - 1]} , $selectedYear', style: InterestTextStyle.titleLarge(color: Colors.black)),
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
              future: selectedAmountType == null
                  ? Future.value([])
                  : _reportService.getMonthlyReportData(selectedMonth, selectedYear, selectedAmountType!),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No data available for this month.'));
                } else {
                  final reportData = snapshot.data!;
                  return SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Column(
                          children: [
                            DataTable(
                              headingRowColor: MaterialStateProperty.all(Color.fromARGB(255, 18, 19, 83)),
                              border: TableBorder.all(color: Color.fromARGB(255, 18, 19, 83),),
                              columns:  [
                                DataColumn(label: Text('S.No',
                                  style: InterestTextStyle.titleLarge(color: Colors.white),)),
                                DataColumn(label: Text('Date',
                                  style: InterestTextStyle.titleLarge(color: Colors.white),)),
                                DataColumn(label: Text('Name',
                                  style: InterestTextStyle.titleLarge(color: Colors.white),)),
                                DataColumn(label: Text('Amount',
                                  style: InterestTextStyle.titleLarge(color: Colors.white),)),
                              ],
                              rows: [
                                for (int i = 0; i < reportData.length; i++)
                                  DataRow(
                                      cells: [
                                        DataCell(Text('${i + 1}',
                                            style: InterestTextStyle.titleLarge(color: Colors.black))),
                                        DataCell(Text(DateFormat('dd/MM/yyyy').format(reportData[i].timestamp.toDate()),
                                            style: InterestTextStyle.titleLarge(color: Colors.black))),
                                        DataCell(Text(reportData[i].description,
                                            style: InterestTextStyle.titleLarge(color: Colors.black))),
                                        DataCell(Text(reportData[i].amount.toString(),
                                            style: InterestTextStyle.titleLarge(color: Colors.black))),
                                      ]
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }
              },
            ),
          ),
          const SizedBox(height: 20),

        ],
      ),
    );
  }
}



class MonthlyReportData {
  final String amount;
  final String description;
  final Timestamp timestamp;
  final String amountType; // Add the amountType field

  MonthlyReportData({
    required this.amount,
    required this.description,
    required this.timestamp,
    required this.amountType,  // Include it in the constructor
  });

  factory MonthlyReportData.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MonthlyReportData(
      amount: data['amount'] ?? "0.0",
      description: data['username'] ?? '',
      timestamp: data['timestamp'] ?? Timestamp.now(),
      amountType: data['amountType'] ?? 'Unknown',  // Extract the amountType field
    );
  }
}


class MonthlyReportService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<MonthlyReportData>> getMonthlyReportData(
      int month, int year, String amountType) async {
    // Get the first and last date of the selected month
    DateTime firstDayOfMonth = DateTime(year, month, 1);
    DateTime lastDayOfMonth = DateTime(year, month + 1, 1);

    // Fetch data from the monthlypayment collection within the date range
    QuerySnapshot querySnapshot = await _firestore
        .collection('JF(MonthlyPayment)')
        .where('timestamp', isGreaterThanOrEqualTo: firstDayOfMonth)
        .where('timestamp', isLessThanOrEqualTo: lastDayOfMonth)
        .get();

// Filter by amountType after fetching the data
    var filteredDocs = querySnapshot.docs.where((doc) =>
    doc['amountType'] == amountType).toList();

    return filteredDocs.map((doc) => MonthlyReportData.fromFirestore(doc)).toList();

  }
}
