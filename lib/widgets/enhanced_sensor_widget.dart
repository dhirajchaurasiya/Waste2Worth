import 'package:flutter/material.dart';

class EnhancedSensorWidget extends StatefulWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final bool isConnected;
  final String? unit;

  const EnhancedSensorWidget({
    Key? key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.isConnected = true,
    this.unit,
  }) : super(key: key);

  @override
  State<EnhancedSensorWidget> createState() => _EnhancedSensorWidgetState();
}

class _EnhancedSensorWidgetState extends State<EnhancedSensorWidget>
    with SingleTickerProviderStateMixin {
  String? oldValue;
  bool animate = false;
  late AnimationController _animationController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void didUpdateWidget(covariant EnhancedSensorWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value && widget.value != '--') {
      _triggerUpdateAnimation();
    }
  }

  void _triggerUpdateAnimation() {
    setState(() => animate = true);
    _animationController.forward().then((_) {
      _animationController.reverse();
    });

    Future.delayed(Duration(milliseconds: 1500), () {
      if (mounted) setState(() => animate = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isOffline = !widget.isConnected;
    final isNoData = widget.value == '--';

    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: animate ? _pulseAnimation.value : 1.0,
          child: AnimatedContainer(
            duration: Duration(milliseconds: 500),
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border:
                  isOffline ? Border.all(color: Colors.orange, width: 2) : null,
              boxShadow: [
                BoxShadow(
                  color: animate
                      ? widget.color.withOpacity(0.6)
                      : isOffline
                          ? Colors.orange.withOpacity(0.3)
                          : Colors.grey.withOpacity(0.3),
                  spreadRadius: animate ? 4 : 2,
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  children: [
                    Icon(
                      widget.icon,
                      color: isOffline ? Colors.grey[400] : widget.color,
                      size: 40,
                    ),
                    if (isOffline)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: Colors.orange,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.offline_bolt,
                            color: Colors.white,
                            size: 8,
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  widget.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isOffline ? Colors.grey[600] : Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.value,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isNoData
                            ? Colors.grey[500]
                            : isOffline
                                ? Colors.orange[700]
                                : Colors.grey[700],
                      ),
                    ),
                    if (widget.unit != null && !isNoData) ...[
                      SizedBox(width: 2),
                      Text(
                        widget.unit!,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ],
                ),
                if (isOffline) ...[
                  SizedBox(height: 4),
                  Text(
                    'Cached',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.orange[600],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
}

class SensorStatusIndicator extends StatelessWidget {
  final bool isConnected;
  final DateTime? lastUpdate;

  const SensorStatusIndicator({
    Key? key,
    required this.isConnected,
    this.lastUpdate,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isConnected ? Colors.green[100] : Colors.orange[100],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isConnected ? Colors.green : Colors.orange,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: isConnected ? Colors.green : Colors.orange,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 8),
          Text(
            isConnected ? 'Live' : 'Offline',
            style: TextStyle(
              color: isConnected ? Colors.green[700] : Colors.orange[700],
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (lastUpdate != null) ...[
            SizedBox(width: 4),
            Text(
              _formatLastUpdate(lastUpdate!),
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 10,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatLastUpdate(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}
