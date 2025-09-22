import 'package:flutter_test/flutter_test.dart';
import 'package:fireflutter/models/sensor_data.dart';
import 'package:fireflutter/models/app_error.dart';
import 'package:fireflutter/models/marketplace_item.dart';

void main() {
  group('SensorData Model Tests', () {
    test('should create SensorData from map with all values', () {
      final map = {
        'temperature': 25.5,
        'humidity': 60.0,
        'ph': 7.2,
        'co2': 400.0,
        'nh3': 50.0,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'isConnected': true,
      };

      final sensorData = SensorData.fromMap(map);

      expect(sensorData.temperature, 25.5);
      expect(sensorData.humidity, 60.0);
      expect(sensorData.ph, 7.2);
      expect(sensorData.co2, 400.0);
      expect(sensorData.nh3, 50.0);
      expect(sensorData.isConnected, true);
    });

    test('should create SensorData from map with null values', () {
      final map = <String, dynamic>{};

      final sensorData = SensorData.fromMap(map);

      expect(sensorData.temperature, null);
      expect(sensorData.humidity, null);
      expect(sensorData.ph, null);
      expect(sensorData.co2, null);
      expect(sensorData.nh3, null);
      expect(sensorData.isConnected, true); // default value
    });

    test('should display correct temperature format', () {
      final sensorData = SensorData(
        temperature: 25.567,
        timestamp: DateTime.now(),
      );

      expect(sensorData.temperatureDisplay, '25.6');
    });

    test('should display -- for null temperature', () {
      final sensorData = SensorData(
        timestamp: DateTime.now(),
      );

      expect(sensorData.temperatureDisplay, '--');
    });

    test('should create offline sensor data', () {
      final offlineData = SensorData.offline;

      expect(offlineData.isConnected, false);
      expect(offlineData.temperature, null);
      expect(offlineData.temperatureDisplay, '--');
    });

    test('should format gas levels correctly', () {
      final sensorData = SensorData(
        co2: 400.5,
        nh3: 50.2,
        timestamp: DateTime.now(),
      );

      expect(sensorData.gasLevelDisplay, 'CO₂: 400.5, NH₃: 50.2');
    });

    test('should show Low for null gas levels', () {
      final sensorData = SensorData(
        timestamp: DateTime.now(),
      );

      expect(sensorData.gasLevelDisplay, 'Low');
    });
  });

  group('AppError Model Tests', () {
    test('should create custom error', () {
      final error = AppError.custom('Test error message');

      expect(error.message, 'Test error message');
      expect(error.code, 'CUSTOM_ERROR');
      expect(error.type, ErrorType.unknown);
    });

    test('should create network error', () {
      final error = AppError.networkError;

      expect(error.message, contains('Network connection failed'));
      expect(error.code, 'NETWORK_ERROR');
      expect(error.type, ErrorType.network);
    });

    test('should create firebase error', () {
      final error = AppError.firebaseError;

      expect(error.message, contains('Unable to connect to Firebase'));
      expect(error.code, 'FIREBASE_ERROR');
      expect(error.type, ErrorType.firebase);
    });

    test('should create sensor error', () {
      final error = AppError.sensorError;

      expect(error.message, contains('Sensor data unavailable'));
      expect(error.code, 'SENSOR_ERROR');
      expect(error.type, ErrorType.sensor);
    });
  });

  group('MarketplaceItem Model Tests', () {
    test('should create MarketplaceItem from map', () {
      final map = {
        'sellerId': 'seller123',
        'sellerName': 'John Doe',
        'sellerPhone': '+1234567890',
        'address': '123 Main St',
        'weight': 10.5,
        'pricePerKg': 5.0,
        'latitude': 27.7172,
        'longitude': 85.3240,
        'createdAt': DateTime.now(),
        'status': 'available',
      };

      final item = MarketplaceItem.fromMap(map, 'item123');

      expect(item.id, 'item123');
      expect(item.sellerId, 'seller123');
      expect(item.sellerName, 'John Doe');
      expect(item.sellerPhone, '+1234567890');
      expect(item.address, '123 Main St');
      expect(item.weight, 10.5);
      expect(item.pricePerKg, 5.0);
      expect(item.latitude, 27.7172);
      expect(item.longitude, 85.3240);
      expect(item.status, MarketplaceItemStatus.available);
    });

    test('should handle null values in MarketplaceItem fromMap', () {
      final map = <String, dynamic>{
        'sellerId': 'seller123',
      };

      final item = MarketplaceItem.fromMap(map, 'item123');

      expect(item.id, 'item123');
      expect(item.sellerId, 'seller123');
      expect(item.sellerName, '');
      expect(item.weight, 0.0);
      expect(item.status, MarketplaceItemStatus.available);
    });

    test('should convert MarketplaceItem to map', () {
      final item = MarketplaceItem(
        id: 'item123',
        sellerId: 'seller123',
        sellerName: 'John Doe',
        sellerPhone: '+1234567890',
        address: '123 Main St',
        weight: 10.5,
        createdAt: DateTime.now(),
      );

      final map = item.toMap();

      expect(map['sellerId'], 'seller123');
      expect(map['sellerName'], 'John Doe');
      expect(map['sellerPhone'], '+1234567890');
      expect(map['address'], '123 Main St');
      expect(map['weight'], 10.5);
      expect(map['status'], 'available');
    });

    test('should copy MarketplaceItem with changes', () {
      final original = MarketplaceItem(
        id: 'item123',
        sellerId: 'seller123',
        sellerName: 'John Doe',
        sellerPhone: '+1234567890',
        address: '123 Main St',
        weight: 10.5,
        createdAt: DateTime.now(),
      );

      final copied = original.copyWith(
        sellerName: 'Jane Doe',
        weight: 15.0,
      );

      expect(copied.id, 'item123');
      expect(copied.sellerId, 'seller123');
      expect(copied.sellerName, 'Jane Doe'); // changed
      expect(copied.weight, 15.0); // changed
      expect(copied.sellerPhone, '+1234567890'); // unchanged
      expect(copied.address, '123 Main St'); // unchanged
    });
  });
}
