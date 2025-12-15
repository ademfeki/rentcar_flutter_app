import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/contract.dart';
import '../../models/car.dart';
import '../../models/client.dart';
import '../../providers/contract_provider.dart';

class ContractDetailsScreen extends StatelessWidget {
  final Contract contract;
  final Car car;
  final Client client;

  const ContractDetailsScreen({
    super.key,
    required this.contract,
    required this.car,
    required this.client,
  });

  Color getStatusColor(String status) =>
      status == "active" ? Colors.green.shade100 : Colors.grey.shade200;

  Color getStatusTextColor(String status) =>
      status == "active" ? Colors.green.shade700 : Colors.grey.shade700;

  @override
  Widget build(BuildContext context) {
    final rentalDays = DateTime.parse(contract.endDate)
        .difference(DateTime.parse(contract.startDate))
        .inDays;

    final totalPrice = rentalDays * car.pricePerDay;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: const Text("Contract Details"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Status
            Align(
              alignment: Alignment.topRight,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: getStatusColor(contract.status),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  contract.status,
                  style: TextStyle(
                    color: getStatusTextColor(contract.status),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Car Info
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Car Information",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text("Vehicle: ${car.brand} ${car.model}"),
                  Text("Year: ${car.year}"),
                  Text("Price per Day: \$${car.pricePerDay}"),
                ],
              ),
            ),

            // Client Info
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Client Information",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text("Name: ${client.fullName}"),
                  Text("CIN: ${client.cin}"),
                  Text("Phone: ${client.phone}"),
                  Text("Address: ${client.address}"),
                ],
              ),
            ),

            // Contract Period
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Contract Period",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text("Start Date: ${contract.startDate}"),
                  Text("End Date: ${contract.endDate}"),
                ],
              ),
            ),

            // Total Price
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.orange, Colors.deepOrange],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Total Price",
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white70)),
                  const SizedBox(height: 8),
                  Text("\$${totalPrice.toStringAsFixed(2)}",
                      style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                  Text("$rentalDays days rental",
                      style:
                          const TextStyle(fontSize: 14, color: Colors.white70)),
                ],
              ),
            ),

            // End Contract Button
            if (contract.status == "active")
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black87,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () {
                  Provider.of<ContractProvider>(context, listen: false)
                      .updateContractStatus(contract.id, "completed");

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text("Contract marked as completed")),
                  );

                  Navigator.pop(context);
                },
                child: const Text("End Contract"),
              ),
          ],
        ),
      ),
    );
  }
}
