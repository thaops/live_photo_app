import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.circular = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final bool circular;

  @override
  Widget build(BuildContext context) {
    if (circular) {
      return FloatingActionButton(
        onPressed: loading ? null : onPressed,
        backgroundColor: AppColors.primary,
        child: loading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
            : Text(label, style: const TextStyle(color: Colors.white)),
      );
    }

    return ElevatedButton(
      onPressed: loading ? null : onPressed,
      child: loading
          ? const SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
            )
          : Text(label),
    );
  }
}
