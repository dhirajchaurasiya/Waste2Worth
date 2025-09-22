import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/sensor_data.dart';
import '../models/marketplace_item.dart';

class LocalStorageService {
  static const String _sensorDataKey = 'last_sensor_data';
  static const String _marketplaceDataKey = 'cached_marketplace_data';
  static const String _userDataKey = 'cached_user_data';

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  static Future<void> saveSensorData(SensorData data) async {
    await _prefs?.setString(_sensorDataKey, jsonEncode(data.toMap()));
  }

  static SensorData? getLastSensorData() {
    try {
      final dataString = _prefs?.getString(_sensorDataKey);
      if (dataString != null) {
        final Map<String, dynamic> dataMap = jsonDecode(dataString);
        return SensorData.fromMap(dataMap);
      }
    } catch (e) {
      print('Error loading cached sensor data: $e');
    }
    return null;
  }

  static Future<void> saveMarketplaceData(List<MarketplaceItem> items) async {
    try {
      final itemsJson = items.map((item) => item.toMap()).toList();
      await _prefs?.setString(_marketplaceDataKey, jsonEncode(itemsJson));
    } catch (e) {
      print('Error saving marketplace data: $e');
    }
  }

  static List<MarketplaceItem> getCachedMarketplaceData() {
    try {
      final dataString = _prefs?.getString(_marketplaceDataKey);
      if (dataString != null) {
        final List<dynamic> itemsList = jsonDecode(dataString);
        return itemsList
            .map((item) => MarketplaceItem.fromMap(item, item['id'] ?? ''))
            .toList();
      }
    } catch (e) {
      print('Error loading cached marketplace data: $e');
    }
    return [];
  }

  static Future<void> saveUserData(Map<String, dynamic> userData) async {
    await _prefs?.setString(_userDataKey, jsonEncode(userData));
  }

  static Map<String, dynamic>? getCachedUserData() {
    try {
      final dataString = _prefs?.getString(_userDataKey);
      if (dataString != null) {
        return jsonDecode(dataString);
      }
    } catch (e) {
      print('Error loading cached user data: $e');
    }
    return null;
  }

  static Future<void> clearCache() async {
    await _prefs?.remove(_sensorDataKey);
    await _prefs?.remove(_marketplaceDataKey);
    await _prefs?.remove(_userDataKey);
  }
}
