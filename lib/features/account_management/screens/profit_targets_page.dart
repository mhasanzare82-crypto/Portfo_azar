import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/live_price_settings_store.dart';
import '../../../core/decimal_settings_store.dart';
import '../../../widgets/decimal_settings_button.dart';
import '../repositories/profit_targets_repository.dart';
import '../../../widgets/signed_number_style.dart';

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
  bool _dailyEdited = false;
  bool _weeklyEdited = false;
  bool _monthlyEdited = false;
  Timer? _priceTimer;
  bool _summaryRequestInFlight = false;
  final _priceSettings = LivePriceSettingsStore.instance;

  @override
  void initState() {
    super.initState();
    DecimalSettingsStore.instance.loadPage('profit_targets').then((_) {
      if (mounted) setState(() {});
    });
    _priceSettings.intervalSeconds.addListener(_restartPriceTimer);
    _initializeLiveSummary();
  }

  Future<void> _initializeLiveSummary() async {
    await _priceSettings.load();
    if (!mounted) return;
    await _load();
    _restartPriceTimer();
  }

  void _restartPriceTimer() {
    _priceTimer?.cancel();
    if (!mounted) return;
    _priceTimer = Timer.periodic(
      Duration(seconds: _priceSettings.intervalSeconds.value),
      (_) => _load(),
    );
  }

  @override
  void dispose() {
    _priceTimer?.cancel();
    _priceSettings.intervalSeconds.removeListener(_restartPriceTimer);
    _dailyController.dispose();
    _weeklyController.dispose();
    _monthlyController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (_summaryRequestInFlight) return;
    _summaryRequestInFlight = true;
    try {
      final data = await _repository.getSummary();
      if (!mounted) return;
      setState(() {
        _summary = data;
        if (!_dailyEdited) _dailyController.text = _format(data['daily_target_percent'] ?? 0, 'daily_target_percent');
        if (!_weeklyEdited) _weeklyController.text = _format(data['weekly_target_percent'] ?? 0, 'weekly_target_percent');
        if (!_monthlyEdited) _monthlyController.text = _format(data['monthly_target_percent'] ?? 0, 'monthly_target_percent');
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      _message('دریافت اطلاعات تارگت‌ها ناموفق بود: $error', true);
    } finally {
      _summaryRequestInFlight = false;
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    final daily = _dailyEdited ? _parse(_dailyController.text) : _summary['daily_target_percent'];
    final weekly = _weeklyEdited ? _parse(_weeklyController.text) : _summary['weekly_target_percent'];
    final monthly = _monthlyEdited ? _parse(_monthlyController.text) : _summary['monthly_target_percent'];
    if (daily == null || weekly == null || monthly == null || daily < 0 || weekly < 0 || monthly < 0) {
      _message('درصد هر سه تارگت باید عدد معتبر و غیرمنفی باشد.', true);
      return;
    }
    setState(() => _saving = true);
    try {
      await _repository.saveTargets(dailyPercent: daily, weeklyPercent: weekly, monthlyPercent: monthly);
      _dailyEdited = false;
      _weeklyEdited = false;
      _monthlyEdited = false;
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

  String _format(double value, String field) =>
      DecimalSettingsStore.instance.format('profit_targets', field, value);
  String _money(double value, String field) =>
      r'$' + DecimalSettingsStore.instance.format('profit_targets', field, value);

  void _message(String value, [bool error = false]) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(value),
        backgroundColor: error ? Colors.red : null,
      ));
  }

  Widget _targetField(TextEditingController controller, String label) => TextField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    textDirection: TextDirection.ltr,
    onChanged: (value) {
      if (identical(controller, _dailyController)) _dailyEdited = true;
      if (identical(controller, _weeklyController)) _weeklyEdited = true;
      if (identical(controller, _monthlyController)) _monthlyEdited = true;
    },
    decoration: InputDecoration(labelText: label, suffixText: '%', border: const OutlineInputBorder()),
  );

  Widget _performance(String title, String prefix, String pnlKey, String amountKey, String progressKey) {
    final pnl = _summary[pnlKey] ?? 0;
    final amount = _summary[amountKey] ?? 0;
    final progress = _summary[progressKey] ?? 0;
    final color = signedNumberColor(context, pnl);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            _valueRow('سود/زیان تحقق‌یافته', _money(pnl, '${prefix}_pnl'), color),
            _valueRow('مبلغ تارگت', _money(amount, '${prefix}_target_amount'), signedNumberColor(context, amount)),
            _valueRow('میزان تحقق', '${_format(progress, '${prefix}_progress')}%', signedNumberColor(context, progress)),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: (progress / 100).clamp(0.0, 1.0).toDouble(), minHeight: 9),
            if (amount <= 0)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('برای نمایش درصد تحقق، سرمایه اولیه و درصد تارگت را تنظیم کنید.', style: TextStyle(fontSize: 12)),
              ),
          ],
        ),
      ),
    );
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
    appBar: AppBar(
      title: const Text('مدیریت تارگت‌های سود'),
      actions: [
        DecimalSettingsButton(
          pageKey: 'profit_targets',
          fields: const {
            'daily_target_percent': 'درصد تارگت روزانه',
            'weekly_target_percent': 'درصد تارگت هفتگی',
            'monthly_target_percent': 'درصد تارگت ماهانه',
            'today_pnl': 'سود/زیان امروز',
            'today_target_amount': 'مبلغ تارگت امروز',
            'today_progress': 'درصد تحقق امروز',
            'week_pnl': 'سود/زیان این هفته',
            'week_target_amount': 'مبلغ تارگت این هفته',
            'week_progress': 'درصد تحقق این هفته',
            'month_pnl': 'سود/زیان این ماه',
            'month_target_amount': 'مبلغ تارگت این ماه',
            'month_progress': 'درصد تحقق این ماه',
            'open_floating_pnl': 'سود و زیان شناور معاملات باز',
            'open_floating_roi_percent': 'درصد بازده شناور معاملات باز',
          },
          onChanged: () => setState(() {}),
        ),
      ],
    ),
    body: _loading ? const Center(child: CircularProgressIndicator()) : RefreshIndicator(
      onRefresh: _load,
      child: ListView(padding: const EdgeInsets.all(16), children: [
        Text('تنظیم تارگت‌ها', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text('درصد هر تارگت نسبت به سرمایه اولیه محاسبه می‌شود. فقط سود و زیان معاملات بسته‌شده در میزان تحقق لحاظ می‌شود.', style: Theme.of(context).textTheme.bodySmall),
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
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('سود و زیان لحظه‌ای معاملات باز', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                _valueRow(
                  'سود/زیان شناور',
                  _money(_summary['open_floating_pnl'] ?? 0, 'open_floating_pnl') + ' USD',
                  signedNumberColor(context, _summary['open_floating_pnl'] ?? 0),
                ),
                _valueRow(
                  'درصد بازده شناور',
                  _format(_summary['open_floating_roi_percent'] ?? 0, 'open_floating_roi_percent') + '%',
                  signedNumberColor(context, _summary['open_floating_roi_percent'] ?? 0),
                ),
                const SizedBox(height: 4),
                Text(
                  'این مقادیر با قیمت لحظه‌ای LBank و طبق فاصله به‌روزرسانی تعیین‌شده در تنظیمات محاسبه می‌شوند. در صورت قطعی ارتباط، ممکن است موقتاً صفر نمایش داده شوند.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text('عملکرد تارگت‌ها', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        _performance('امروز', 'today', 'today_pnl', 'daily_target_amount', 'daily_progress'),
        _performance('این هفته', 'week', 'week_pnl', 'weekly_target_amount', 'weekly_progress'),
        _performance('این ماه', 'month', 'month_pnl', 'monthly_target_amount', 'monthly_progress'),
      ]),
    ),
  );
}
