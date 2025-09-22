import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../providers/marketplace_provider.dart';
import '../providers/userprovider.dart';
import '../models/marketplace_item.dart';
import '../widgets/error_widgets.dart' as CustomErrorWidgets;
import '../models/app_error.dart';

class EnhancedBuyerSellerScreen extends StatefulWidget {
  @override
  _EnhancedBuyerSellerScreenState createState() =>
      _EnhancedBuyerSellerScreenState();
}

class _EnhancedBuyerSellerScreenState extends State<EnhancedBuyerSellerScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  bool _isSubmitting = false;
  Position? _currentPosition;
  String? _locationError;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _weightController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _locationError = 'Location services are disabled.';
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _locationError = 'Location permissions are denied.';
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _locationError = 'Location permissions are permanently denied.';
        });
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _currentPosition = position;
        _locationError = null;
      });

      // Auto-fill address from coordinates
      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        if (placemarks.isNotEmpty) {
          final placemark = placemarks.first;
          final address =
              '${placemark.street}, ${placemark.locality}, ${placemark.country}';
          _addressController.text = address;
        }
      } catch (e) {
        print('Error getting address: $e');
      }
    } catch (e) {
      setState(() {
        _locationError = 'Error getting location: $e';
      });
    }
  }

  Future<void> _submitItem() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final userProvider = Provider.of<Userprovider>(context, listen: false);
    final marketplaceProvider =
        Provider.of<MarketplaceProvider>(context, listen: false);

    if (!userProvider.isAuthenticated) {
      _showErrorSnackBar('Please log in to add items to marketplace');
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final item = MarketplaceItem(
        id: '', // Will be set by Firebase
        sellerId: userProvider.userid,
        sellerName: userProvider.userName,
        sellerPhone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        weight: double.parse(_weightController.text.trim()),
        latitude: _currentPosition?.latitude,
        longitude: _currentPosition?.longitude,
        createdAt: DateTime.now(),
      );

      await marketplaceProvider.addItem(item);

      _showSuccessSnackBar('Your compost listing has been added successfully!');
      _clearForm();
    } catch (e) {
      if (e is AppError) {
        _showErrorSnackBar(e.message);
      } else {
        _showErrorSnackBar('Failed to add item: ${e.toString()}');
      }
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  void _clearForm() {
    _weightController.clear();
    _addressController.clear();
    _phoneController.clear();
    _formKey.currentState?.reset();
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 3),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green[400],
        title: Text('Sell Compost Manure'),
        centerTitle: true,
      ),
      body: Consumer<MarketplaceProvider>(
        builder: (context, marketplaceProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Error handling for marketplace provider
                  if (marketplaceProvider.error != null)
                    Container(
                      margin: EdgeInsets.only(bottom: 16),
                      child: CustomErrorWidgets.ErrorWidget(
                        error: marketplaceProvider.error!,
                        onRetry: () {
                          marketplaceProvider.clearError();
                          marketplaceProvider.refreshItems();
                        },
                        showRetry: false,
                      ),
                    ),

                  // Form Header
                  Text(
                    'Fill the details below to sell your compost manure.',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 16),

                  // Location status
                  if (_locationError != null)
                    Container(
                      padding: EdgeInsets.all(12),
                      margin: EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.orange[100],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.warning, color: Colors.orange[700]),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _locationError!,
                              style: TextStyle(color: Colors.orange[700]),
                            ),
                          ),
                          TextButton(
                            onPressed: _getCurrentLocation,
                            child: Text('Retry'),
                          ),
                        ],
                      ),
                    ),

                  // Weight Input
                  TextFormField(
                    controller: _weightController,
                    decoration: InputDecoration(
                      labelText: 'Weight (kg)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.scale),
                      helperText: 'Enter the weight of compost in kilograms',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter the weight';
                      }
                      final weight = double.tryParse(value);
                      if (weight == null || weight <= 0) {
                        return 'Please enter a valid weight';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 16),

                  // Address Input
                  TextFormField(
                    controller: _addressController,
                    decoration: InputDecoration(
                      labelText: 'Address',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.location_on),
                      helperText: 'Your pickup address',
                      suffixIcon: _currentPosition != null
                          ? Icon(Icons.gps_fixed, color: Colors.green)
                          : Icon(Icons.gps_off, color: Colors.grey),
                    ),
                    maxLines: 2,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter the address';
                      }
                      if (value.length < 10) {
                        return 'Please enter a complete address';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 16),

                  // Phone Number Input
                  TextFormField(
                    controller: _phoneController,
                    decoration: InputDecoration(
                      labelText: 'Phone Number',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.phone),
                      helperText: 'Contact number for buyers',
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter the phone number';
                      }
                      if (value.length < 10) {
                        return 'Please enter a valid phone number';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 24),

                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submitItem,
                      child: _isSubmitting
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white),
                                  ),
                                ),
                                SizedBox(width: 8),
                                Text('Submitting...'),
                              ],
                            )
                          : Text('Submit'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[400],
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                  SizedBox(height: 32),

                  // Map Section
                  _buildMapSection(marketplaceProvider),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMapSection(MarketplaceProvider marketplaceProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Nearby Compost Sellers:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            if (!marketplaceProvider.isConnected)
              Icon(
                Icons.offline_bolt,
                color: Colors.orange,
                size: 20,
              ),
          ],
        ),
        SizedBox(height: 16),

        // Map content based on marketplace state
        Container(
          height: 300,
          child: _buildMapContent(marketplaceProvider),
        ),
      ],
    );
  }

  Widget _buildMapContent(MarketplaceProvider marketplaceProvider) {
    switch (marketplaceProvider.state) {
      case MarketplaceState.loading:
        return CustomErrorWidgets.LoadingWidget(
          message: 'Loading marketplace data...',
        );

      case MarketplaceState.error:
        return CustomErrorWidgets.ErrorWidget(
          error: marketplaceProvider.error ?? AppError.firebaseError,
          onRetry: () => marketplaceProvider.refreshItems(),
        );

      case MarketplaceState.empty:
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.store_outlined, size: 64, color: Colors.grey[400]),
              SizedBox(height: 16),
              Text(
                'No sellers found',
                style: TextStyle(fontSize: 18, color: Colors.grey[600]),
              ),
              Text(
                'Be the first to add your compost!',
                style: TextStyle(fontSize: 14, color: Colors.grey[500]),
              ),
            ],
          ),
        );

      case MarketplaceState.loaded:
        return _buildMap(marketplaceProvider.items);
    }
  }

  Widget _buildMap(List<MarketplaceItem> items) {
    final markers = items
        .where((item) => item.latitude != null && item.longitude != null)
        .map((item) => Marker(
              point: LatLng(item.latitude!, item.longitude!),
              child: GestureDetector(
                onTap: () => _showSellerDetails(item),
                child: Icon(
                  Icons.location_pin,
                  color: Colors.red,
                  size: 40,
                ),
              ),
            ))
        .toList();

    // Default center or user's location
    final center = _currentPosition != null
        ? LatLng(_currentPosition!.latitude, _currentPosition!.longitude)
        : LatLng(27.7172, 85.3240); // Default to Kathmandu

    return FlutterMap(
      options: MapOptions(
        initialCenter: center,
        initialZoom: 13.0,
      ),
      children: [
        TileLayer(
          urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
          userAgentPackageName: 'com.example.fireflutter',
        ),
        MarkerLayer(markers: markers),
      ],
    );
  }

  void _showSellerDetails(MarketplaceItem item) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Seller: ${item.sellerName}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Weight: ${item.weight.toStringAsFixed(1)} kg'),
              SizedBox(height: 8),
              Text('Address: ${item.address}'),
              SizedBox(height: 8),
              Text('Phone: ${item.sellerPhone}'),
              SizedBox(height: 8),
              Text('Listed: ${_formatDate(item.createdAt)}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Close'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                // TODO: Implement call functionality
                _showInfoSnackBar('Call feature coming soon!');
              },
              child: Text('Contact'),
            ),
          ],
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return '${difference.inDays} days ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours ago';
    } else {
      return '${difference.inMinutes} minutes ago';
    }
  }

  void _showInfoSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.blue,
        duration: Duration(seconds: 2),
      ),
    );
  }
}
