import 'package:flutter/material.dart';

class FloatingBadge extends StatelessWidget {
  final int count;
  final Color bgColor;
  final Color textColor;
  final Color borderColor;

  const FloatingBadge({
    super.key,
    required this.count,
    required this.bgColor,
    required this.textColor,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: borderColor, width: 1.1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 3,
            offset: const Offset(1, 2),
          ),
        ],
      ),
      child: Text(
        '$count',
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: 12.5,
          decoration: TextDecoration.none,
        ),
      ),
    );
  }
}

class FloatingBadgeLock extends StatelessWidget {
  final int count;
  final Color bgColor;
  final Color textColor;
  final Color borderColor;
  final bool isSubscribed;

  const FloatingBadgeLock({
    super.key,
    required this.count,
    required this.bgColor,
    required this.textColor,
    required this.borderColor,
    required this.isSubscribed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: borderColor, width: 1.1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 3,
            offset: const Offset(1, 2),
          ),
        ],
      ),
      child: isSubscribed
          ? Text(
              '$count',
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
                fontSize: 12.5,
                decoration: TextDecoration.none,
              ),
            )
          : Icon(
              Icons.lock,
              color: textColor,
              size: 12,
            ),
    );
  }
}
