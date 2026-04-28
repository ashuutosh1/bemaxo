import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        onDestinationSelected: (index) {
          switch (index) {
            case 0: context.go('/feed');
            case 1: context.go('/search');
            case 2: context.go('/create');
            case 3: context.go('/notifications');
            case 4: context.go('/profile');
          }
        },
        selectedIndex: _selectedIndex(context),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined),         selectedIcon: Icon(Icons.home),         label: 'Home'),
          NavigationDestination(icon: Icon(Icons.search),                selectedIcon: Icon(Icons.search),       label: 'Search'),
          NavigationDestination(icon: Icon(Icons.add_box_outlined),      selectedIcon: Icon(Icons.add_box),      label: 'Create'),
          NavigationDestination(icon: Icon(Icons.notifications_outlined), selectedIcon: Icon(Icons.notifications), label: 'Activity'),
          NavigationDestination(icon: Icon(Icons.person_outline),        selectedIcon: Icon(Icons.person),       label: 'Profile'),
        ],
      ),
    );
  }

  int _selectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/feed'))          return 0;
    if (location.startsWith('/search'))        return 1;
    if (location.startsWith('/create'))        return 2;
    if (location.startsWith('/notifications')) return 3;
    if (location.startsWith('/profile'))       return 4;
    return 0;
  }
}