import '../../../core/number_formatting/number_format_settings.dart';
import 'package:flutter/material.dart';
import '../repositories/account_repository.dart';
import 'capital_management_page.dart';
import 'profit_loss_management_page.dart';
import 'markets_management_page.dart';
import 'settings_page.dart';
import '../../../features/trade_management/screens/trade_management_page.dart';
import '../../../core/typography/app_numeric_text.dart';

class ClassicAccountManagementPage extends StatefulWidget {
  const ClassicAccountManagementPage({super.key});
  @override
  State<ClassicAccountManagementPage> createState() => _ClassicAccountManagementPageState();
}

class _ClassicAccountManagementPageState extends State<ClassicAccountManagementPage> {
  final _accounts = AccountRepository();
  Map<String, double> _settings = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    if (mounted) setState(() => _loading = true);
    try {
      final values = await _accounts.getAccountSummary();
      if (!mounted) return;
      setState(() {
        _settings = values;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      _message('بارگذاری ناموفق بود: $e', true);
    }
  }

  void _message(String value, [bool error = false]) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(value),
      backgroundColor: error ? Colors.red : null,
    ));
  }

  String _money(String key) => NumberFormatSettings.instance
      .formatDollar(_settings[key] ?? 0);

  Future<void> _editSettings() async {
    final controller = TextEditingController(
      text: (_settings['initial_balance'] ?? 0).toString(),
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('سرمایه اولیه حساب'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'سرمایه اولیه (دلار)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('ذخیره'),
          ),
        ],
      ),
    );
    if (saved == true) {
      try {
        final value = double.tryParse(
          controller.text.trim().replaceAll(',', '.'),
        );
        if (value == null || !value.isFinite || value < 0) {
          throw const FormatException(
            'سرمایه اولیه باید عدد معتبر و غیرمنفی باشد.',
          );
        }
        await _accounts.saveAccountSettings(
          initialBalance: value,
          dailyTargetAmount: _settings['daily_target_amount'] ?? 0,
          weeklyTargetAmount: _settings['weekly_target_amount'] ?? 0,
          monthlyTargetAmount: _settings['monthly_target_amount'] ?? 0,
        );
        await _reload();
      } catch (e) {
        _message('ذخیره ناموفق بود: $e', true);
      }
    }
    controller.dispose();
  }

  Future<void> _openPage(Widget page) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
    if (mounted) await _reload();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('مدیریت حساب'),
      actions: [
        IconButton(
          tooltip: 'تنظیمات',
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SettingsPage()),
          ),
        ),
      ],
    ),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ListTile(
                    title: const Text('سرمایه اولیه حساب'),
                    subtitle: const Text('موجودی مبنای محاسبات حساب'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppNumericText(_money('initial_balance')),
                        IconButton(
                          onPressed: _editSettings,
                          icon: const Icon(Icons.edit_outlined),
                          tooltip: 'ویرایش سرمایه اولیه',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _actionCard(
                  icon: Icons.account_balance_wallet_outlined,
                  title: 'مدیریت سرمایه',
                  subtitle: 'سرمایه فعلی، سود تحقق‌یافته و وضعیت حساب',
                  onTap: () => _openPage(const CapitalManagementPage()),
                ),
                _actionCard(
                  icon: Icons.analytics_outlined,
                  title: 'مدیریت سود و زیان',
                  subtitle: 'گزارش عملکرد و تارگت‌های سود در یک بخش',
                  onTap: () => _openPage(const ProfitLossManagementPage()),
                ),
                _actionCard(
                  icon: Icons.swap_horiz_rounded,
                  title: 'معاملات',
                  subtitle: 'ثبت معامله، معاملات باز، بستن و تاریخچه',
                  onTap: () => _openPage(const TradeManagementPage()),
                ),
                _actionCard(
                  icon: Icons.show_chart_rounded,
                  title: 'بازارها',
                  subtitle: 'بازارها و درگاه یکپارچه قیمت بازار',
                  onTap: () => _openPage(const MarketsManagementPage()),
                ),
              ],
            ),
          ),
  );

  Widget _actionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: ListTile(
      minVerticalPadding: 18,
      leading: CircleAvatar(
        child: Icon(icon),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Text(subtitle),
      ),
      trailing: const Icon(Icons.chevron_left_rounded),
      onTap: onTap,
    ),
  );
}
