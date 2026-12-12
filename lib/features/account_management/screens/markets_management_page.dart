import 'package:flutter/material.dart';
import '../../../features/market/screens/lbank_markets_page.dart';
import '../../../features/market/screens/market_data_gateway_page.dart';

/// Keeps exchange markets and the unified multi-provider price gateway together.
class MarketsManagementPage extends StatelessWidget {
  const MarketsManagementPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('بازارها')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _sectionCard(
          icon: Icons.show_chart_rounded,
          title: 'بازارها',
          subtitle: 'قیمت لحظه‌ای قراردادهای Futures و فهرست نمادهای LBank',
          page: const LBankMarketsPage(),
        ),
        _sectionCard(
          icon: Icons.hub_outlined,
          title: 'درگاه یکپارچه قیمت بازار',
          subtitle: 'مدیریت و بررسی دریافت قیمت از ۱۱ منبع بازار',
          page: const MarketDataGatewayPage(),
        ),
      ],
    ),
  );

  Widget _sectionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget page,
  }) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: Builder(
      builder: (context) => ListTile(
        minVerticalPadding: 18,
        leading: CircleAvatar(child: Icon(icon)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(subtitle),
        ),
        trailing: const Icon(Icons.chevron_left_rounded),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        ),
      ),
    ),
  );
}
