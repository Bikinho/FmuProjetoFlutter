import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import 'data_provider.dart';

class AuthProvider with ChangeNotifier {
  User? _currentUser;

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  // O construtor agora é limpo.

  Future<User?> login(BuildContext context, String email, String password) async {
    // Obtém o DataProvider apenas quando o login é chamado.
    final dataProvider = Provider.of<DataProvider>(context, listen: false);

    try {
      final user = dataProvider.users.firstWhere(
        (u) => u.email.toLowerCase() == email.toLowerCase() && u.password == password,
      );
      _currentUser = user;
      notifyListeners();
      return user;
    } catch (e) {
      // Retorna nulo se o usuário não for encontrado.
      return null;
    }
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}
