import 'dart:async';
import 'package:flutter/material.dart';
import '../models/marketplace_item.dart';
import '../models/app_error.dart';
import '../services/firebase_service.dart';
import '../services/local_storage_service.dart';

enum MarketplaceState {
  loading,
  loaded,
  error,
  empty,
}

class MarketplaceProvider extends ChangeNotifier {
  List<MarketplaceItem> _items = [];
  AppError? _error;
  MarketplaceState _state = MarketplaceState.loading;
  bool _isConnected = true;

  // Getters
  List<MarketplaceItem> get items => _items;
  AppError? get error => _error;
  MarketplaceState get state => _state;
  bool get isConnected => _isConnected;
  bool get hasData => _items.isNotEmpty;

  MarketplaceProvider() {
    _initializeProvider();
  }

  Future<void> _initializeProvider() async {
    await LocalStorageService.init();
    await _loadCachedData();
    await refreshItems();
  }

  Future<void> _loadCachedData() async {
    try {
      final cachedItems = LocalStorageService.getCachedMarketplaceData();
      if (cachedItems.isNotEmpty) {
        _items = cachedItems;
        _state = MarketplaceState.loaded;
        notifyListeners();
      }
    } catch (e) {
      print('Error loading cached marketplace data: $e');
    }
  }

  Future<void> refreshItems() async {
    try {
      _state = MarketplaceState.loading;
      _error = null;
      notifyListeners();

      final items = await FirebaseService.getMarketplaceItems();

      _items = items;
      _state = items.isEmpty ? MarketplaceState.empty : MarketplaceState.loaded;
      _isConnected = true;
      _error = null;

      notifyListeners();
    } catch (e) {
      _handleError(e);
    }
  }

  Future<void> addItem(MarketplaceItem item) async {
    try {
      final itemId = await FirebaseService.addMarketplaceItem(item);
      if (itemId != null) {
        final newItem = item.copyWith(id: itemId);
        _items.insert(0, newItem);
        notifyListeners();

        // Update cache
        await LocalStorageService.saveMarketplaceData(_items);
      }
    } catch (e) {
      if (e is AppError) {
        _error = e;
      } else {
        _error = AppError.custom('Failed to add item: ${e.toString()}');
      }
      notifyListeners();
      rethrow;
    }
  }

  void _handleError(dynamic error) {
    print('Marketplace provider error: $error');

    // Try to use cached data
    final cachedItems = LocalStorageService.getCachedMarketplaceData();
    if (cachedItems.isNotEmpty) {
      _items = cachedItems;
      _state = MarketplaceState.loaded;
      _isConnected = false;
      _error = AppError.custom('Showing cached data. Check your connection.');
    } else {
      _state = MarketplaceState.error;
      _error = AppError.firebaseError;
    }

    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  List<MarketplaceItem> getItemsNearLocation(
      double lat, double lng, double radiusKm) {
    return _items.where((item) {
      if (item.latitude == null || item.longitude == null) return false;

      // Simple distance calculation (not accurate for long distances)
      final double distance =
          _calculateDistance(lat, lng, item.latitude!, item.longitude!);

      return distance <= radiusKm;
    }).toList();
  }

  double _calculateDistance(
      double lat1, double lng1, double lat2, double lng2) {
    // Simplified distance calculation - for production, use a proper library
    const double earthRadius = 6371; // km
    final double dLat = _degreesToRadians(lat2 - lat1);
    final double dLng = _degreesToRadians(lng2 - lng1);

    final double a = (dLat / 2) * (dLat / 2) +
        (dLng / 2) * (dLng / 2) * (lat1 * lat1) * (lat2 * lat2);

    return earthRadius * 2 * (a.abs());
  }

  double _degreesToRadians(double degrees) {
    return degrees * (3.14159265359 / 180.0);
  }
}
