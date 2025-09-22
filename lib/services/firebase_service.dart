import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/sensor_data.dart';
import '../models/marketplace_item.dart';
import '../models/app_error.dart';
import 'local_storage_service.dart';

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final DatabaseReference _database = FirebaseDatabase.instance.ref();

  // Stream controllers
  static StreamController<SensorData>? _sensorController;
  static StreamSubscription<DatabaseEvent>? _sensorSubscription;

  // Get sensor data stream with error handling
  static Stream<SensorData> getSensorDataStream() {
    _sensorController ??= StreamController<SensorData>.broadcast();

    _sensorSubscription?.cancel();
    _sensorSubscription = _database.child('sensorData/current').onValue.listen(
      (DatabaseEvent event) async {
        try {
          if (event.snapshot.exists) {
            final data = event.snapshot.value as Map<dynamic, dynamic>?;
            if (data != null) {
              final sensorData =
                  SensorData.fromMap(Map<String, dynamic>.from(data));
              await LocalStorageService.saveSensorData(sensorData);
              _sensorController?.add(sensorData);
            } else {
              _handleSensorError();
            }
          } else {
            _handleSensorError();
          }
        } catch (e) {
          print('Error processing sensor data: $e');
          _handleSensorError();
        }
      },
      onError: (error) {
        print('Sensor stream error: $error');
        _handleSensorError();
      },
    );

    return _sensorController!.stream;
  }

  static void _handleSensorError() {
    final cachedData = LocalStorageService.getLastSensorData();
    if (cachedData != null) {
      _sensorController?.add(cachedData.copyWith(isConnected: false));
    } else {
      _sensorController?.add(SensorData.offline);
    }
  }

  // Get marketplace items with error handling
  static Future<List<MarketplaceItem>> getMarketplaceItems() async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('marketplace')
          .where('status', isEqualTo: 'available')
          .orderBy('createdAt', descending: true)
          .get()
          .timeout(Duration(seconds: 10));

      final items = snapshot.docs
          .map((doc) => MarketplaceItem.fromMap(
              doc.data() as Map<String, dynamic>, doc.id))
          .toList();

      await LocalStorageService.saveMarketplaceData(items);
      return items;
    } catch (e) {
      print('Error fetching marketplace items: $e');
      return LocalStorageService.getCachedMarketplaceData();
    }
  }

  // Add marketplace item with error handling
  static Future<String?> addMarketplaceItem(MarketplaceItem item) async {
    try {
      final docRef = await _firestore
          .collection('marketplace')
          .add(item.toMap())
          .timeout(Duration(seconds: 10));

      return docRef.id;
    } catch (e) {
      print('Error adding marketplace item: $e');
      throw AppError.custom(
          'Failed to add item to marketplace: ${e.toString()}');
    }
  }

  // Get user data with error handling
  static Future<Map<String, dynamic>?> getUserData(String userId) async {
    try {
      final DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(userId)
          .get()
          .timeout(Duration(seconds: 10));

      if (doc.exists) {
        final userData = doc.data() as Map<String, dynamic>?;
        if (userData != null) {
          await LocalStorageService.saveUserData(userData);
        }
        return userData;
      }
      return null;
    } catch (e) {
      print('Error fetching user data: $e');
      return LocalStorageService.getCachedUserData();
    }
  }

  // Update user data with error handling
  static Future<void> updateUserData(
      String userId, Map<String, dynamic> data) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .update(data)
          .timeout(Duration(seconds: 10));

      await LocalStorageService.saveUserData(data);
    } catch (e) {
      print('Error updating user data: $e');
      throw AppError.custom('Failed to update user data: ${e.toString()}');
    }
  }

  // Check connectivity
  static Future<bool> checkConnectivity() async {
    try {
      await _firestore.enableNetwork();
      return true;
    } catch (e) {
      return false;
    }
  }

  // Dispose resources
  static void dispose() {
    _sensorSubscription?.cancel();
    _sensorController?.close();
    _sensorController = null;
    _sensorSubscription = null;
  }
}
