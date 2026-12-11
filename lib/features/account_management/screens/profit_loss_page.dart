import '../../../core/number_formatting/number_format_settings.dart';
import 'package:flutter/material.dart';

import '../repositories/profit_loss_repository.dart';

class ProfitLossPage extends StatefulWidget {
  const ProfitLossPage({super.key});

  @override
  State<ProfitLossPage> createState() => _ProfitLossPageState();
}

class _ProfitLossPageState extends State<ProfitLossPage> {
  final _repository = ProfitLossRepository();
  Map<String, double> _summary = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final summary = await _repository.getProfitLossSummary();
      if (!mounted) return;
      setState(() {
        _summary = summary;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا در دریافت سود و زیان: $error')),
      );
    }
  }

  String _money(String key) =>
      '\$' + (_summary[key] ?? 0).toStringAsFixed(2);

  Widget _period(String title, String prefix) => Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              ListTile(
                dense: true,
                title: const Text('مجموع سود'),
                trailing: Text(_money('${prefix}_profit')),
              ),
              ListTile(
                dense: true,
                title: const Text('مجموع ضرر'),
                trailing: Text(_money('${prefix}_loss')),
              ),
              ListTile(
                dense: true,
                title: const Text('سود / زیان خالص'),
                trailing: Text(
                  _money('${prefix}_net'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('مدیریت سود و زیان')),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _period('عملکرد امروز', 'today'),
                    _period('عملکرد هفته جاری', 'week'),
                    _period('عملکرد ماه جاری', 'month'),
                    _period('عملکرد کل حساب', 'total'),
                    Card(
                      child: ListTile(
                        title: const Text('تعداد معاملات بسته‌شده'),
                        trailing: Text(
                          (_summary['closed_trade_count'] ?? 0)
                              .toStringAsFixed(0),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      );
}
