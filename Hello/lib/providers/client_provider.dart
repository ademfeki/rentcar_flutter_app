import 'package:flutter/material.dart';
import '../models/client.dart';
import '../services/storage_service.dart';

class ClientProvider extends ChangeNotifier {
  final String keyName = "clients_list";
  List<Client> _clients = [];

  List<Client> get clients => _clients;

  Future<void> loadClients() async {
    final data = await StorageService.loadList(keyName);
    _clients = data.map((e) => Client.fromJson(e)).toList();
    notifyListeners();
  }

  Future<void> addClient(Client client) async {
    _clients.add(client);
    await _save();
  }

  Future<void> deleteClient(String id) async {
    _clients.removeWhere((c) => c.id == id);
    await _save();
  }

  Future<void> _save() async {
    await StorageService.saveList(
      keyName,
      _clients.map((e) => e.toJson()).toList(),
    );
    notifyListeners();
  }
}
