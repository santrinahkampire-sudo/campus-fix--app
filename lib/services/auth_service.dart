import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
  });

  final String id;
  final String name;
  final String email;
  final String password;
  final String role; // 'student' or 'staff'

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'email': email,
        'password': password,
        'role': role,
      };

  factory AppUser.fromMap(Map<String, dynamic> data) => AppUser(
        id: data['id'] as String? ?? '',
        name: data['name'] as String? ?? '',
        email: data['email'] as String? ?? '',
        password: data['password'] as String? ?? '',
        role: data['role'] as String? ?? 'student',
      );
}

/// Shown to the user as a readable message (see AuthScreen).
class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Local accounts stored on the phone with shared_preferences.
/// Replaces FirebaseAuth + the Firestore "users" collection.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();
  factory AuthService() => instance;

  static const _usersKey = 'users';
  static const _sessionKey = 'session_user_id';

  late SharedPreferences _prefs;
  List<AppUser> _users = [];

  /// The logged-in user, or null when logged out. AuthGate listens to this.
  final ValueNotifier<AppUser?> currentUser = ValueNotifier<AppUser?>(null);

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();

    final raw = _prefs.getString(_usersKey);
    if (raw != null) {
      _users = (jsonDecode(raw) as List)
          .map((item) => AppUser.fromMap(Map<String, dynamic>.from(item as Map)))
          .toList();
    }

    // Demo accounts so the app can be shown straight away.
    if (_users.isEmpty) {
      _users = const [
        AppUser(
          id: 'demo-student',
          name: 'Demo Student',
          email: 'student@campus.edu',
          password: 'student123',
          role: 'student',
        ),
        AppUser(
          id: 'demo-staff',
          name: 'Demo Staff',
          email: 'staff@campus.edu',
          password: 'staff1234',
          role: 'staff',
        ),
      ];
      await _saveUsers();
    }

    final sessionId = _prefs.getString(_sessionKey);
    currentUser.value = _users.where((user) => user.id == sessionId).firstOrNull;
  }

  Future<void> signIn({required String email, required String password}) async {
    final wanted = email.trim().toLowerCase();
    final match = _users
        .where((user) => user.email.toLowerCase() == wanted && user.password == password)
        .firstOrNull;
    if (match == null) throw const AuthException('Incorrect email or password.');
    await _startSession(match);
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (_users.any((user) => user.email.toLowerCase() == cleanEmail)) {
      throw const AuthException('An account with this email already exists.');
    }
    final user = AppUser(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim(),
      email: cleanEmail,
      password: password,
      role: role,
    );
    _users = [..._users, user];
    await _saveUsers();
    await _startSession(user);
  }

  Future<void> signOut() async {
    await _prefs.remove(_sessionKey);
    currentUser.value = null;
  }

  Future<void> _startSession(AppUser user) async {
    await _prefs.setString(_sessionKey, user.id);
    currentUser.value = user;
  }

  Future<void> _saveUsers() {
    return _prefs.setString(
      _usersKey,
      jsonEncode(_users.map((user) => user.toMap()).toList()),
    );
  }
}
