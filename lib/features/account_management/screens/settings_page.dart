import 'package:flutter/material.dart';
import '../../project_address_book/screens/project_address_book_page.dart';
import 'lbank_diagnostics_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('تنظیمات')),
        body: ListView(
          children: [
            ListTile(
              leading: const Icon(Icons.account_tree_outlined),
              title: const Text('دفترچه آدرس'),
              subtitle: const Text('فهرست قابلیت‌ها، تمام شاخه‌های GitHub و فایل‌های پروژه'),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProjectAddressBookPage()),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.network_check_outlined),
              title: const Text('آزمایش و عیب‌یابی اتصال LBank'),
              subtitle: const Text('بررسی اتصال سرور، دریافت قیمت‌ها و ذخیره‌سازی اطلاعات'),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LBankDiagnosticsPage()),
              ),
            ),
          ],
        ),
      );
}
