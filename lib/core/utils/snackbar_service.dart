import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class SnackBarService {
  final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  void showSuccess(String message) {
    _showSnackBar(message, AppColors.success, Icons.check_circle_outline);
  }

  void showError(String message) {
    _showSnackBar(message, AppColors.error, Icons.error_outline);
  }

  void showWarning(String message) {
    _showSnackBar(message, AppColors.warning, Icons.warning_amber_outlined);
  }

  void _showSnackBar(String message, Color color, IconData icon) {
    messengerKey.currentState?.clearSnackBars();
    messengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
