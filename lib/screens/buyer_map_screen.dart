import 'package:flutter/material.dart';

class BuyerMapScreen extends StatelessWidget {
  const BuyerMapScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Compost Sellers Map'),
        centerTitle: true,
      ),
      body: Center(
        child: Stack(
          children: [
            Image.network(
              'https://www.mapz.com/stadtplan/image/kathmandu_multicolor.png',
              height: double.infinity,
              width: double.infinity,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey[200],
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.map, size: 100, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('Map unavailable',
                            style: TextStyle(
                                fontSize: 18, color: Colors.grey[600])),
                      ],
                    ),
                  ),
                );
              },
            ),
            Positioned(
              top: 150,
              left: 100,
              child: IconButton(
                icon: Icon(Icons.location_pin, color: Colors.red, size: 40),
                onPressed: () {
                  _showSellerDetails(context, 'Seller 1',
                      'Location: Area A\nPhone: 1234567890');
                },
              ),
            ),
            Positioned(
              top: 300,
              left: 200,
              child: IconButton(
                icon: Icon(Icons.location_pin, color: Colors.red, size: 40),
                onPressed: () {
                  _showSellerDetails(context, 'Seller 2',
                      'Location: Area B\nPhone: 0987654321');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSellerDetails(
      BuildContext context, String sellerName, String details) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(sellerName),
          content: Text(details),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('Close'),
            ),
          ],
        );
      },
    );
  }
}
