import 'package:flutter/material.dart';
import '../features/account_management/screens/app_settings_page.dart';

/// Opens the application's shared settings list from any page.
class DecimalSettingsButton extends StatelessWidget {
  final String pageKey;
  final Map<String, String> fields;
  final VoidCallback? onChanged;

  const DecimalSettingsButton({
    super.key,
    required this.pageKey,
    required this.fields,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'تنظیمات',
    icon: const Icon(Icons.settings_outlined),
    onPressed: () async {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AppSettingsPage()),
      );
      onChanged?.call();
    },
  );
}
