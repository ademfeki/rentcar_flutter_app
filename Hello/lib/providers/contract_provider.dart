import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/contract.dart';

class ContractProvider extends ChangeNotifier {
  List<Contract> _contracts = [];

  List<Contract> get contracts => _contracts;

  static const String contractsKey = "app_contracts";

  // Load contracts from storage
  Future<void> loadContracts() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(contractsKey);
    if (stored != null) {
      final list = jsonDecode(stored) as List;
      _contracts = list.map((e) => Contract.fromJson(e)).toList();
    }
    notifyListeners();
  }

  // Save contracts to storage
  Future<void> _saveContracts() async {
    final prefs = await SharedPreferences.getInstance();
    final list = _contracts.map((c) => c.toJson()).toList();
    await prefs.setString(contractsKey, jsonEncode(list));
  }

  // Add new contract
  Future<void> addContract(Contract contract) async {
    _contracts.add(contract);
    await _saveContracts();
    notifyListeners();
  }

  // Update contract status
  Future<void> updateContractStatus(String contractId, String status) async {
    final index = _contracts.indexWhere((c) => c.id == contractId);
    if (index != -1) {
      _contracts[index] = _contracts[index].copyWith(status: status);
      await _saveContracts();
      notifyListeners();
    }
  }

  // Check if car is available for a period
  bool isCarAvailable(String carId, DateTime start, DateTime end) {
    for (var c in _contracts) {
      if (c.carId != carId) continue;

      final existingStart = DateTime.parse(c.startDate);
      final existingEnd = DateTime.parse(c.endDate);

      if (start.isBefore(existingEnd) && end.isAfter(existingStart)) {
        return false;
      }
    }
    return true;
  }
}
