import 'package:flutter/material.dart';
import '../models/car.dart';
import '../services/storage_service.dart';

class CarProvider extends ChangeNotifier {
  final String keyName = "cars_list";
  List<Car> _cars = [];

  List<Car> get cars => _cars;

  Future<void> loadCars() async {
    final data = await StorageService.loadList(keyName);
    _cars = data.map((e) => Car.fromJson(e)).toList();
    notifyListeners();
  }

  Future<void> addCar(Car car) async {
    _cars.add(car);
    await _save();
  }

  Future<void> deleteCar(String id) async {
    _cars.removeWhere((c) => c.id == id);
    await _save();
  }

  Future<void> updateCar(Car updatedCar) async {
    final index = _cars.indexWhere((c) => c.id == updatedCar.id);
    if (index != -1) {
      _cars[index] = updatedCar;
      await _save();
    }
  }

  Future<void> _save() async {
    await StorageService.saveList(
      keyName,
      _cars.map((e) => e.toJson()).toList(),
    );
    notifyListeners();
  }
}
