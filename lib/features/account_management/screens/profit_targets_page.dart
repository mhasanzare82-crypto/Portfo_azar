import 'package:flutter/material.dart';
import '../../../core/decimal_settings_store.dart';
import '../../../widgets/decimal_settings_button.dart';
import '../repositories/profit_targets_repository.dart';

class ProfitTargetsPage extends StatefulWidget {
  const ProfitTargetsPage({super.key});
  @override
  State<ProfitTargetsPage> createState() => _ProfitTargetsPageState();
}

class _ProfitTargetsPageState extends State<ProfitTargetsPage> {
  final _repository = ProfitTargetsRepository();
  final _dailyController = TextEditingController();
  final _weeklyController = TextEditingController();
  final _monthlyController = TextEditingController();
  Map<String, double> _summary = {};
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() { super.initState(); DecimalSettingsStore.instance.loadPage('profit_targets').then((_) { if (mounted) setState(() {}); }); _load(); }

  @override
  void dispose() {
    _dailyController.dispose(); _weeklyController.dispose(); _monthlyController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final data = await _repository.getSummary();
      if (!mounted) return;
      setState(() {
        _summary = data;
        _dailyController.text = _format(data['daily_target_percent'] ?? 0, 'daily_target_percent');
        _weeklyController.text = _format(data['weekly_target_percent'] ?? 0, 'weekly_target_percent');
        _monthlyController.text = _format(data['monthly_target_percent'] ?? 0, 'monthly_target_percent');
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      _message('دریافت اطلاعات تارگت‌ها ناموفق بود: $error', true);
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    final daily = _parse(_dailyController.text);
    final weekly = _parse(_weeklyController.text);
    final monthly = _parse(_monthlyController.text);
    if (daily == null || weekly == null || monthly == null || daily < 0 || weekly < 0 || monthly < 0) {
      _message('درصد هر سه تارگت باید عدد معتبر و غیرمنفی باشد.', true);
      return;
    }
    setState(() => _saving = true);
    try {
      await _repository.saveTargets(dailyPercent: daily, weeklyPercent: weekly, monthlyPercent: monthly);
      await _load();
      if (!mounted) return;
      setState(() => _saving = false);
      _message('تارگت‌ها با موفقیت ذخیره شدند.');
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      _message('ذخیره تارگت‌ها ناموفق بود: $error', true);
    }
  }

  double? _parse(String value) {
    final parsed = double.tryParse(value.trim().replaceAll(',', '.'));
    return parsed != null && parsed.isFinite ? parsed : null;
  }
  String _format(double value, String field) => DecimalSettingsStore.instance.format('profit_targets', field, value);
  String _money(double value, String field) => '\

  void _message(String value, [bool error = false]) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)..hideCurrentSnackBar()..showSnackBar(SnackBar(
      content: Text(value), backgroundColor: error ? Colors.red : null,
    ));
  }

