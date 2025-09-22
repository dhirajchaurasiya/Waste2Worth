import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/userprovider.dart';
import '../providers/sensor_provider.dart';
import '../widgets/enhanced_sensor_widget.dart';
import '../widgets/error_widgets.dart' as CustomErrorWidgets;
import '../models/app_error.dart';

class DashboardScreen extends StatefulWidget {
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer2<Userprovider, SensorProvider>(
        builder: (context, userProvider, sensorProvider, child) {
          return RefreshIndicator(
            onRefresh: () async {
              await Future.wait([
                userProvider.getUserDetails(),
                sensorProvider.refreshData(),
              ]);
            },
            child: SingleChildScrollView(
              physics: AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // User greeting
                  _buildUserGreeting(userProvider),

                  // Offline indicator
                  if (!sensorProvider.isConnected)
                    CustomErrorWidgets.OfflineIndicator(
                      message: 'Sensor offline - showing last known data',
                    ),

                  SizedBox(height: 16),

                  // Sensor status indicator
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Current Compost Status',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      SensorStatusIndicator(
                        isConnected: sensorProvider.isConnected,
                        lastUpdate: sensorProvider.sensorData?.timestamp,
                      ),
                    ],
                  ),
                  
                  SizedBox(height: 16),
                  
                  // Sensor data or error state
                  _buildSensorContent(sensorProvider),

                  SizedBox(height: 32),

                  // Composting tips
                  _buildCompostingTips(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildUserGreeting(Userprovider userProvider) {
    switch (userProvider.state) {
      case UserState.loading:
        return Text('Welcome!');
      case UserState.loaded:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome ${userProvider.userName}!',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
            if (!userProvider.isConnected)
              Text(
                '(Offline mode)',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.orange[600],
                  fontStyle: FontStyle.italic,
                ),
              ),
          ],
        );
      case UserState.error:
        return Text('Welcome!');
      case UserState.unauthenticated:
        return Text('Welcome Guest!');
    }
  }

  Widget _buildSensorContent(SensorProvider sensorProvider) {
    switch (sensorProvider.state) {
      case DataState.loading:
        return CustomErrorWidgets.LoadingWidget(
            message: 'Loading sensor data...');

      case DataState.error:
        return CustomErrorWidgets.ErrorWidget(
          error: sensorProvider.error ?? AppError.sensorError,
          onRetry: () => sensorProvider.refreshData(),
        );

      case DataState.loaded:
      case DataState.offline:
        return _buildSensorGrid(sensorProvider);
    }
  }

  Widget _buildSensorGrid(SensorProvider sensorProvider) {
    final isConnected = sensorProvider.isConnected;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Expanded(
              child: EnhancedSensorWidget(
                title: 'Temperature',
                value: sensorProvider.getTemperatureDisplay(),
                icon: Icons.thermostat,
                color: Colors.orange,
                isConnected: isConnected,
                unit: '°C',
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: EnhancedSensorWidget(
                title: 'Humidity',
                value: sensorProvider.getHumidityDisplay(),
                icon: Icons.water_drop,
                color: Colors.blue,
                isConnected: isConnected,
                unit: '%',
              ),
            ),
          ],
        ),
        SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Expanded(
              child: EnhancedSensorWidget(
                title: 'pH Level',
                value: sensorProvider.getPhDisplay(),
                icon: Icons.science,
                color: Colors.green,
                isConnected: isConnected,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: EnhancedSensorWidget(
                title: 'Gas Levels',
                value: sensorProvider.getGasLevelDisplay(),
                icon: Icons.cloud,
                color: Colors.grey.shade600,
                isConnected: isConnected,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCompostingTips() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.lightGreen[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Composting Tips',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.green[900],
            ),
          ),
          SizedBox(height: 12),
          _buildTip(
              '1. Maintain temperature between 35-50°C for optimal decomposition.'),
          _buildTip('2. Ensure humidity stays between 40-60%.'),
          _buildTip('3. Regularly mix the compost to keep it aerated.'),
          _buildTip('4. Add a thin membrane of soil daily to prevent odor.'),
          _buildTip(
              '5. Include dry leaves or sawdust for proper carbon-to-nitrogen balance.'),
        ],
      ),
    );
  }

  Widget _buildTip(String tip) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.eco,
            size: 16,
            color: Colors.green[700],
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              tip.substring(2), // Remove "1. " etc.
              style: TextStyle(
                color: Colors.green[800],
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
