import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math';
import '../../models/contract.dart';
import '../../models/car.dart';
import '../../models/client.dart';
import '../../providers/contract_provider.dart';
import '../../providers/car_provider.dart';
import '../../providers/client_provider.dart';

class AddContractScreen extends StatefulWidget {
  const AddContractScreen({super.key});

  @override
  State<AddContractScreen> createState() => _AddContractScreenState();
}

class _AddContractScreenState extends State<AddContractScreen> {
  Car? selectedCar;
  Client? selectedClient;
  DateTime? startDate;
  DateTime? endDate;

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final carProvider = Provider.of<CarProvider>(context);
    final clientProvider = Provider.of<ClientProvider>(context);
    final contractProvider = Provider.of<ContractProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Add Contract")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Car Dropdown
              DropdownButtonFormField<Car>(
                value: selectedCar,
                hint: const Text("Select Car"),
                items: carProvider.cars
                    .map((car) => DropdownMenuItem(
                          value: car,
                          child: Text("${car.brand} ${car.model}"),
                        ))
                    .toList(),
                onChanged: (car) => setState(() => selectedCar = car),
                validator: (value) =>
                    value == null ? "Please select a car" : null,
              ),
              const SizedBox(height: 16),

              // Client Dropdown
              DropdownButtonFormField<Client>(
                value: selectedClient,
                hint: const Text("Select Client"),
                items: clientProvider.clients
                    .map((client) => DropdownMenuItem(
                          value: client,
                          child: Text(client.fullName),
                        ))
                    .toList(),
                onChanged: (client) => setState(() => selectedClient = client),
                validator: (value) =>
                    value == null ? "Please select a client" : null,
              ),
              const SizedBox(height: 16),

              // Start Date
              ListTile(
                title: Text(
                    "Start Date: ${startDate != null ? startDate!.toLocal().toString().split(' ')[0] : ''}"),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (date != null) setState(() => startDate = date);
                },
              ),
              const SizedBox(height: 8),

              // End Date
              ListTile(
                title: Text(
                    "End Date: ${endDate != null ? endDate!.toLocal().toString().split(' ')[0] : ''}"),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: startDate ?? DateTime.now(),
                    firstDate: startDate ?? DateTime.now(),
                    lastDate: DateTime(2100),
                  );
                  if (date != null) setState(() => endDate = date);
                },
              ),
              const SizedBox(height: 16),

              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    if (startDate == null || endDate == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Select dates")));
                      return;
                    }

                    if (!contractProvider.isCarAvailable(
                        selectedCar!.id, startDate!, endDate!)) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content:
                              Text("Car is already rented in this period")));
                      return;
                    }

                    final rentalDays =
                        endDate!.difference(startDate!).inDays + 1;

                    final deposit = rentalDays * selectedCar!.pricePerDay;

                    final newContract = Contract(
                      id: Random().nextInt(1000000).toString(),
                      carId: selectedCar!.id,
                      clientId: selectedClient!.id,
                      startDate: startDate!.toIso8601String(),
                      endDate: endDate!.toIso8601String(),
                      deposit: deposit,
                      status: "active",
                    );

                    await contractProvider.addContract(newContract);

                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text("Contract added successfully")));

                    Navigator.pop(context);
                  }
                },
                child: const Text("Add Contract"),
              )
            ],
          ),
        ),
      ),
    );
  }
}
