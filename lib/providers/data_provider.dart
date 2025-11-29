import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/user.dart';
import '../models/presence_record.dart';

class DataProvider with ChangeNotifier {
  List<User> _users = [];
  List<PresenceRecord> _presenceRecords = [];

  List<User> get users => _users;
  List<PresenceRecord> get presenceRecords => _presenceRecords;

  DataProvider() {
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Carrega usuários de uma única chave JSON (muito mais robusto)
    final usersJson = prefs.getString('users_database');
    if (usersJson == null) {
      _users = [
        User(email: 'admin@admin.com', password: 'admin', userType: 'admin', turma: ''),
        User(email: 'admin@teste.com', password: '123456', userType: 'admin', turma: ''),
        User(email: 'user@fmu.com', password: 'userpassword', userType: 'common', turma: 'ADS-3-Noturno'),
      ];
      await _saveUsers();
    } else {
      final List<dynamic> usersList = json.decode(usersJson);
      _users = usersList.map((userData) => User.fromMap(userData)).toList();
    }

    // MELHORIA: Carrega registros de presença, que agora são persistentes.
    final presenceJson = prefs.getString('presence_records_database');
    if (presenceJson != null) {
      final List<dynamic> presenceList = json.decode(presenceJson);
      _presenceRecords = presenceList.map((data) => PresenceRecord.fromMap(data)).toList();
    }
    
    notifyListeners();
  }

  Future<void> _saveUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = json.encode(_users.map((user) => user.toMap()).toList());
    await prefs.setString('users_database', usersJson);
  }

  Future<void> _savePresenceRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final presenceJson = json.encode(_presenceRecords.map((rec) => rec.toMap()).toList());
    await prefs.setString('presence_records_database', presenceJson);
  }

  // --- Lógica de Usuários (CRUD) ---
  Future<bool> addUser(User newUser) async {
    if (_users.any((user) => user.email.toLowerCase() == newUser.email.toLowerCase())) {
      return false; // Email já existe
    }
    _users.add(newUser);
    await _saveUsers();
    notifyListeners();
    return true;
  }

  Future<void> updateUser(String originalEmail, User updatedUser) async {
    final index = _users.indexWhere((user) => user.email.toLowerCase() == originalEmail.toLowerCase());
    if (index != -1) {
      _users[index] = updatedUser;
      await _saveUsers();
      notifyListeners();
    }
  }

  Future<void> deleteUser(String email) async {
    _users.removeWhere((user) => user.email.toLowerCase() == email.toLowerCase());
    await _saveUsers();
    notifyListeners();
  }
  
  // --- Lógica de Presença ---
  Future<void> addPresence(PresenceRecord record) async {
    _presenceRecords.insert(0, record);
    await _savePresenceRecords();
    notifyListeners();
  }

  List<PresenceRecord> getRecordsForUser(String email) {
    return _presenceRecords.where((record) => record.userId.toLowerCase() == email.toLowerCase()).toList();
  }
}