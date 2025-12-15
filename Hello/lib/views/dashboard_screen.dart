import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/car_provider.dart';
import '../providers/client_provider.dart';
import '../providers/contract_provider.dart';
import '../views/cars/add_car_screen.dart';
import '../views/contracts/add_contract_screen.dart';
import '../models/car.dart';
import '../models/client.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cars = Provider.of<CarProvider>(context).cars;
    final clients = Provider.of<ClientProvider>(context).clients;
    final contracts = Provider.of<ContractProvider>(context).contracts;

    final today = DateTime.now();

    // Helper to check if car is rented today
    bool isRentedToday(Car car) {
      for (var contract in contracts) {
        if (contract.carId == car.id && contract.status == "active") {
          final start = DateTime.parse(contract.startDate);
          final end = DateTime.parse(contract.endDate);
          if (!today.isBefore(start) && !today.isAfter(end)) {
            return true;
          }
        }
      }
      return false;
    }

    final totalCars = cars.length;
    final rentedCars = cars.where(isRentedToday).length;
    final availableCars = totalCars - rentedCars;
    final totalClients = clients.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          "Dashboard",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ✅ STATISTICS
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            children: [
              _statCard(
                  "Total Cars", totalCars, Icons.directions_car, Colors.blue),
              _statCard("Available Today", availableCars, Icons.check_circle,
                  Colors.green),
              _statCard(
                  "Rented Today", rentedCars, Icons.cancel, Colors.orange),
              _statCard("Clients", totalClients, Icons.people, Colors.purple),
            ],
          ),
          const SizedBox(height: 32),

          // ✅ QUICK ACTIONS
          const Text(
            "Quick Actions",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 14),

          _quickButton(
            title: "Add New Car",
            icon: Icons.add_circle_outline,
            color: Colors.blue,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddCarScreen()),
              );
            },
          ),
          const SizedBox(height: 12),

          _quickButton(
            title: "Add New Client",
            icon: Icons.person_add_alt_1,
            color: Colors.green,
            onTap: () {},
          ),
          const SizedBox(height: 12),

          _quickButton(
            title: "Create Contract",
            icon: Icons.description_outlined,
            color: Colors.orange,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddContractScreen()),
              );
            },
          ),
          const SizedBox(height: 32),

          // ✅ RECENT CONTRACTS
          const Text(
            "Recent Contracts",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 14),

          if (contracts.isEmpty)
            const Center(
              child: Text(
                "No contracts yet",
                style: TextStyle(color: Colors.grey),
              ),
            ),

          ...contracts.take(2).map((contract) {
            Car? car;
            try {
              car = cars.firstWhere((c) => c.id == contract.carId);
            } catch (e) {
              car = null;
            }

            Client? client;
            try {
              client = clients.firstWhere((cl) => cl.id == contract.clientId);
            } catch (e) {
              client = null;
            }

            final active = contract.status.toLowerCase() == "active";

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${car?.brand ?? 'Unknown Car'} - ${client?.fullName ?? 'Unknown Client'}",
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: active
                              ? Colors.green.shade100
                              : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          contract.status,
                          style: TextStyle(
                            fontSize: 12,
                            color: active
                                ? Colors.green.shade800
                                : Colors.grey.shade700,
                          ),
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Car ID: ${contract.carId}",
                    style: const TextStyle(fontSize: 13),
                  ),
                  Text(
                    "Client ID: ${contract.clientId}",
                    style: const TextStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${contract.startDate} → ${contract.endDate}",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  // ✅ STAT CARD WIDGET
  Widget _statCard(String title, int value, IconData icon, Color mainColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: mainColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: mainColor),
          ),
          const Spacer(),
          Text(
            "$value",
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }

  // ✅ QUICK ACTION BUTTON
  Widget _quickButton({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      height: 54,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.white),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const Icon(color: Colors.white, Icons.arrow_forward, size: 18),
          ],
        ),
      ),
    );
  }
}
