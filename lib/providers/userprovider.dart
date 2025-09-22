import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/app_error.dart';
import '../services/firebase_service.dart';
import '../services/local_storage_service.dart';

enum UserState {
  loading,
  loaded,
  error,
  unauthenticated,
}

class Userprovider extends ChangeNotifier {
  String userid = '';
  String userName = '';
  String userEmail = '';
  String userToken = '';
  
  AppError? _error;
  UserState _state = UserState.loading;
  bool _isConnected = true;

  var db = FirebaseFirestore.instance;

  // Getters
  AppError? get error => _error;
  UserState get state => _state;
  bool get isConnected => _isConnected;
  bool get isAuthenticated => userid.isNotEmpty;

  Userprovider() {
    _initializeProvider();
  }

  Future<void> _initializeProvider() async {
    await LocalStorageService.init();
    await _loadCachedUserData();
    await getUserDetails();
  }

  Future<void> _loadCachedUserData() async {
    try {
      final cachedData = LocalStorageService.getCachedUserData();
      if (cachedData != null) {
        userName = cachedData["name"] ?? "Dummy name";
        userEmail = cachedData["email"] ?? "Dummy email";
        userid = cachedData["id"] ?? "Dummy id";
        _state = UserState.loaded;
        _isConnected = false; // Mark as cached data
        notifyListeners();
      }
    } catch (e) {
      print('Error loading cached user data: $e');
    }
  }

  Future<void> getUserDetails() async {
    try {
      _state = UserState.loading;
      _error = null;
      notifyListeners();

      var authUser = FirebaseAuth.instance.currentUser;

      if (authUser == null) {
        _state = UserState.unauthenticated;
        notifyListeners();
        return;
      }

      final userData = await FirebaseService.getUserData(authUser.uid);

      if (userData != null) {
        userName = userData["name"] ?? "Dummy name";
        userEmail = userData["email"] ?? "Dummy email";
        userid = userData["id"] ?? "Dummy id";
        _state = UserState.loaded;
        _isConnected = true;
        _error = null;
      } else {
        throw AppError.custom('User data not found');
      }

      notifyListeners();
    } catch (e) {
      _handleError(e);
    }
  }

  Future<void> updateUserProfile({
    String? name,
    String? email,
  }) async {
    try {
      _error = null;
      notifyListeners();

      var authUser = FirebaseAuth.instance.currentUser;
      if (authUser == null) {
        throw AppError.custom('User not authenticated');
      }

      final updateData = <String, dynamic>{};
      if (name != null) {
        updateData['name'] = name;
        userName = name;
      }
      if (email != null) {
        updateData['email'] = email;
        userEmail = email;
      }

      if (updateData.isNotEmpty) {
        updateData['updatedAt'] = FieldValue.serverTimestamp();
        await FirebaseService.updateUserData(authUser.uid, updateData);
      }

      notifyListeners();
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  void _handleError(dynamic error) {
    print('User provider error: $error');
    
    if (error is AppError) {
      _error = error;
    } else {
      _error = AppError.custom('Failed to load user data: ${error.toString()}');
    }

    // Try to use cached data if available
    final cachedData = LocalStorageService.getCachedUserData();
    if (cachedData != null && userName.isEmpty) {
      userName = cachedData["name"] ?? "User";
      userEmail = cachedData["email"] ?? "";
      userid = cachedData["id"] ?? "";
      _state = UserState.loaded;
      _isConnected = false;
    } else {
      _state = UserState.error;
    }
    
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void signOut() {
    userid = '';
    userName = '';
    userEmail = '';
    userToken = '';
    _state = UserState.unauthenticated;
    _error = null;
    LocalStorageService.clearCache();
    notifyListeners();
  }
}