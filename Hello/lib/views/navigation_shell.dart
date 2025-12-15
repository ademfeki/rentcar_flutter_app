import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/car_provider.dart';
import '../providers/client_provider.dart';
import '../providers/contract_provider.dart';
import '../providers/user_provider.dart';

import 'dashboard_screen.dart';
import 'cars/car_list_screen.dart';
import 'clients/client_list_screen.dart';
import 'contracts/contract_list_screen.dart';
import 'login_screen.dart';

class NavigationShell extends StatefulWidget {
  final int currentIndex;
  const NavigationShell({super.key, required this.currentIndex});

  @override
  State<NavigationShell> createState() => _NavigationShellState();
}

class _NavigationShellState extends State<NavigationShell> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.currentIndex;

    // ✅ Load all data on app start
    Provider.of<CarProvider>(context, listen: false).loadCars();
    Provider.of<ClientProvider>(context, listen: false).loadClients();
    Provider.of<ContractProvider>(context, listen: false).loadContracts();
  }

  final List<Widget> _screens = const [
    DashboardScreen(),
    CarListScreen(),
    ClientListScreen(),
    ContractListScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    return Scaffold(
      body: _screens[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.orange,
        unselectedItemColor: Colors.grey[500],
        selectedFontSize: 13,
        unselectedFontSize: 12,
        showUnselectedLabels: true,
        elevation: 12,
        onTap: (value) async {
          if (value == 4) {
            // ✅ LOGOUT
            await userProvider.logout();
            if (!mounted) return;
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
              (_) => false,
            );
          } else {
            setState(() => _index = value);
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_car_outlined),
            activeIcon: Icon(Icons.directions_car),
            label: "Cars",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline),
            activeIcon: Icon(Icons.people),
            label: "Clients",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.description_outlined),
            activeIcon: Icon(Icons.description),
            label: "Contracts",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.logout_outlined),
            activeIcon: Icon(Icons.logout),
            label: "Logout",
          ),
        ],
      ),
    );
  }
}
