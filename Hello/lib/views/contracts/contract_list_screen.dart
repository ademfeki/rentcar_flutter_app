import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/contract_provider.dart';
import '../../providers/car_provider.dart';
import '../../providers/client_provider.dart';
import '../../models/contract.dart';
import '../../models/car.dart';
import '../../models/client.dart';
import 'ContractDetailsScreen.dart';
import 'add_contract_screen.dart';

class ContractListScreen extends StatefulWidget {
  const ContractListScreen({super.key});

  @override
  State<ContractListScreen> createState() => _ContractListScreenState();
}

class _ContractListScreenState extends State<ContractListScreen> {
  String searchTerm = "";
  String statusFilter = "all"; // all, active, completed, canceled

  @override
  void initState() {
    super.initState();
    // Load data from providers
    Provider.of<ContractProvider>(context, listen: false).loadContracts();
    Provider.of<CarProvider>(context, listen: false).loadCars();
    Provider.of<ClientProvider>(context, listen: false).loadClients();
  }

  Color getStatusColor(String status) => status == "active"
      ? Colors.green[100]!
      : status == "completed"
          ? Colors.blue[100]!
          : Colors.grey[200]!;

  Color getStatusTextColor(String status) => status == "active"
      ? Colors.green[700]!
      : status == "completed"
          ? Colors.blue[700]!
          : Colors.grey[700]!;

  String formatDate(String dateTime) {
    return dateTime.split("T")[0]; // only YYYY-MM-DD
  }

  @override
  Widget build(BuildContext context) {
    final contractProvider = Provider.of<ContractProvider>(context);
    final carProvider = Provider.of<CarProvider>(context);
    final clientProvider = Provider.of<ClientProvider>(context);

    // Filter contracts with valid cars and clients
    final contracts = contractProvider.contracts.where((contract) {
      final car = carProvider.cars
          .cast<Car?>()
          .firstWhere((c) => c!.id == contract.carId, orElse: () => null);
      if (car == null) return false;

      final client = clientProvider.clients
          .cast<Client?>()
          .firstWhere((cl) => cl!.id == contract.clientId, orElse: () => null);
      if (client == null) return false;

      // Filter by search
      final matchesSearch = searchTerm.isEmpty ||
          ("${car.brand.toLowerCase()} ${car.model.toLowerCase()}")
              .contains(searchTerm.toLowerCase()) ||
          client.fullName.toLowerCase().contains(searchTerm.toLowerCase());

      // Filter by status
      final matchesStatus =
          statusFilter == "all" || contract.status == statusFilter;

      return matchesSearch && matchesStatus;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: const Text("Contracts"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: Column(
        children: [
          // Search + Filter
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              children: [
                TextField(
                  onChanged: (value) => setState(() => searchTerm = value),
                  decoration: InputDecoration(
                    hintText: "Search by car or client...",
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    filled: true,
                    fillColor: const Color(0xFFF3F4F6),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ["all", "active", "completed", "canceled"]
                        .map((status) {
                      final isSelected = statusFilter == status;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => setState(() => statusFilter = status),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 16),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFFF97316)
                                  : const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              status[0].toUpperCase() + status.substring(1),
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF374151),
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          // Contract List
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: contracts.isEmpty
                  ? const Center(
                      child: Text(
                        "No contracts found",
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: contracts.length,
                      itemBuilder: (context, index) {
                        final contract = contracts[index];

                        final car = carProvider.cars.cast<Car?>().firstWhere(
                            (c) => c!.id == contract.carId,
                            orElse: () => null);
                        final client = clientProvider.clients
                            .cast<Client?>()
                            .firstWhere((cl) => cl!.id == contract.clientId,
                                orElse: () => null);

                        if (car == null || client == null)
                          return const SizedBox();

                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ContractDetailsScreen(
                                    contract: contract,
                                    car: car,
                                    client: client),
                              ),
                            );
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border:
                                  Border.all(color: const Color(0xFFE5E7EB)),
                              boxShadow: const [
                                BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 6,
                                    offset: Offset(0, 3))
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Car & Client + Status
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "${car.brand} ${car.model}",
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          client.fullName,
                                          style: const TextStyle(
                                              fontSize: 14, color: Colors.grey),
                                        ),
                                      ],
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 2, horizontal: 8),
                                      decoration: BoxDecoration(
                                        color: getStatusColor(contract.status),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        contract.status,
                                        style: TextStyle(
                                            color: getStatusTextColor(
                                                contract.status),
                                            fontSize: 12),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                // Dates & Deposit
                                Row(
                                  children: [
                                    const Icon(Icons.calendar_today,
                                        size: 16, color: Colors.grey),
                                    const SizedBox(width: 6),
                                    Text(
                                      "${formatDate(contract.startDate)} → ${formatDate(contract.endDate)}",
                                      style: const TextStyle(
                                          fontSize: 13, color: Colors.black87),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(Icons.attach_money,
                                        size: 16, color: Colors.orange),
                                    const SizedBox(width: 6),
                                    Text(
                                      "${contract.deposit}",
                                      style: const TextStyle(
                                          fontSize: 13, color: Colors.orange),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddContractScreen()),
          );
        },
        backgroundColor: const Color(0xFFF97316),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
