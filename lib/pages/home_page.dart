import 'package:flutter/material.dart';
import 'income_page.dart';
import 'outcome_page.dart';
import 'count_page.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  int selectedIndex = 1;

  final List<Widget> pages = [
    IncomePage(),
    OutcomePage(),
    CountPage(),
    ProfilePage(),
  ];

  void onTap(int index){
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context){

    return Scaffold(

      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: const Text(
          "inout.come",
          style: TextStyle(color: Colors.black),
        ),
        centerTitle: true,
      ),

      body: pages[selectedIndex],

      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFFFFF8E7),
        currentIndex: selectedIndex,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.black,
        onTap: onTap,

        items: const [

          BottomNavigationBarItem(
            icon: Icon(Icons.arrow_downward),
            label: "Income",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.arrow_upward),
            label: "Outcome",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.calculate),
            label: "Count",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profile",
          ),

        ],
      ),
    );
  }
}