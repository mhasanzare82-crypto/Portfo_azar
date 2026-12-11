import 'package:flutter/material.dart';
import '../../project_address_book/screens/project_address_book_page.dart';
import '../../market/screens/lbank_polling_settings_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('تنظیمات')),
    body: ListView(children:[
      ListTile(
        leading: const Icon(Icons.timer_outlined),
        title: const Text('فاصله دریافت قیمت از LBank'),
        subtitle: const Text('تنظیم فاصله درخواست‌های قیمت برحسب ثانیه'),
        trailing: const Icon(Icons.chevron_left),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LBankPollingSettingsPage())),
      ),
      ListTile(
        leading: const Icon(Icons.account_tree_outlined),
        title: const Text('دفترچه آدرس'),
        subtitle: const Text('فهرست قابلیت‌ها، تمام شاخه‌های GitHub و فایل‌های پروژه'),
        trailing: const Icon(Icons.chevron_left),
        onTap: () => Navigator.push(context,MaterialPageRoute(builder: (_) => const ProjectAddressBookPage())),
      ),
    ]),
  );
}