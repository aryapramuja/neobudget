import 'package:shared_preferences/shared_preferences.dart';
import '../services/database_helper.dart';
import '../models/user.dart';

class AuthService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  static final AuthService instance = AuthService._internal();
  
  AuthService._internal();

  Future<User?> login(String email, String password) async {
    try {
      final user = await _dbHelper.getUserByEmail(email);
      
      if (user != null && user.password == password) {
        await _saveUserSession(user);
        return user;
      }
      return null;
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  Future<User?> register(String name, String email, String password) async {
    try {
      // Check if user already exists
      final existingUser = await _dbHelper.getUserByEmail(email);
      if (existingUser != null) {
        throw Exception('Email sudah terdaftar');
      }
      
      // Create new user
      final newUser = User(
        name: name,
        email: email,
        password: password,
        createdAt: DateTime.now(),
      );
      
      // Insert user to database
      final userId = await _dbHelper.insertUser(newUser);
      newUser.id = userId;
      
      // Save session
      await _saveUserSession(newUser);
      return newUser;
    } catch (e) {
      throw Exception('Registration failed: $e');
    }
  }

  Future<void> _saveUserSession(User user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('userId', user.id!);
      await prefs.setString('userName', user.name);
      await prefs.setString('userEmail', user.email);
      if (user.profileImage != null) {
        await prefs.setString('profileImage', user.profileImage!);
      }
    } catch (e) {
      throw Exception('Failed to save session: $e');
    }
  }

  Future<User?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('userId');
      
      if (userId == null) return null;
      
      return await _dbHelper.getUserById(userId);
    } catch (e) {
      return null;
    }
  }

  Future<void> updateProfile(User user) async {
    try {
      await _dbHelper.updateUser(user);
      await _saveUserSession(user);
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }

  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
    } catch (e) {
      throw Exception('Logout failed: $e');
    }
  }

  Future<bool> isLoggedIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.containsKey('userId');
    } catch (e) {
      return false;
    }
  }
}