import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/car.dart';
import '../../providers/car_provider.dart';

class AddCarScreen extends StatefulWidget {
  const AddCarScreen({super.key});

  @override
  State<AddCarScreen> createState() => _AddCarScreenState();
}

class _AddCarScreenState extends State<AddCarScreen> {
  final _formKey = GlobalKey<FormState>();
  String brand = '';
  String model = '';
  String year = '';
  String imageUrl = '';
  double pricePerDay = 0;

  @override
  Widget build(BuildContext context) {
    final carProvider = Provider.of<CarProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Add Car")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: "Brand"),
                onChanged: (val) => brand = val,
                validator: (val) => val!.isEmpty ? "Enter brand" : null,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: "Model"),
                onChanged: (val) => model = val,
                validator: (val) => val!.isEmpty ? "Enter model" : null,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: "Year"),
                keyboardType: TextInputType.number,
                onChanged: (val) => year = val,
                validator: (val) => val!.isEmpty ? "Enter year" : null,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: "Price per Day"),
                keyboardType: TextInputType.number,
                onChanged: (val) => pricePerDay = double.tryParse(val) ?? 0,
                validator: (val) => val!.isEmpty ? "Enter price" : null,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: "Image URL"),
                onChanged: (val) => imageUrl = val,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    final newCar = Car(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      brand: brand,
                      model: model,
                      year: int.tryParse(year) ?? 0,
                      pricePerDay: pricePerDay,
                      imageUrl: imageUrl,
                    );
                    carProvider.addCar(newCar);
                    Navigator.pop(context);
                  }
                },
                child: const Text("Add Car"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
