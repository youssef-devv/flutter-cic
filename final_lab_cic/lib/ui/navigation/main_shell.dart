import 'package:flutter/material.dart';

import '../../logic/event_controller.dart';
import '../screens/bookings_screen.dart';
import '../screens/events_screen.dart';
import '../screens/overview_screen.dart';
import '../screens/sessions_screen.dart';

class MainShell extends StatefulWidget {
  final EventController controller;

  const MainShell({
    super.key,
    required this.controller,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  void _goToTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      OverviewScreen(
        controller: widget.controller,
        onSelectTab: _goToTab,
      ),
      EventsScreen(controller: widget.controller),
      SessionsScreen(controller: widget.controller),
      BookingsScreen(controller: widget.controller),
    ];

    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _currentIndex != 0) {
          _goToTab(0);
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: screens,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _goToTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Overview',
            ),
            NavigationDestination(
              icon: Icon(Icons.event_outlined),
              selectedIcon: Icon(Icons.event),
              label: 'Events',
            ),
            NavigationDestination(
              icon: Icon(Icons.schedule_outlined),
              selectedIcon: Icon(Icons.schedule),
              label: 'Sessions',
            ),
            NavigationDestination(
              icon: Icon(Icons.confirmation_number_outlined),
              selectedIcon: Icon(Icons.confirmation_number),
              label: 'Bookings',
            ),
          ],
        ),
      ),
    );
  }
}