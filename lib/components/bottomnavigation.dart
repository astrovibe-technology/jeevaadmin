import 'package:flutter/material.dart';

class BottomNavigationItem {
  final IconData icon;
  final String title;
  final VoidCallback onPressed;

  BottomNavigationItem({
    required this.icon,
    required this.title,
    required this.onPressed,
  });
}

class BottomNavigationUI extends StatefulWidget {
  final List<BottomNavigationItem> items;
  final int initialIndex;
  final double height;
  final Color color;
  final Color buttonBackgroundColor;
  final Color backgroundColor;
  final Curve animationCurve;
  final Duration animationDuration;

  const BottomNavigationUI({
    Key? key,
    required this.items,
    this.initialIndex = 0,
    this.height = 70.0,
    this.color = Colors.orange,
    this.buttonBackgroundColor = Colors.orange,
    this.backgroundColor = Colors.transparent,
    this.animationCurve = Curves.easeInOut,
    this.animationDuration = const Duration(milliseconds: 600),
  }) : super(key: key);

  @override
  _BottomNavigationUIState createState() => _BottomNavigationUIState();
}

class _BottomNavigationUIState extends State<BottomNavigationUI> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: Color.fromARGB(255, 253, 154, 2),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(30),
          topLeft: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: widget.items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          final isSelected = _currentIndex == index;

          return GestureDetector(
            onTap: () {
              setState(() {
                _currentIndex = index;
              });
              item.onPressed();
            },
            child: AnimatedContainer(
              duration: widget.animationDuration,
              curve: widget.animationCurve,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(
                    item.icon,
                    color: isSelected ?Colors.orange : Colors.white,
                  ),
                  if (isSelected) const SizedBox(width: 8),
                  if (isSelected)
                    Text(
                      item.title,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.orange ,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
