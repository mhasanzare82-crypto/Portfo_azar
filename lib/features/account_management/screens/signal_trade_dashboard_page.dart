import 'package:flutter/material.dart';
import 'account_management_hub_page.dart';
import 'account_overview_card.dart';
import 'markets_management_page.dart';
import 'settings_page.dart';
import '../../../features/trade_management/screens/trade_management_page.dart';

class SignalTradeDashboardPage extends StatelessWidget {
  const SignalTradeDashboardPage({super.key});

  Future<void> _openPage(BuildContext context, Widget page) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('پورتفو اصلی'),
      actions: [
        IconButton(
          tooltip: 'تنظیمات',
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => _openPage(context, const SettingsPage()),
        ),
        const SizedBox(width: 4),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        const AccountOverviewCard(),
        _dashboardCard(
          context,
          icon: Icons.account_balance_wallet_outlined,
          title: 'مدیریت حساب',
          subtitle: 'مدیریت سرمایه، گزارش سود و زیان و تمام تارگت‌های سود',
          page: const AccountManagementHubPage(),
        ),
        _dashboardCard(
          context,
          icon: Icons.swap_horiz_rounded,
          title: 'مدیریت معاملات',
          subtitle: 'نمای کلی، ثبت معامله جدید، معاملات باز و تاریخچه',
          page: const TradeManagementPage(),
        ),
        _dashboardCard(
          context,
          icon: Icons.hub_outlined,
          title: 'بازارها',
          subtitle: 'درگاه یکپارچه قیمت بازار، منابع، وضعیت اتصال و عیب‌یابی',
          page: const MarketsManagementPage(),
        ),
      ],
    ),
  );

  Widget _dashboardCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget page,
  }) => Card(
    margin: const EdgeInsets.only(bottom: 14),
    child: ListTile(
      minVerticalPadding: 22,
      leading: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: const Color(0x2639C6A5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: const Color(0xFF39C6A5)),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Text(
          subtitle,
          style: const TextStyle(color: Colors.white54, fontSize: 12),
        ),
      ),
      trailing: const Icon(Icons.chevron_left_rounded, color: Colors.white54),
      onTap: () => _openPage(context, page),
    ),
  );
}
