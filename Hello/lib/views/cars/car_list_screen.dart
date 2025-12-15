import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/car_provider.dart';
import '../../providers/contract_provider.dart';
import '../../models/car.dart';
import 'add_car_screen.dart';

class CarListScreen extends StatefulWidget {
  const CarListScreen({super.key});

  @override
  State<CarListScreen> createState() => _CarListScreenState();
}

class _CarListScreenState extends State<CarListScreen> {
  String searchTerm = "";
  String statusFilter = "all"; // all, available, rented
  bool isLoading = true;
  DateTime? selectedDate; // <-- new

  @override
  void initState() {
    super.initState();
    _loadCars();
  }

  Future<void> _loadCars() async {
    final carProvider = Provider.of<CarProvider>(context, listen: false);
    final contractProvider =
        Provider.of<ContractProvider>(context, listen: false);

    await carProvider.loadCars();
    await contractProvider.loadContracts();
    setState(() => isLoading = false);
  }

  Future<void> _deleteCar(String id) async {
    final carProvider = Provider.of<CarProvider>(context, listen: false);
    await carProvider.deleteCar(id);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Car deleted successfully")),
    );
  }

  // Check if car is available for the selected date
  bool isCarAvailableOnDate(
      Car car, ContractProvider contractProvider, DateTime date) {
    for (final contract in contractProvider.contracts) {
      if (contract.carId == car.id && contract.status == "active") {
        final start = DateTime.parse(contract.startDate);
        final end = DateTime.parse(contract.endDate);
        if (!date.isBefore(start) && !date.isAfter(end)) {
          return false; // Car is rented on that date
        }
      }
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final carProvider = Provider.of<CarProvider>(context);
    final contractProvider = Provider.of<ContractProvider>(context);
    final cars = carProvider.cars;

    final filteredCars = cars.where((car) {
      final matchesSearch =
          car.brand.toLowerCase().contains(searchTerm.toLowerCase()) ||
              car.model.toLowerCase().contains(searchTerm.toLowerCase());

      bool available;
      if (selectedDate != null) {
        available = isCarAvailableOnDate(car, contractProvider, selectedDate!);
      } else {
        available = isCarAvailableOnDate(car, contractProvider, DateTime.now());
      }

      final matchesStatus = statusFilter == "all" ||
          (statusFilter == "available" && available) ||
          (statusFilter == "rented" && !available);

      return matchesSearch && matchesStatus;
    }).toList();

    Color getStatusColor(bool available) =>
        available ? Colors.green[100]! : Colors.orange[100]!;

    Color getStatusTextColor(bool available) =>
        available ? Colors.green[700]! : Colors.orange[700]!;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Header + Search + Filters
                Container(
                  padding: const EdgeInsets.fromLTRB(24, 48, 24, 16),
                  color: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Cars",
                        style: TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        onChanged: (value) =>
                            setState(() => searchTerm = value),
                        decoration: InputDecoration(
                          hintText: "Search by brand or model...",
                          prefixIcon:
                              const Icon(Icons.search, color: Colors.grey),
                          filled: true,
                          fillColor: const Color(0xFFF3F4F6),
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 0),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Date picker
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              selectedDate == null
                                  ? "Select date to check availability"
                                  : "Selected date: ${selectedDate!.toLocal().toString().split(' ')[0]}",
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: selectedDate ?? DateTime.now(),
                                firstDate: DateTime.now(),
                                lastDate: DateTime(2100),
                              );
                              if (date != null) {
                                setState(() => selectedDate = date);
                              }
                            },
                            child: const Text("Pick Date"),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children:
                              ["all", "available", "rented"].map((status) {
                            final isSelected = statusFilter == status;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => statusFilter = status),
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
                                    status[0].toUpperCase() +
                                        status.substring(1),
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

                // Car List
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: filteredCars.isEmpty
                        ? const Center(
                            child: Text(
                              "No cars found",
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView.builder(
                            itemCount: filteredCars.length,
                            itemBuilder: (context, index) {
                              final car = filteredCars[index];
                              final available = selectedDate != null
                                  ? isCarAvailableOnDate(
                                      car, contractProvider, selectedDate!)
                                  : isCarAvailableOnDate(
                                      car, contractProvider, DateTime.now());

                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                      color: const Color(0xFFE5E7EB)),
                                  boxShadow: const [
                                    BoxShadow(
                                        color: Colors.black12,
                                        blurRadius: 6,
                                        offset: Offset(0, 3))
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(20),
                                        bottomLeft: Radius.circular(20),
                                      ),
                                      child: Image.network(
                                        car.imageUrl.isNotEmpty
                                            ? car.imageUrl
                                            : "https://cdn-icons-png.flaticon.com/512/743/743007.png",
                                        width: 110,
                                        height: 90,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) =>
                                                Image.network(
                                          "https://cdn-icons-png.flaticon.com/512/743/743007.png",
                                          width: 110,
                                          height: 90,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.all(12),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(
                                                  "${car.brand} ${car.model}",
                                                  style: const TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.bold),
                                                ),
                                                Container(
                                                  padding: const EdgeInsets
                                                          .symmetric(
                                                      vertical: 2,
                                                      horizontal: 8),
                                                  decoration: BoxDecoration(
                                                    color: getStatusColor(
                                                        available),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                  ),
                                                  child: Text(
                                                    available
                                                        ? "Available"
                                                        : "Rented",
                                                    style: TextStyle(
                                                        fontSize: 12,
                                                        color:
                                                            getStatusTextColor(
                                                                available)),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              "Year: ${car.year}",
                                              style:
                                                  const TextStyle(fontSize: 13),
                                            ),
                                            const SizedBox(height: 8),
                                            Align(
                                              alignment: Alignment.centerRight,
                                              child: IconButton(
                                                icon: const Icon(Icons.delete,
                                                    color: Colors.red),
                                                onPressed: () =>
                                                    _deleteCar(car.id),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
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
            MaterialPageRoute(builder: (_) => const AddCarScreen()),
          );
        },
        backgroundColor: const Color(0xFFF97316),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
