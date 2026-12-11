import 'package:flutter/material.dart';
import '../../../core/number_formatting/number_format_settings.dart';
import '../../project_address_book/screens/project_address_book_page.dart';
import '../../../features/market/screens/market_data_gateway_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _format = NumberFormatSettings.instance;
  bool _saving = false;

  Future<void> _save({int? decimals, bool? grouping, bool? persian}) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await _format.update(decimalPlaces: decimals, useThousandsSeparator: grouping, usePersianDigits: persian);
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ذخیره تنظیمات ناموفق بود: $error')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('تنظیمات')),
    body: AnimatedBuilder(
      animation: _format,
      builder: (context, _) => ListView(children: [
        const ListTile(
          title: Text('نمایش اعداد و ارقام'),
          subtitle: Text('تنظیمات سراسری قالب‌بندی مقادیر در برنامه.'),
        ),
        ListTile(
          title: const Text('تعداد ارقام اعشار'),
          subtitle: const Text('مقادیر دلاری و درصدی از این گزینه مستقل هستند.'),
          trailing: DropdownButton<int>(
            value: _format.decimalPlaces,
            items: List.generate(6, (i) => DropdownMenuItem(value: i, child: Text('$i رقم'))),
            onChanged: _saving ? null : (value) { if (value != null) _save(decimals: value); },
          ),
        ),
        SwitchListTile(
          title: const Text('جداکننده سه‌رقمی'),
          subtitle: const Text('مثال: ۱۲۳۴۵۶۷ به شکل ۱,۲۳۴,۵۶۷'),
          value: _format.useThousandsSeparator,
          onChanged: _saving ? null : (value) => _save(grouping: value),
        ),
        SwitchListTile(
          title: const Text('نمایش ارقام فارسی'),
          subtitle: const Text('تبدیل ارقام انگلیسی به فارسی در مقادیر قالب‌بندی‌شده'),
          value: _format.usePersianDigits,
          onChanged: _saving ? null : (value) => _save(persian: value),
        ),
        if (_saving) const LinearProgressIndicator(),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.cloud_sync_outlined),
          title: const Text('منابع دریافت قیمت'),
          subtitle: const Text('مدیریت ۱۱ منبع، کلیدهای API و فاصله به‌روزرسانی'),
          trailing: const Icon(Icons.chevron_left),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MarketDataGatewayPage())),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.account_tree_outlined),
          title: const Text('دفترچه آدرس'),
          subtitle: const Text('فهرست قابلیت‌ها، شاخه‌های GitHub و فایل‌های پروژه'),
          trailing: const Icon(Icons.chevron_left),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProjectAddressBookPage())),
        ),
      ]),
    ),
  );
}
