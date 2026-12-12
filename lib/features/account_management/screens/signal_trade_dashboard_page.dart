import '../../../core/number_formatting/number_format_settings.dart';
import '../../../core/typography/app_numeric_text.dart';
import 'package:flutter/material.dart';
import '../repositories/account_repository.dart';
import 'profit_loss_management_page.dart';
import 'capital_management_page.dart';
import 'settings_page.dart';
import 'markets_management_page.dart';
import '../../../features/trade_management/screens/trade_management_page.dart';

class SignalTradeDashboardPage extends StatefulWidget {
  const SignalTradeDashboardPage({super.key});
  @override
  State<SignalTradeDashboardPage> createState() => _SignalTradeDashboardPageState();
}

class _SignalTradeDashboardPageState extends State<SignalTradeDashboardPage> {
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
      title: const Text('پورتفو اصلی'),
      actions: [
        IconButton(
          tooltip: 'به‌روزرسانی اطلاعات',
          icon: const Icon(Icons.refresh_rounded),
          onPressed: _reload,
        ),
        IconButton(
          tooltip: 'تنظیمات',
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SettingsPage()),
          ),
        ),
        const SizedBox(width: 4),
      ],
    ),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [
                        Color(0xFF203B43),
                        Color(0xFF1A222E),
                        Color(0xFF17202B),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF31534F)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.account_balance_wallet_outlined,
                            color: Color(0xFF39C6A5),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'نمای کلی حساب',
                              style: TextStyle(
                                color: Color(0xFFB8C9D1),
                                fontSize: 13,
                              ),
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: 'ویرایش سرمایه اولیه',
                            onPressed: _editSettings,
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: Color(0xFF39C6A5),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'سرمایه اولیه',
                        style: TextStyle(color: Colors.white60, fontSize: 12),
                      ),
                      const SizedBox(height: 5),
                      AppNumericText(
                        _money('initial_balance'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          letterSpacing: .2,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _dashboardAction(
                  icon: Icons.account_balance_outlined,
                  title: 'مدیریت سرمایه',
                  subtitle: 'سرمایه فعلی، سود تحقق‌یافته و وضعیت حساب',
                  onTap: () => _openPage(const CapitalManagementPage()),
                ),
                _dashboardAction(
                  icon: Icons.query_stats_rounded,
                  title: 'مدیریت سود و زیان',
                  subtitle: 'گزارش سود و زیان و تمام تارگت‌های سود',
                  onTap: () => _openPage(const ProfitLossManagementPage()),
                ),
                _dashboardAction(
                  icon: Icons.swap_horiz_rounded,
                  title: 'معاملات',
                  subtitle: 'ثبت معامله، معاملات باز، بستن و تاریخچه',
                  onTap: () => _openPage(const TradeManagementPage()),
                ),
                _dashboardAction(
                  icon: Icons.hub_outlined,
                  title: 'بازارها',
                  subtitle: 'بازارها و درگاه یکپارچه قیمت بازار',
                  onTap: () => _openPage(const MarketsManagementPage()),
                ),
              ],
            ),
          ),
  );

  Widget _dashboardAction({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: ListTile(
      minVerticalPadding: 18,
      onTap: onTap,
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0x2639C6A5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: const Color(0xFF39C6A5)),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Text(
          subtitle,
          style: const TextStyle(color: Colors.white54, fontSize: 11),
        ),
      ),
      trailing: const Icon(
        Icons.chevron_left_rounded,
        color: Colors.white54,
      ),
    ),
  );
}
