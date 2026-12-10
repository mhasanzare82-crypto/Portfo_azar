import 'package:flutter/material.dart';
import '../features/account_management/screens/decimal_settings_page.dart';

/// Opens the one shared decimal-settings screen from every application page.
/// The legacy constructor parameters remain to avoid breaking existing pages.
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
    tooltip: 'تنظیمات اعشار',
    icon: const Icon(Icons.settings_outlined),
    onPressed: () async {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const DecimalSettingsPage(),
        ),
      );
      onChanged?.call();
    },
  );
}
