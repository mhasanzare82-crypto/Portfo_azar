import 'package:flutter/material.dart';
import 'account_management_hub_page.dart';
import 'account_overview_card.dart';
import 'markets_management_page.dart';
import 'settings_page.dart';
import '../../../features/trade_management/screens/trade_management_page.dart';

class ClassicAccountManagementPage extends StatelessWidget {
  const ClassicAccountManagementPage({super.key});

  Future<void> _openPage(BuildContext context, Widget page) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('مدیریت حساب'),
      actions: [
        IconButton(
          tooltip: 'تنظیمات',
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => _openPage(context, const SettingsPage()),
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const AccountOverviewCard(),
        _actionCard(
          context,
          icon: Icons.account_balance_wallet_outlined,
          title: 'مدیریت حساب',
          subtitle: 'مدیریت سرمایه، گزارش سود و زیان و تمام تارگت‌های سود',
          page: const AccountManagementHubPage(),
        ),
        _actionCard(
          context,
          icon: Icons.swap_horiz_rounded,
          title: 'مدیریت معاملات',
          subtitle: 'نمای کلی، ثبت معامله جدید، معاملات باز و تاریخچه',
          page: const TradeManagementPage(),
        ),
        _actionCard(
          context,
          icon: Icons.hub_outlined,
          title: 'بازارها',
          subtitle: 'درگاه یکپارچه قیمت بازار، منابع، وضعیت اتصال و عیب‌یابی',
          page: const MarketsManagementPage(),
        ),
      ],
    ),
  );

  Widget _actionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget page,
  }) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: ListTile(
      minVerticalPadding: 20,
      leading: CircleAvatar(child: Icon(icon)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Text(subtitle),
      ),
      trailing: const Icon(Icons.chevron_left_rounded),
      onTap: () => _openPage(context, page),
    ),
  );
}
