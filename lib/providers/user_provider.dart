import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/user_model.dart';

class UserProvider with ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;

  UserModel get user => _user ?? (throw StateError('User profile is not initialized. Please complete onboarding first.'));
  bool get hasUser => _user != null;
  bool get isLoading => _isLoading;

  Future<void> loadUser() async {
    _isLoading = true;
    notifyListeners();

    try {
      _user = await DatabaseHelper.instance.getUser();
    } catch (e) {
      debugPrint('Error loading user: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateUser({
    required String name,
    required int age,
    required String gender,
    required double height,
    required double weight,
  }) async {
    final updatedUser = UserModel(
      id: 1,
      name: name,
      age: age,
      gender: gender,
      height: height,
      weight: weight,
    );

    _user = updatedUser;
    notifyListeners();

    try {
      await DatabaseHelper.instance.updateUser(updatedUser);
    } catch (e) {
      debugPrint('Error updating user: $e');
    }
  }
}
