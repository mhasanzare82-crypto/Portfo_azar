import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/live_price_settings_store.dart';
import '../../../core/decimal_settings_store.dart';
import '../../../widgets/decimal_settings_button.dart';
import '../repositories/capital_management_repository.dart';
import '../../../widgets/signed_number_style.dart';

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
  Timer? _priceTimer;
  bool _refreshInFlight=false;
  final _priceSettings=LivePriceSettingsStore.instance;

  @override
  void initState() {
    super.initState();
    DecimalSettingsStore.instance.loadPage('capital_management').then((_) {
      if (mounted) setState(() {});
    });
    _priceSettings.intervalSeconds.addListener(_restartPriceTimer);
    _initializePriceUpdates();
  }

  Future<void> _initializePriceUpdates() async { await _priceSettings.load(); if(!mounted)return; await _load(); _restartPriceTimer(); }
  void _restartPriceTimer(){_priceTimer?.cancel();if(!mounted)return;_priceTimer=Timer.periodic(Duration(seconds:_priceSettings.intervalSeconds.value),(_)=>_load());}
  @override void dispose(){_priceTimer?.cancel();_priceSettings.intervalSeconds.removeListener(_restartPriceTimer);super.dispose();}

  Future<void> _load() async {
    if(_refreshInFlight)return;
    _refreshInFlight=true;
    if (mounted && _summary.isEmpty) setState(() { _loading = true; _error = null; });
    try {
      final result = await _repository.getCapitalSummary();
      if (!mounted) return;
      setState(() { _summary = result; _loading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { _loading = false; _error = e.toString(); });
    } finally { _refreshInFlight=false; }
  }

  double _value(String key) => (_summary[key] as num?)?.toDouble() ?? 0;
  String _money(double value, String field) =>
      r'$' + DecimalSettingsStore.instance.format('capital_management', field, value);
  Widget _metric(String label, String field, double value,
          {bool pnl = false, bool emphasis = false}) =>
      Card(
        child: ListTile(
          title: Text(label),
          trailing: Text(
            _money(value, field),
            textDirection: TextDirection.ltr,
            style: TextStyle(
              fontWeight: emphasis ? FontWeight.bold : FontWeight.w600,
              fontSize: emphasis ? 19 : 15,
              color: signedNumberColor(context, value),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('مدیریت سرمایه'),
          actions: [
            DecimalSettingsButton(
              pageKey: 'capital_management',
              fields: const {
                'initial_capital': 'سرمایه اولیه',
                'realized_pnl': 'سود و زیان تحقق‌یافته',
                'floating_pnl': 'سود و زیان شناور معاملات باز',
                'current_capital': 'سرمایه فعلی',
              },
              onChanged: () => setState(() {}),
            ),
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
                        leading: const Icon(Icons.error_outline, color: Colors.red),
                        title: const Text('خطا در دریافت اطلاعات'),
                        subtitle: Text(_error!),
                      ),
                    _metric('سرمایه اولیه', 'initial_capital', _value('initial_capital')),
                    _metric('سود و زیان تحقق‌یافته', 'realized_pnl', _value('realized_pnl'), pnl: true),
                    _metric('سود و زیان شناور معاملات باز', 'floating_pnl', _value('floating_pnl'), pnl: true),
                    _metric('درصد سود و زیان شناور', 'floating_roi_percent', _value('floating_roi_percent')),
                    _metric('سرمایه فعلی', 'current_capital', _value('current_capital'), emphasis: true),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('وضعیت قیمت‌های بازار', style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 8),
                            Text((_summary['price_fresh'] == true)
                                ? 'قیمت تمام معاملات باز با موفقیت به‌روزرسانی شد.'
                                : 'قیمت یک یا چند دارایی دریافت نشده است. سرمایه فعلی با آخرین قیمت معتبر موجود محاسبه شده و ممکن است کامل نباشد.'),
                            if ((_summary['missing_symbols'] as List?)?.isNotEmpty == true)
                              Text('نمادهای بدون قیمت: ${(_summary['missing_symbols'] as List).join(', ')}'),
                            if (_summary['prices_updated_at'] != null)
                              Text(
                                'آخرین به‌روزرسانی: ${_summary['prices_updated_at']}',
                                textDirection: TextDirection.ltr,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('معاملات باز: ${_summary['open_trade_count'] ?? 0}  •  معاملات بسته: ${_summary['closed_trade_count'] ?? 0}'),
                  ],
                ),
              ),
      );
}
