import 'package:flutter/material.dart';

class AnimatedSensorWidget extends StatefulWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const AnimatedSensorWidget({
    Key? key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  }) : super(key: key);

  @override
  State<AnimatedSensorWidget> createState() => _AnimatedSensorWidgetState();
}

class _AnimatedSensorWidgetState extends State<AnimatedSensorWidget> {
  String? oldValue;
  bool animate = false;

  @override
  void didUpdateWidget(covariant AnimatedSensorWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      animate = true;
      Future.delayed(Duration(milliseconds: 800), () {
        if (mounted) setState(() => animate = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 500),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: animate
                ? widget.color.withOpacity(0.6)
                : Colors.grey.withOpacity(0.3),
            spreadRadius: animate ? 4 : 2,
            blurRadius: 6,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(widget.icon, color: widget.color, size: 40),
          SizedBox(height: 8),
          Text(
            widget.title,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 4),
          Text(
            widget.value,
            style: TextStyle(fontSize: 16, color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }
}