  Widget _targetField(TextEditingController controller, String label) => TextField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    textDirection: TextDirection.ltr,
    decoration: InputDecoration(labelText: label, suffixText: '%', border: const OutlineInputBorder()),
  );

  Widget _performance(String title, String pnlKey, String amountKey, String progressKey) {
    final pnl = _summary[pnlKey] ?? 0;
    final amount = _summary[amountKey] ?? 0;
    final progress = _summary[progressKey] ?? 0;
    final color = pnl > 0 ? Colors.green : (pnl < 0 ? Colors.red : null);
    return Card(child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        _valueRow('سود/زیان تحقق‌یافته', _money(pnl, '${title}_pnl'), color),
        _valueRow('مبلغ تارگت', _money(amount, '${title}_target_amount'), null),
        _valueRow('میزان تحقق', _format(progress, '${title}_progress') + '%', progress >= 100 ? Colors.green : null),
        const SizedBox(height: 8),
        LinearProgressIndicator(value: (progress / 100).clamp(0.0, 1.0).toDouble(), minHeight: 9),
        if (amount <= 0)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('برای نمایش درصد تحقق، سرمایه اولیه و درصد تارگت را تنظیم کنید.', style: TextStyle(fontSize: 12)),
          ),
      ]),
    ));
  }

  Widget _valueRow(String label, String value, Color? color) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [
      Expanded(child: Text(label)),
      Text(value, textDirection: TextDirection.ltr, style: TextStyle(fontWeight: FontWeight.w600, color: color)),
    ]),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('مدیریت تارگت‌های سود'), actions: [DecimalSettingsButton(pageKey: 'profit_targets', fields: const {'امروز_pnl': 'سود/زیان امروز', 'امروز_target_amount': 'مبلغ تارگت امروز', 'امروز_progress': 'درصد تحقق امروز', 'این هفته_pnl': 'سود/زیان این هفته', 'این هفته_target_amount': 'مبلغ تارگت این هفته', 'این هفته_progress': 'درصد تحقق این هفته', 'این ماه_pnl': 'سود/زیان این ماه', 'این ماه_target_amount': 'مبلغ تارگت این ماه', 'این ماه_progress': 'درصد تحقق این ماه', 'daily_target_percent': 'درصد تارگت روزانه', 'weekly_target_percent': 'درصد تارگت هفتگی', 'monthly_target_percent': 'درصد تارگت ماهانه'} )]),
    body: _loading ? const Center(child: CircularProgressIndicator()) : RefreshIndicator(
      onRefresh: _load,
      child: ListView(padding: const EdgeInsets.all(16), children: [
        Text('تنظیم تارگت‌ها', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text('درصد هر تارگت نسبت به سرمایه اولیه محاسبه می‌شود. فقط سود و زیان معاملات بسته‌شده در میزان تحقق لحاظ می‌شود.',
          style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 16),
        _targetField(_dailyController, 'تارگت روزانه'),
        const SizedBox(height: 12),
        _targetField(_weeklyController, 'تارگت هفتگی'),
        const SizedBox(height: 12),
        _targetField(_monthlyController, 'تارگت ماهانه'),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _saving ? null : _save,
          icon: _saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.save_outlined),
          label: Text(_saving ? 'در حال ذخیره...' : 'ذخیره تارگت‌ها'),
        ),
        const SizedBox(height: 24),
        Text('عملکرد تارگت‌ها', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        _performance('امروز', 'today_pnl', 'daily_target_amount', 'daily_progress'),
        _performance('این هفته', 'week_pnl', 'weekly_target_amount', 'weekly_progress'),
        _performance('این ماه', 'month_pnl', 'monthly_target_amount', 'monthly_progress'),
      ]),
    ),
  );
}
 + DecimalSettingsStore.instance.format('profit_targets', field, value);

  void _message(String value, [bool error = false]) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)..hideCurrentSnackBar()..showSnackBar(SnackBar(
      content: Text(value), backgroundColor: error ? Colors.red : null,
    ));
  }

  Widget _targetField(TextEditingController controller, String label) => TextField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    textDirection: TextDirection.ltr,
    decoration: InputDecoration(labelText: label, suffixText: '%', border: const OutlineInputBorder()),
  );

  Widget _performance(String title, String pnlKey, String amountKey, String progressKey) {
    final pnl = _summary[pnlKey] ?? 0;
    final amount = _summary[amountKey] ?? 0;
    final progress = _summary[progressKey] ?? 0;
    final color = pnl > 0 ? Colors.green : (pnl < 0 ? Colors.red : null);
    return Card(child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        _valueRow('سود/زیان تحقق‌یافته', _money(pnl), color),
        _valueRow('مبلغ تارگت', _money(amount), null),
        _valueRow('میزان تحقق', _format(progress) + '%', progress >= 100 ? Colors.green : null),
        const SizedBox(height: 8),
        LinearProgressIndicator(value: (progress / 100).clamp(0.0, 1.0).toDouble(), minHeight: 9),
        if (amount <= 0)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('برای نمایش درصد تحقق، سرمایه اولیه و درصد تارگت را تنظیم کنید.', style: TextStyle(fontSize: 12)),
          ),
      ]),
    ));
  }

  Widget _valueRow(String label, String value, Color? color) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [
      Expanded(child: Text(label)),
      Text(value, textDirection: TextDirection.ltr, style: TextStyle(fontWeight: FontWeight.w600, color: color)),
    ]),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('مدیریت تارگت‌های سود')),
    body: _loading ? const Center(child: CircularProgressIndicator()) : RefreshIndicator(
      onRefresh: _load,
      child: ListView(padding: const EdgeInsets.all(16), children: [
        Text('تنظیم تارگت‌ها', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text('درصد هر تارگت نسبت به سرمایه اولیه محاسبه می‌شود. فقط سود و زیان معاملات بسته‌شده در میزان تحقق لحاظ می‌شود.',
          style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 16),
        _targetField(_dailyController, 'تارگت روزانه'),
        const SizedBox(height: 12),
        _targetField(_weeklyController, 'تارگت هفتگی'),
        const SizedBox(height: 12),
        _targetField(_monthlyController, 'تارگت ماهانه'),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _saving ? null : _save,
          icon: _saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.save_outlined),
          label: Text(_saving ? 'در حال ذخیره...' : 'ذخیره تارگت‌ها'),
        ),
        const SizedBox(height: 24),
        Text('عملکرد تارگت‌ها', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        _performance('امروز', 'today_pnl', 'daily_target_amount', 'daily_progress'),
        _performance('این هفته', 'week_pnl', 'weekly_target_amount', 'weekly_progress'),
        _performance('این ماه', 'month_pnl', 'monthly_target_amount', 'monthly_progress'),
      ]),
    ),
  );
}
