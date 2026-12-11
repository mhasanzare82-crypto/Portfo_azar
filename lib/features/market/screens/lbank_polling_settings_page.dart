import 'package:flutter/material.dart';
import '../services/lbank_polling_settings.dart';

class LBankPollingSettingsPage extends StatefulWidget {
  const LBankPollingSettingsPage({super.key});

  @override
  State<LBankPollingSettingsPage> createState() => _LBankPollingSettingsPageState();
}

class _LBankPollingSettingsPageState extends State<LBankPollingSettingsPage> {
  final _controller = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final seconds = await LBankPollingSettings.getIntervalSeconds();
      if (!mounted) return;
      _controller.text = seconds.toString();
      setState(() => _loading = false);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'خواندن تنظیمات ناموفق بود: $error';
      });
    }
  }

  Future<void> _save() async {
    final seconds = int.tryParse(_controller.text.trim());
    if (seconds == null ||
        seconds < LBankPollingSettings.minimumIntervalSeconds ||
        seconds > LBankPollingSettings.maximumIntervalSeconds) {
      setState(() => _error = 'عدد باید بین ۵ تا ۳۶۰۰ ثانیه باشد.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await LBankPollingSettings.setIntervalSeconds(seconds);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('فاصله درخواست قیمت ذخیره شد.')),
      );
      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = 'ذخیره تنظیمات ناموفق بود: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('تنظیم فاصله دریافت قیمت LBank')),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    'تعیین کن برنامه هر چند ثانیه یک‌بار درخواست دریافت قیمت را به LBank ارسال کند.',
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _controller,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'فاصله درخواست (ثانیه)',
                      helperText: 'محدوده مجاز: ۵ تا ۳۶۰۰ ثانیه',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('ذخیره'),
                  ),
                ],
              ),
      );
}
