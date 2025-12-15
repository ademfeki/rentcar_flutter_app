import 'package:flutter/material.dart';
import 'navigation_shell.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Show the NavigationShell with bottom navigation
    return const NavigationShell(currentIndex: 0);
  }
}
