import 'package:flutter/material.dart';

/// A reusable pill-shaped primary button used throughout the app.
///
/// Usage:
///   PrimaryButton(label: 'Sign In', onPressed: () { ... })
///   PrimaryButton(label: 'Loading...', onPressed: null)          // disabled
///   PrimaryButton(label: 'Sign In', isLoading: true, ...)        // spinner
class PrimaryButton extends StatelessWidget {
  /// Text shown inside the button.
  final String label;

  /// Called when tapped. Set to `null` to disable the button.
  final VoidCallback? onPressed;

  /// When true, replaces the label with a small circular progress indicator.
  /// Automatically disables tap as well.
  final bool isLoading;

  /// Override the default blue background if needed.
  final Color backgroundColor;

  /// Override the default white foreground colour if needed.
  final Color foregroundColor;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.backgroundColor = const Color(0xFF1A56F0),
    this.foregroundColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        // Disable the button while loading.
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          // Slightly muted when disabled.
          disabledBackgroundColor: backgroundColor.withValues(alpha: 0.6),
          foregroundColor: foregroundColor,
          disabledForegroundColor: foregroundColor.withValues(alpha: 0.8),
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(50),
          ),
          elevation: 0,
        ),
        child: isLoading
            ? SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: foregroundColor,
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
      ),
    );
  }
}
