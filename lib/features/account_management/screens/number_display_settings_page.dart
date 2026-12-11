import 'package:flutter/material.dart';
import '../../../core/decimal_settings_store.dart';

class NumberDisplaySettingsPage extends StatefulWidget {
  const NumberDisplaySettingsPage({super.key});

  @override
  State<NumberDisplaySettingsPage> createState() => _NumberDisplaySettingsPageState();
}

class _NumberDisplaySettingsPageState extends State<NumberDisplaySettingsPage> {
  final _store = DecimalSettingsStore.instance;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await _store.loadPage('__global__');
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _setPersianDigits(bool value) async {
    await _store.setPersianDigits(value);
    if (mounted) setState(() {});
  }

  Future<void> _setThousandsSeparator(bool value) async {
    await _store.setThousandsSeparator(value);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('نمایش ارقام فارسی')),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: SwitchListTile(
                  title: const Text('استفاده از ارقام فارسی'),
                  subtitle: const Text(
                    'تبدیل رقم‌های لاتین 0 تا 9 به رقم‌های فارسی ۰ تا ۹ در بخش‌هایی که قالب‌بندی اعداد را پشتیبانی می‌کنند.',
                  ),
                  value: _store.persianDigits,
                  onChanged: _setPersianDigits,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: SwitchListTile(
                  title: const Text('جداکننده سه‌رقمی اعداد'),
                  subtitle: Text(
                    'وضعیت: ${_store.thousandsSeparator ? 'فعال' : 'غیرفعال'}'
                    '  •  نمونه: 1,234,567',
                  ),
                  value: _store.thousandsSeparator,
                  onChanged: _setThousandsSeparator,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'این گزینه‌ها فقط نحوه نمایش اعداد را تغییر می‌دهند و مقدار ذخیره‌شده را تغییر نمی‌دهند.',
              ),
            ],
          ),
  );
}
