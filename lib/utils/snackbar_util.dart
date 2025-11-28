import 'package:flutter/material.dart';

import 'package:lumnaire_app/constants.dart';

/// Global utility for showing snackbars with consistent styling
/// Uses Flutter's ScaffoldMessenger for reliable display without overlay issues
class SnackbarUtil {
  /// Global key for ScaffoldMessenger to ensure snackbars persist across navigation
  static final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  /// Build a custom snackbar content widget
  static Widget _buildSnackbarContent({
    required String message,
    required String title,
    required Color backgroundColor,
    required IconData iconData,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(iconData, color: textColor, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(message, style: TextStyle(color: textColor, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Show a snackbar using ScaffoldMessenger
  static void _showSnackbar({
    required String message,
    required String title,
    required Color backgroundColor,
    required IconData iconData,
    required Duration duration,
  }) {
    // Use global key if available, otherwise fallback to context
    final messenger = messengerKey.currentState;
    if (messenger == null) {
      debugPrint('⚠️ Cannot show snackbar: Messenger key not attached');
      return;
    }

    // Use ScaffoldMessenger which is more reliable
    messenger.showSnackBar(
      SnackBar(
        content: _buildSnackbarContent(
          message: message,
          title: title,
          backgroundColor: backgroundColor,
          iconData: iconData,
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        padding: EdgeInsets.zero,
        duration: duration,
        dismissDirection: DismissDirection.horizontal,
      ),
    );
  }

  /// Show success snackbar
  static void showSuccess({
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 3),
  }) {
    _showSnackbar(
      message: message,
      title: title ?? 'Success',
      backgroundColor: successColor,
      iconData: Icons.check_circle_rounded,
      duration: duration,
    );
  }

  /// Show error snackbar
  static void showError({
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 4),
  }) {
    _showSnackbar(
      message: message,
      title: title ?? 'Error',
      backgroundColor: errorColor,
      iconData: Icons.error_rounded,
      duration: duration,
    );
  }

  /// Show warning snackbar
  static void showWarning({
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 3),
  }) {
    _showSnackbar(
      message: message,
      title: title ?? 'Warning',
      backgroundColor: warningColor,
      iconData: Icons.warning_rounded,
      duration: duration,
    );
  }

  /// Show info snackbar
  static void showInfo({
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 3),
  }) {
    _showSnackbar(
      message: message,
      title: title ?? 'Info',
      backgroundColor: secondaryColor,
      iconData: Icons.info_rounded,
      duration: duration,
    );
  }

  /// Show loading snackbar (doesn't auto-dismiss)
  static void showLoading({required String message, String? title}) {
    final messenger = messengerKey.currentState;
    if (messenger == null) {
      debugPrint('⚠️ Cannot show loading snackbar: Messenger key not attached');
      return;
    }

    messenger.showSnackBar(
      SnackBar(
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(secondaryColor),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title ?? 'Loading',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      message,
                      style: TextStyle(color: textColor, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        padding: EdgeInsets.zero,
        duration: const Duration(days: 1), // Effectively infinite
      ),
    );
  }

  /// Dismiss all snackbars
  static void dismiss() {
    messengerKey.currentState?.clearSnackBars();
  }
}
