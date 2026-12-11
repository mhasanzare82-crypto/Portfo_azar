import 'package:flutter/material.dart';
import '../../../core/live_price_settings_store.dart';

class LivePriceSettingsPage extends StatefulWidget {
  const LivePriceSettingsPage({super.key});

  @override
  State<LivePriceSettingsPage> createState() => _LivePriceSettingsPageState();
}

class _LivePriceSettingsPageState extends State<LivePriceSettingsPage> {
  final _store = LivePriceSettingsStore.instance;
  late final TextEditingController _intervalController;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _intervalController = TextEditingController(
      text: LivePriceSettingsStore.defaultIntervalSeconds.toString(),
    );
    _load();
  }

  Future<void> _load() async {
    await _store.load();
    if (!mounted) return;
    _intervalController.text = _store.intervalSeconds.value.toString();
    setState(() => _loading = false);
  }

  Future<void> _save() async {
    final seconds = int.tryParse(_intervalController.text.trim());
    if (seconds == null ||
        seconds < LivePriceSettingsStore.minimumIntervalSeconds ||
        seconds > LivePriceSettingsStore.maximumIntervalSeconds) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('فاصله زمانی باید عددی بین ۱ تا ۳۶۰۰ ثانیه باشد.'),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await _store.setIntervalSeconds(seconds);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('فاصله به‌روزرسانی قیمت ذخیره شد.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ذخیره تنظیمات ناموفق بود: $error')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _intervalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('به‌روزرسانی قیمت')),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'دریافت قیمت از LBank',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'فاصله زمانی دریافت قیمت قراردادهای پرپچوال USDT را مشخص کن. '
                            'این مقدار برای به‌روزرسانی قیمت و محاسبه سود و زیان شناور '
                            'در صفحه جزئیات معاملات باز استفاده می‌شود.',
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _intervalController,
                            keyboardType: TextInputType.number,
                            textDirection: TextDirection.ltr,
                            decoration: const InputDecoration(
                              labelText: 'فاصله به‌روزرسانی',
                              hintText: 'مثلاً ۱۲',
                              suffixText: 'ثانیه',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'حداقل ۱ ثانیه و حداکثر ۳۶۰۰ ثانیه. مقدار پیش‌فرض ۱۲ ثانیه است.',
                            style: TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: _saving ? null : _save,
                            icon: const Icon(Icons.save_outlined),
                            label: Text(_saving ? 'در حال ذخیره...' : 'ذخیره تنظیمات'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      );
}
