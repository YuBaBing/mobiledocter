import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class CustomAlertBox extends StatelessWidget {
  final String message;
  final IconData icon;

  const CustomAlertBox({
    super.key,
    required this.message,
    this.icon = Icons.warning_amber_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: AppTheme.alertDecoration,
      child: Row(
        children: [
          Icon(icon, color: Colors.amber, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.amber, fontSize: 13, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}