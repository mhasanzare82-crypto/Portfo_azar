import 'package:flutter/material.dart';
import 'decimal_settings_page.dart';
import 'live_price_settings_page.dart';

class AppSettingsPage extends StatelessWidget {
  const AppSettingsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('تنظیمات')),
    body: ListView(
      children: [
        ListTile(
          leading: const Icon(Icons.sync),
          title: const Text('به‌روزرسانی قیمت'),
          subtitle: const Text('تنظیم فاصله زمانی دریافت قیمت از صرافی LBank'),
          trailing: const Icon(Icons.chevron_left),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const LivePriceSettingsPage()),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.pin_outlined),
          title: const Text('تنظیمات اعشار'),
          subtitle: const Text('تعداد ارقام اعشار هر فیلد در تمام صفحات'),
          trailing: const Icon(Icons.chevron_left),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DecimalSettingsPage()),
          ),
        ),
      ],
    ),
  );
}
