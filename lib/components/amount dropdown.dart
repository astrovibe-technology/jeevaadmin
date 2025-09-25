import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AmountTypeDropdown extends StatefulWidget {
  final String? selectedAmountType; // Initially selected value
  final Function(String) onChanged; // Callback for value change

  AmountTypeDropdown({this.selectedAmountType, required this.onChanged});

  @override
  _AmountTypeDropdownState createState() => _AmountTypeDropdownState();
}

class _AmountTypeDropdownState extends State<AmountTypeDropdown> {
  String? _selectedAmountType;

  @override
  void initState() {
    super.initState();
    _selectedAmountType = widget.selectedAmountType;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<QuerySnapshot>(
      future: FirebaseFirestore.instance.collection('JF(AmountType)').get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return CircularProgressIndicator();
        }

        List<DropdownMenuItem<String>> amountTypeItems = snapshot.data!.docs.map((doc) {
          String amountTypeName = doc['amount'];
          return DropdownMenuItem<String>(
            value: amountTypeName,
            child: Text(amountTypeName),
          );
        }).toList();

        return DropdownButton<String>(
          value: _selectedAmountType,
          hint: Text('Select Amount Type'),
          items: amountTypeItems,
          onChanged: (String? newValue) {
            setState(() {
              _selectedAmountType = newValue;
            });
            widget.onChanged(newValue!);
          },
        );
      },
    );
  }
}
