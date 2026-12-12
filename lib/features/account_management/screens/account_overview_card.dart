import 'dart:async';

import 'package:flutter/material.dart';
import '../../../core/market_data/market_data_service.dart';
import '../../../core/number_formatting/number_format_settings.dart';
import '../../../core/typography/app_numeric_text.dart';
import '../repositories/capital_management_repository.dart';

/// Live account snapshot shared by both dashboard visual modes.
class AccountOverviewCard extends StatefulWidget {
  const AccountOverviewCard({super.key});

  @override
  State<AccountOverviewCard> createState() => _AccountOverviewCardState();
}

class _AccountOverviewCardState extends State<AccountOverviewCard> {
  final _repository = CapitalManagementRepository();
  Map<String, Object?> _summary = {};
  bool _loading = true;
  String? _error;
  bool _refreshing = false;
  bool _refreshAgain = false;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    MarketDataService.instance.addListener(_onMarketDataChanged);
    _load();
  }

  @override
  void dispose() {
    MarketDataService.instance.removeListener(_onMarketDataChanged);
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _onMarketDataChanged() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer(const Duration(milliseconds: 700), () {
      if (_refreshing) {
        _refreshAgain = true;
      } else {
        _load(showLoading: false);
      }
    });
  }

  Future<void> _load({bool showLoading = true}) async {
    if (_refreshing) {
      _refreshAgain = true;
      return;
    }
    _refreshing = true;
    if (showLoading && mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final result = await _repository.getCapitalSummary();
      if (!mounted) return;
      setState(() {
        _summary = result;
        _loading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString();
      });
    } finally {
      _refreshing = false;
      if (_refreshAgain && mounted) {
        _refreshAgain = false;
        _refreshTimer?.cancel();
        _refreshTimer = Timer(
          const Duration(milliseconds: 250),
          () => _load(showLoading: false),
        );
      }
    }
  }

  double _value(String key) =>
      (_summary[key] as num?)?.toDouble() ?? 0;

  String _money(double value) =>
      NumberFormatSettings.instance.formatDollar(value);

  bool get _pricesComplete => _summary['price_fresh'] == true;
  int get _openCount =>
      (_summary['open_trade_count'] as num?)?.toInt() ?? 0;
  int get _closedCount =>
      (_summary['closed_trade_count'] as num?)?.toInt() ?? 0;

  Widget _metric(String label, String value, {Color? color}) => Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 5),
              AppNumericText(
                value,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      );

  Color _pnlColor(double value) => value > 0
      ? Colors.green
      : value < 0
          ? Colors.red
          : Theme.of(context).colorScheme.onSurface;

  @override
  Widget build(BuildContext context) {
    final initial = _value('initial_capital');
    final realized = _value('realized_pnl');
    final floatingAvailable = _pricesComplete || _openCount == 0;
    final floating = _value('floating_pnl');
    final current = _value('current_capital');

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.account_balance_outlined),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'نمای کلی حساب',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                IconButton(
                  tooltip: 'به‌روزرسانی نمای کلی',
                  visualDensity: VisualDensity.compact,
                  onPressed: _loading ? null : () => _load(),
                  icon: const Icon(Icons.refresh, size: 20),
                ),
              ],
            ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Center(child: CircularProgressIndicator()),
              )
            else ...[
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'خطا در دریافت نمای کلی: $_error',
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _metric('سرمایه اولیه', _money(initial)),
                  _metric(
                    'سرمایه فعلی',
                    floatingAvailable ? _money(current) : '—',
                  ),
                ],
              ),
              const Divider(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _metric(
                    'سود و زیان تحقق‌یافته',
                    _money(realized),
                    color: _pnlColor(realized),
                  ),
                  _metric(
                    'سود و زیان شناور',
                    floatingAvailable ? _money(floating) : '—',
                    color: floatingAvailable ? _pnlColor(floating) : null,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'معاملات باز: $_openCount',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'معاملات بسته: $_closedCount',
                      textAlign: TextAlign.end,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
              if (!floatingAvailable)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'برای نمایش سرمایه فعلی و سود/زیان شناور، قیمت معتبر تمام معاملات باز لازم است. '
                    'قیمت دریافت‌شده: ${_summary['priced_open_trade_count'] ?? 0} از $_openCount',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
