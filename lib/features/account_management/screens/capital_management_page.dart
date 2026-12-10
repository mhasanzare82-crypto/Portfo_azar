import 'package:flutter/material.dart';
import '../../../core/decimal_settings_store.dart';
import '../../../widgets/decimal_settings_button.dart';
import '../repositories/capital_management_repository.dart';

class CapitalManagementPage extends StatefulWidget {
  const CapitalManagementPage({super.key});
  @override
  State<CapitalManagementPage> createState() => _CapitalManagementPageState();
}

class _CapitalManagementPageState extends State<CapitalManagementPage> {
  final _repository = CapitalManagementRepository();
  Map<String,Object?> _summary = {};
  bool _loading = true;
  String? _error;
  @override
  void initState() { super.initState(); DecimalSettingsStore.instance.loadPage('capital_management').then((_) { if (mounted) setState(() {}); }); _load(); }

  Future<void> _load() async {
    if (mounted) setState(() { _loading = true; _error = null; });
    try {
      final result = await _repository.getCapitalSummary();
      if (!mounted) return;
      setState(() { _summary = result; _loading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { _loading = false; _error = e.toString(); });
    }
  }

  double _value(String key) => (_summary[key] as num?)?.toDouble() ?? 0;
  String _money(double value, String field) => '\
  Color _pnlColor(double value) => value > 0 ? Colors.green : value < 0 ? Colors.red : Theme.of(context).colorScheme.onSurface;

  Widget _metric(String label, double value, {bool pnl = false, bool emphasis = false}) => Card(
    child: ListTile(title: Text(label), trailing: Text(_money(value, label), textDirection: TextDirection.ltr,
      style: TextStyle(fontWeight: emphasis ? FontWeight.bold : FontWeight.w600, fontSize: emphasis ? 19 : 15, color: pnl ? _pnlColor(value) : null))),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('مدیریت سرمایه'), actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh), tooltip: 'به‌روزرسانی')]),
    body: _loading ? const Center(child: CircularProgressIndicator()) : RefreshIndicator(
      onRefresh: _load,
      child: ListView(padding: const EdgeInsets.all(16), children: [
        if (_error != null) ListTile(leading: const Icon(Icons.error_outline, color: Colors.red), title: const Text('خطا در دریافت اطلاعات'), subtitle: Text(_error!)),
        _metric('سرمایه اولیه', _value('initial_capital')),
        _metric('سود و زیان تحقق‌یافته', _value('realized_pnl'), pnl: true),
        _metric('سود و زیان شناور معاملات باز', _value('floating_pnl'), pnl: true),
        _metric('سرمایه فعلی', _value('current_capital'), emphasis: true),
        const SizedBox(height: 8),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('وضعیت قیمت‌های بازار', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text((_summary['price_fresh'] == true) ? 'قیمت تمام معاملات باز با موفقیت به‌روزرسانی شد.' : 'قیمت یک یا چند دارایی دریافت نشده است. سرمایه فعلی با آخرین قیمت معتبر موجود محاسبه شده و ممکن است کامل نباشد.'),
          if ((_summary['missing_symbols'] as List?)?.isNotEmpty == true)
            Text('نمادهای بدون قیمت: ${(_summary['missing_symbols'] as List).join(', ')}'),
          if (_summary['prices_updated_at'] != null)
            Text('آخرین به‌روزرسانی: ${_summary['prices_updated_at']}', textDirection: TextDirection.ltr, style: Theme.of(context).textTheme.bodySmall),
        ]))),
        const SizedBox(height: 8),
        Text('معاملات باز: ${_summary['open_trade_count'] ?? 0}  •  معاملات بسته: ${_summary['closed_trade_count'] ?? 0}'),
      ]),
    ),
  );
}
 + DecimalSettingsStore.instance.format('capital_management', field, value);
  Color _pnlColor(double value) => value > 0 ? Colors.green : value < 0 ? Colors.red : Theme.of(context).colorScheme.onSurface;

  Widget _metric(String label, double value, {bool pnl = false, bool emphasis = false}) => Card(
    child: ListTile(title: Text(label), trailing: Text(_money(value), textDirection: TextDirection.ltr,
      style: TextStyle(fontWeight: emphasis ? FontWeight.bold : FontWeight.w600, fontSize: emphasis ? 19 : 15, color: pnl ? _pnlColor(value) : null))),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('مدیریت سرمایه'), actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh), tooltip: 'به‌روزرسانی')]),
    body: _loading ? const Center(child: CircularProgressIndicator()) : RefreshIndicator(
      onRefresh: _load,
      child: ListView(padding: const EdgeInsets.all(16), children: [
        if (_error != null) ListTile(leading: const Icon(Icons.error_outline, color: Colors.red), title: const Text('خطا در دریافت اطلاعات'), subtitle: Text(_error!)),
        _metric('سرمایه اولیه', _value('initial_capital')),
        _metric('سود و زیان تحقق‌یافته', _value('realized_pnl'), pnl: true),
        _metric('سود و زیان شناور معاملات باز', _value('floating_pnl'), pnl: true),
        _metric('سرمایه فعلی', _value('current_capital'), emphasis: true),
        const SizedBox(height: 8),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('وضعیت قیمت‌های بازار', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text((_summary['price_fresh'] == true) ? 'قیمت تمام معاملات باز با موفقیت به‌روزرسانی شد.' : 'قیمت یک یا چند دارایی دریافت نشده است. سرمایه فعلی با آخرین قیمت معتبر موجود محاسبه شده و ممکن است کامل نباشد.'),
          if ((_summary['missing_symbols'] as List?)?.isNotEmpty == true)
            Text('نمادهای بدون قیمت: ${(_summary['missing_symbols'] as List).join(', ')}'),
          if (_summary['prices_updated_at'] != null)
            Text('آخرین به‌روزرسانی: ${_summary['prices_updated_at']}', textDirection: TextDirection.ltr, style: Theme.of(context).textTheme.bodySmall),
        ]))),
        const SizedBox(height: 8),
        Text('معاملات باز: ${_summary['open_trade_count'] ?? 0}  •  معاملات بسته: ${_summary['closed_trade_count'] ?? 0}'),
      ]),
    ),
  );
}
