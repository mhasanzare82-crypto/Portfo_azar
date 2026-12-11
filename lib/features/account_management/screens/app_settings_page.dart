import 'package:flutter/material.dart';
import 'decimal_settings_page.dart';
import 'number_display_settings_page.dart';

class AppSettingsPage extends StatelessWidget {
  const AppSettingsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('تنظیمات')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: const Icon(Icons.pin_outlined),
            title: const Text('تنظیم تعداد ارقام اعشار'),
            subtitle: const Text('تعیین دقت اعشار قیمت‌ها، معاملات، سود و سرمایه'),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DecimalSettingsPage()),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: const Icon(Icons.format_list_numbered),
            title: const Text('نمایش ارقام فارسی'),
            subtitle: const Text('تبدیل رقم‌ها به فارسی و تنظیم جداکننده سه‌رقمی'),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NumberDisplaySettingsPage()),
            ),
          ),
        ),
      ],
    ),
  );
}
