import '../models/user.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final Map<String, ({User user, String password})> _accounts = {
    'demo@campusflow.app': (
    user: const User(
      id: 'u1',
      name: 'Étudiant Démo',
      email: 'demo@campusflow.app',
    ),
    password: 'demo1234',
    ),
  };

  User? currentUser;

  Future<User> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final account = _accounts[email.toLowerCase().trim()];
    if (account == null || account.password != password) {
      throw Exception('Email ou mot de passe incorrect');
    }
    currentUser = account.user;
    return account.user;
  }

  Future<User> register(String name, String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final key = email.toLowerCase().trim();
    if (_accounts.containsKey(key)) {
      throw Exception('Un compte existe déjà avec cet email');
    }
    final user = User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name.trim(),
      email: key,
    );
    _accounts[key] = (user: user, password: password);
    currentUser = user;
    return user;
  }

  void logout() => currentUser = null;
}