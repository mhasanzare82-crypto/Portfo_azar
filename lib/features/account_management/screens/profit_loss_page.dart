import 'package:flutter/material.dart';
import '../../../core/market_data/market_data_service.dart';

import '../repositories/profit_loss_repository.dart';

class ProfitLossPage extends StatefulWidget {
  const ProfitLossPage({super.key});

  @override
  State<ProfitLossPage> createState() => _ProfitLossPageState();
}

class _ProfitLossPageState extends State<ProfitLossPage> {
  final _repository = ProfitLossRepository();
  Map<String, Object?> _summary = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    MarketDataService.instance.addListener(_onMarketDataChanged);
    _load();
  }

  @override
  void dispose() {
    MarketDataService.instance.removeListener(_onMarketDataChanged);
    super.dispose();
  }

  void _onMarketDataChanged() => _load(showLoading: false);

  Future<void> _load({bool showLoading = true}) async {
    if (showLoading) setState(() => _loading = true);
    try {
      final prices = <String, double>{};
      for (final symbol in MarketDataService.instance.symbols) {
        final price = MarketDataService.instance.priceFor(symbol);
        if (price != null && price > 0) prices[symbol] = price;
      }
      final summary = await _repository.getProfitLossSummary(livePrices: prices);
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

  double _number(String key) => (_summary[key] as num?)?.toDouble() ?? 0;

  String _money(String key) => '\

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
                    Card(
                      child: ListTile(
                        title: const Text('سود و زیان شناور معاملات باز'),
                        subtitle: Text(
                          _summary['price_fresh'] == true
                              ? 'قیمت تمام معاملات باز موجود است.'
                              : 'قیمت معتبر برای همه نمادها دریافت نشده است: ${(_summary['missing_symbols'] as List? ?? const []).join('، ')}',
                        ),
                        trailing: Text(
                          _summary['floating_pnl'] == null
                              ? '—'
                              : '\
                    _period('عملکرد هفته جاری', 'week'),
                    _period('عملکرد ماه جاری', 'month'),
                    _period('عملکرد کل حساب', 'total'),
                    Card(
                      child: ListTile(
                        title: const Text('تعداد معاملات بسته‌شده'),
                        trailing: Text(
                          _number('closed_trade_count').toStringAsFixed(0),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      );
}
 + _number(key).toStringAsFixed(2);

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
 + ((_summary['floating_pnl'] as num).toDouble()).toStringAsFixed(2),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    _period('عملکرد امروز', 'today'),
                    _period('عملکرد هفته جاری', 'week'),
                    _period('عملکرد ماه جاری', 'month'),
                    _period('عملکرد کل حساب', 'total'),
                    Card(
                      child: ListTile(
                        title: const Text('تعداد معاملات بسته‌شده'),
                        trailing: Text(
                          _number('closed_trade_count').toStringAsFixed(0),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      );
}
 + _number(key).toStringAsFixed(2);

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
