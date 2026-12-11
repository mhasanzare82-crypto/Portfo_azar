import 'package:flutter/material.dart';

import '../repositories/capital_management_repository.dart';

/// صفحه مستقل ماژول مدیریت سرمایه.
class CapitalManagementModulePage extends StatefulWidget {
  const CapitalManagementModulePage({super.key});

  @override
  State<CapitalManagementModulePage> createState() =>
      _CapitalManagementModulePageState();
}

class _CapitalManagementModulePageState
    extends State<CapitalManagementModulePage> {
  final CapitalManagementRepository _repository =
      CapitalManagementRepository();
  Map<String, Object?> _summary = const {};
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final summary = await _repository.getCapitalSummary();
      if (!mounted) return;
      setState(() {
        _summary = summary;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  double _amount(String key) =>
      (_summary[key] as num?)?.toDouble() ?? 0;

  String _formatAmount(double value) =>
      '\$' + value.toStringAsFixed(2);

  Color _profitColor(double value) {
    if (value > 0) return Colors.green;
    if (value < 0) return Colors.red;
    return Theme.of(context).colorScheme.onSurface;
  }

  Widget _capitalRow(
    String title,
    String key, {
    bool isPnl = false,
    bool highlight = false,
  }) {
    final value = _amount(key);
    return Card(
      child: ListTile(
        title: Text(title),
        trailing: Text(
          _formatAmount(value),
          textDirection: TextDirection.ltr,
          style: TextStyle(
            fontSize: highlight ? 19 : 15,
            fontWeight: FontWeight.w700,
            color: isPnl ? _profitColor(value) : null,
          ),
        ),
      ),
    );
  }

  List<String> _listValue(String key) {
    final value = _summary[key];
    if (value is! List) return const [];
    return value.map((item) => item.toString()).toList();
  }

  Widget _marketDataStatus() {
    final openCount = (_summary['open_trade_count'] as num?)?.toInt() ?? 0;
    final isFresh = _summary['price_fresh'] == true;
    final staleSymbols = _listValue('stale_symbols');
    final missingSymbols = _listValue('missing_symbols');

    final String statusText;
    if (openCount == 0) {
      statusText =
          'در حال حاضر معامله بازی وجود ندارد؛ محاسبه سود شناور به قیمت بازار نیاز ندارد.';
    } else if (isFresh) {
      statusText = 'قیمت تمام نمادهای معاملات باز در این نوبت تازه‌سازی شد.';
    } else {
      statusText =
          'دریافت قیمت برخی نمادها ناموفق بود. قیمت قبلی و نماد فاقد قیمت جداگانه مشخص شده‌اند.';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'وضعیت قیمت بازار',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(statusText),
            if (staleSymbols.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('قیمت قدیمی: ' + staleSymbols.join('، ')),
            ],
            if (missingSymbols.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('قیمت در دسترس نیست: ' + missingSymbols.join('، ')),
            ],
            if (_summary['price_error'] != null) ...[
              const SizedBox(height: 8),
              Text(
                'خطای منبع قیمت: ' + _summary['price_error'].toString(),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if (_summary['prices_updated_at'] != null) ...[
              const SizedBox(height: 8),
              Text(
                'آخرین دریافت موفق: ' +
                    _summary['prices_updated_at'].toString(),
                textDirection: TextDirection.ltr,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مدیریت سرمایه'),
        actions: [
          IconButton(
            tooltip: 'تازه‌سازی اطلاعات',
            onPressed: _loading ? null : _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_error != null)
                    Card(
                      child: ListTile(
                        leading: const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                        ),
                        title: const Text('خطا در دریافت اطلاعات سرمایه'),
                        subtitle: Text(_error!),
                      ),
                    ),
                  _capitalRow('سرمایه اولیه', 'initial_capital'),
                  _capitalRow(
                    'سود و زیان تحقق‌یافته',
                    'realized_pnl',
                    isPnl: true,
                  ),
                  _capitalRow(
                    'سود و زیان شناور',
                    'floating_pnl',
                    isPnl: true,
                  ),
                  _capitalRow(
                    'سرمایه فعلی',
                    'current_capital',
                    highlight: true,
                  ),
                  const SizedBox(height: 8),
                  _marketDataStatus(),
                  const SizedBox(height: 8),
                  Text(
                    'معاملات باز: ' +
                        (_summary['open_trade_count'] ?? 0).toString() +
                        '  |  معاملات بسته: ' +
                        (_summary['closed_trade_count'] ?? 0).toString(),
                  ),
                ],
              ),
            ),
    );
  }
}
