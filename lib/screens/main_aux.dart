import 'package:flutter/material.dart';
import 'package:albedo/screens/search_page.dart';
import 'package:albedo/screens/weekprevious_page.dart';
import 'package:albedo/screens/wheaterwarning_page.dart';


import 'config_page.dart';
import 'favorites_page.dart';
import 'home_page.dart';

class MainAux extends StatefulWidget {
  final int initialIndex;

  const MainAux({super.key, this.initialIndex = 0});

  @override
  State<MainAux> createState() => _MainAuxState();
}

class _MainAuxState extends State<MainAux> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        indicatorColor: Colors.transparent,
        onDestinationSelected: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.search),
            selectedIcon: Icon(Icons.search),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Week',
          ),
          NavigationDestination(
            icon: Icon(Icons.star_outline),
            selectedIcon: Icon(Icons.star),
            label: 'Favorites',
          ),
          NavigationDestination(
            icon: Icon(Icons.warning_amber_outlined),
            selectedIcon: Icon(Icons.warning),
            label: 'Warning',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Config',
          ),
        ],
      ),
      body: const [
        HomePage(),
        SearchPage(),
        WeekpreviousPage(),
        FavoritesPage(),
        StormWarningPage(),
        ConfigPage(),
      ][_selectedIndex],
    );
  }
}