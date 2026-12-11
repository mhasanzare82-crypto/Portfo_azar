import 'package:flutter/material.dart';
import '../../../core/market_data/market_data_service.dart';
import '../repositories/capital_management_repository.dart';

class CapitalManagementPage extends StatefulWidget {
  const CapitalManagementPage({super.key});

  @override
  State<CapitalManagementPage> createState() => _CapitalManagementPageState();
}

class _CapitalManagementPageState extends State<CapitalManagementPage> {
  final _repository = CapitalManagementRepository();
  Map<String, Object?> _summary = {};
  bool _loading = true;
  String? _error;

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
    if (mounted && showLoading) setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final prices = <String, double>{};
      for (final symbol in MarketDataService.instance.symbols) {
        final price = MarketDataService.instance.priceFor(symbol);
        if (price != null && price > 0) prices[symbol] = price;
      }
      final result = await _repository.getCapitalSummary(prices: prices);
      if (!mounted) return;
      setState(() {
        _summary = result;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString();
      });
    }
  }

  double _value(String key) =>
      (_summary[key] as num?)?.toDouble() ?? 0;

  bool _unavailable(String key) => _summary[key] == null;

  String _money(double value) => '\$' + value.toStringAsFixed(2);

  bool get _hasOpenTrades =>
      ((_summary['open_trade_count'] as num?)?.toInt() ?? 0) > 0;

  Color _pnlColor(double value) => value > 0
      ? Colors.green
      : value < 0
          ? Colors.red
          : Theme.of(context).colorScheme.onSurface;

  Widget _metric(
    String label,
    double value, {
    bool pnl = false,
    bool emphasis = false,
    bool unavailable = false,
  }) =>
      Card(
        child: ListTile(
          title: Text(label),
          trailing: Text(
            unavailable ? '—' : _money(value),
            textDirection: TextDirection.ltr,
            style: TextStyle(
              fontWeight: emphasis ? FontWeight.bold : FontWeight.w600,
              fontSize: emphasis ? 19 : 15,
              color: pnl ? _pnlColor(value) : null,
            ),
          ),
        ),
      );

  List<String> _symbols(String key) =>
      (_summary[key] as List?)?.map((value) => value.toString()).toList() ??
      const [];

  Widget _priceStatus() {
    final openCount = (_summary['open_trade_count'] as num?)?.toInt() ?? 0;
    final missing = _symbols('missing_symbols');
    final priceFresh = _summary['price_fresh'] == true;
    final message = openCount == 0
        ? 'معامله بازی وجود ندارد.'
        : priceFresh
            ? 'قیمت تمام معاملات باز دریافت شده است؛ سود شناور و سرمایه فعلی به‌روز هستند.'
            : 'برای همه معاملات باز قیمت معتبر نداریم؛ سود شناور و سرمایه فعلی تا تکمیل قیمت‌ها نمایش داده نمی‌شوند.';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('وضعیت قیمت‌های بازار',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(message),
            if (missing.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('نمادهای فاقد قیمت زنده: ' + missing.join(', ')),
            ],
          ],
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('مدیریت سرمایه'),
          actions: [
            IconButton(
              onPressed: _load,
              icon: const Icon(Icons.refresh),
              tooltip: 'به‌روزرسانی',
            ),
          ],
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (_error != null)
                      ListTile(
                        leading: const Icon(Icons.error_outline,
                            color: Colors.red),
                        title: const Text('خطا در دریافت اطلاعات'),
                        subtitle: Text(_error!),
                      ),
                    _metric('سرمایه اولیه', _value('initial_capital')),
                    _metric('سود و زیان تحقق‌یافته', _value('realized_pnl'),
                        pnl: true),
                    _metric(
                      'سود و زیان شناور معاملات باز',
                      _value('floating_pnl'),
                      pnl: true,
                      unavailable: _unavailable('floating_pnl'),
                    ),
                    _metric(
                      'سرمایه فعلی',
                      _value('current_capital'),
                      emphasis: true,
                      unavailable: _unavailable('current_capital'),
                    ),
                    const SizedBox(height: 8),
                    _priceStatus(),
                    const SizedBox(height: 8),
                    Text(
                      'معاملات باز: ${_summary['open_trade_count'] ?? 0}  •  معاملات بسته: ${_summary['closed_trade_count'] ?? 0}',
                    ),
                  ],
                ),
              ),
      );
}
