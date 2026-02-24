import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
// import '../core/services/firebase_service.dart';

class AuthProvider extends ChangeNotifier {
  // final FirebaseService _firebaseService = FirebaseService();

  // User? _user;
  UserModel? _userModel;
  bool _isLoading = false;
  String? _error;

  // User? get user => _user;
  UserModel? get userModel => _userModel;
  bool get isLoading => _isLoading;
  String? get error => _error;

  AuthProvider() {
    //_init();
  }

  // void _init() {
  //   FirebaseAuth.instance.authStateChanges().listen((User? user) {
  //     _user = user;
  //     if (user != null) {
  //       _fetchUserData(user.uid);
  //     } else {
  //       _userModel = null;
  //     }
  //     notifyListeners();
  //   });
  // }

  // Future<void> _fetchUserData(String userId) async {
  //   try {
  //     _userModel = await _firebaseService.getUserData(userId);
  //     notifyListeners();
  //   } catch (e) {
  //     debugPrint('Error fetching user data: $e');
  //   }
  // }

  Future<bool> register({
    required String email,
    required String password,
    required String name,
    required String phone,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await Future.delayed(const Duration(seconds: 1)); // Mock delay
      _userModel = UserModel(
        id: 'mock_uid',
        name: name,
        email: email,
        phone: phone,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      // await _firebaseService.registerUser(
      //   email: email,
      //   password: password,
      //   name: name,
      //   phone: phone,
      // );

      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login({required String email, required String password}) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await Future.delayed(const Duration(seconds: 1)); // Mock delay
      _userModel = UserModel(
        id: 'mock_uid',
        name: 'Test User',
        email: email,
        phone: '5551234567',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      // await _firebaseService.loginUser(email: email, password: password);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    // await _firebaseService.signOut();
    _userModel = null;
    notifyListeners();
  }
}
