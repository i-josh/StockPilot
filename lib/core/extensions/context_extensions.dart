import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../errors/app_exception.dart';

extension ContextFeedback on BuildContext {
  void showSuccess(String message) => _show(message, AppColors.emerald);

  void showError(Object error) =>
      _show(ErrorMapper.map(error).message, AppColors.danger);

  void _show(String message, Color color) {
    final messenger = ScaffoldMessenger.maybeOf(this);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}

extension StringX on String {
  String? get nullIfBlank => trim().isEmpty ? null : trim();

  String get initials {
    final parts = trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }
}
