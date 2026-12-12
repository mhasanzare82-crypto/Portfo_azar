import 'package:flutter/material.dart';
import '../../../core/number_formatting/number_format_settings.dart';
import '../../../core/typography/app_numeric_text.dart';
import '../repositories/account_repository.dart';
import 'capital_management_page.dart';
import 'profit_loss_page.dart';
import 'profit_targets_page.dart';

/// All account, capital, profit/loss and target features are reachable here.
class AccountManagementHubPage extends StatefulWidget {
  const AccountManagementHubPage({super.key});

  @override
  State<AccountManagementHubPage> createState() => _AccountManagementHubPageState();
}

class _AccountManagementHubPageState extends State<AccountManagementHubPage> {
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
    } catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      _message('بارگذاری اطلاعات حساب ناموفق بود: $error', true);
    }
  }

  void _message(String value, [bool error = false]) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(value),
      backgroundColor: error ? Colors.red : null,
    ));
  }

  Future<void> _editInitialBalance() async {
    final controller = TextEditingController(
      text: (_settings['initial_balance'] ?? 0).toString(),
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('سرمایه اولیه حساب'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'سرمایه اولیه (دلار)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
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
      } catch (error) {
        _message('ذخیره سرمایه اولیه ناموفق بود: $error', true);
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
          tooltip: 'به‌روزرسانی',
          onPressed: _reload,
          icon: const Icon(Icons.refresh),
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
                        AppNumericText(NumberFormatSettings.instance
                            .formatDollar(_settings['initial_balance'] ?? 0)),
                        IconButton(
                          tooltip: 'ویرایش سرمایه اولیه',
                          onPressed: _editInitialBalance,
                          icon: const Icon(Icons.edit_outlined),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _actionCard(
                  icon: Icons.account_balance_wallet_outlined,
                  title: 'مدیریت سرمایه',
                  subtitle: 'سرمایه فعلی، سود تحقق‌یافته، سود شناور و وضعیت قیمت‌ها',
                  onTap: () => _openPage(const CapitalManagementPage()),
                ),
                _actionCard(
                  icon: Icons.analytics_outlined,
                  title: 'گزارش سود و زیان',
                  subtitle: 'عملکرد روزانه، هفتگی، ماهانه و کل حساب',
                  onTap: () => _openPage(const ProfitLossPage()),
                ),
                _actionCard(
                  icon: Icons.flag_outlined,
                  title: 'تارگت‌های سود',
                  subtitle: 'تنظیم و پیگیری اهداف روزانه، هفتگی و ماهانه',
                  onTap: () => _openPage(const ProfitTargetsPage()),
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
      leading: CircleAvatar(child: Icon(icon)),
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
