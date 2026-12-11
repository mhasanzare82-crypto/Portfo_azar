import '../../../core/number_formatting/number_format_settings.dart';
import '../../../core/typography/app_numeric_text.dart';
import 'package:flutter/material.dart';
import '../models/asset.dart';
import '../repositories/account_repository.dart';
import '../repositories/asset_repository.dart';
import 'profit_targets_page.dart';
import 'capital_management_page.dart';
import 'settings_page.dart';
import 'profit_loss_page.dart';
import '../../../features/trade_management/screens/trade_management_page.dart';
import '../../../features/market/screens/lbank_markets_page.dart';
import '../../../features/market/screens/market_data_gateway_page.dart';

class SignalTradeDashboardPage extends StatefulWidget {
  const SignalTradeDashboardPage({super.key});
  @override
  State<SignalTradeDashboardPage> createState() => _SignalTradeDashboardPageState();
}

class _SignalTradeDashboardPageState extends State<SignalTradeDashboardPage> {
  final _accounts = AccountRepository();
  final _assetRepo = AssetRepository();
  Map<String, double> _settings = {};
  List<Asset> _assets = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    setState(() => _loading = true);
    try {
      final values = await Future.wait([
        _accounts.getAccountSummary(),
        _assetRepo.getAllAssets(),
      ]);
      if (!mounted) return;
      setState(() {
        _settings = values[0] as Map<String, double>;
        _assets = values[1] as List<Asset>;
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

  String _money(String key) => NumberFormatSettings.instance.formatDollar(_settings[key] ?? 0);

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
        final value = double.tryParse(controller.text.trim().replaceAll(',', '.'));
        if (value == null || !value.isFinite || value < 0) {
          throw const FormatException('سرمایه اولیه باید عدد معتبر و غیرمنفی باشد.');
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

  Future<void> _openCapitalManagement() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const CapitalManagementPage()));
    await _reload();
  }

  Future<void> _openProfitTargets() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfitTargetsPage()),
    );
  }

  Future<void> _openProfitLoss() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfitLossPage()),
    );
  }

  Future<void> _addAsset() async {
    final symbol = TextEditingController();
    final name = TextEditingController();
    bool enabled = true;
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: const Text('افزودن دارایی'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              controller: symbol,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(labelText: 'نماد دارایی'),
            ),
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'نام دارایی'),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('فعال'),
              value: enabled,
              onChanged: (v) => setDialog(() => enabled = v),
            ),
          ]),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('ثبت'),
            ),
          ],
        ),
      ),
    );
    if (result == true) {
      try {
        await _assetRepo.createAsset(Asset(
          assetSymbol: symbol.text,
          assetName: name.text,
          assetEnabled: enabled,
          createdAt: DateTime.now(),
        ));
        await _reload();
      } catch (e) {
        _message('ثبت دارایی ناموفق بود: $e', true);
      }
    }
    symbol.dispose();
    name.dispose();
  }

  Future<void> _delete(Asset asset) async {
    if (asset.assetId == null) return;
    try {
      await _assetRepo.deleteAsset(asset.assetId!);
      await _reload();
    } catch (e) {
      _message(e.toString(), true);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('پورتفو اصلی'),
      actions: [
        IconButton(tooltip: 'به‌روزرسانی اطلاعات', icon: const Icon(Icons.refresh_rounded), onPressed: _reload),
        IconButton(tooltip: 'تنظیمات', icon: const Icon(Icons.settings_outlined),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsPage()))),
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
                    begin: Alignment.topRight, end: Alignment.bottomLeft,
                    colors: [Color(0xFF203B43), Color(0xFF1A222E), Color(0xFF17202B)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF31534F)),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Icon(Icons.account_balance_wallet_outlined, color: Color(0xFF39C6A5), size: 20),
                    const SizedBox(width: 8),
                    const Expanded(child: Text('نمای کلی حساب', style: TextStyle(color: Color(0xFFB8C9D1), fontSize: 13))),
                    IconButton(visualDensity: VisualDensity.compact, tooltip: 'ویرایش سرمایه اولیه',
                      onPressed: _editSettings, icon: const Icon(Icons.edit_outlined, color: Color(0xFF39C6A5))),
                  ]),
                  const SizedBox(height: 14),
                  const Text('سرمایه اولیه', style: TextStyle(color: Colors.white60, fontSize: 12)),
                  const SizedBox(height: 5),
                  AppNumericText(_money('initial_balance'), style: const TextStyle(
                    color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: .2)),
                  const SizedBox(height: 14),
                  Container(height: 1, color: const Color(0xFF354B55)),
                  const SizedBox(height: 12),
                  Row(children: [
                    const Icon(Icons.layers_outlined, color: Color(0xFF39C6A5), size: 17),
                    const SizedBox(width: 7),
                    AppNumericText('${_assets.length} دارایی ثبت‌شده', style: const TextStyle(color: Color(0xFFB8C9D1), fontSize: 12)),
                    const Spacer(),
                    const Text('برای مشاهده جزئیات حساب وارد بخش‌ها شوید',
                      style: TextStyle(color: Colors.white54, fontSize: 10)),
                  ]),
                ]),
              ),
              const SizedBox(height: 24),
              _sectionHeading('مدیریت حساب', 'سرمایه و عملکرد مالی'),
              _dashboardAction(icon: Icons.account_balance_outlined, title: 'مدیریت سرمایه',
                subtitle: 'سرمایه فعلی، سود تحقق‌یافته و وضعیت حساب', onTap: _openCapitalManagement),
              _dashboardAction(icon: Icons.query_stats_rounded, title: 'مدیریت سود و زیان',
                subtitle: 'گزارش عملکرد روزانه، هفتگی، ماهانه و کل حساب', onTap: _openProfitLoss),
              _dashboardAction(icon: Icons.flag_outlined, title: 'تارگت‌های سود',
                subtitle: 'تنظیم اهداف روزانه، هفتگی و ماهانه', onTap: _openProfitTargets),
              const SizedBox(height: 18),
              _sectionHeading('معاملات', 'ثبت و پیگیری موقعیت‌ها'),
              _dashboardAction(icon: Icons.swap_horiz_rounded, title: 'مدیریت معاملات',
                subtitle: 'ثبت معامله، معاملات باز، بستن و تاریخچه',
                onTap: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const TradeManagementPage())); }),
              const SizedBox(height: 18),
              _sectionHeading('بازار و قیمت‌ها', 'داده‌های لحظه‌ای و منابع قیمت'),
              _dashboardAction(icon: Icons.show_chart_rounded, title: 'بازارهای LBank',
                subtitle: 'قیمت قراردادهای Futures و فهرست نمادها',
                onTap: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const LBankMarketsPage())); }),
              _dashboardAction(icon: Icons.hub_outlined, title: 'درگاه یکپارچه قیمت بازار',
                subtitle: 'مدیریت ۱۱ منبع قیمت و بررسی وضعیت اتصال',
                onTap: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const MarketDataGatewayPage())); }),
              const SizedBox(height: 18),
              Row(children: [
                Expanded(child: _sectionHeading('دارایی‌ها', 'فهرست دارایی‌های حساب')),
                IconButton.filledTonal(tooltip: 'افزودن دارایی', onPressed: _addAsset, icon: const Icon(Icons.add_rounded)),
              ]),
              if (_assets.isEmpty)
                Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(children: const [
                  Icon(Icons.inbox_outlined, size: 30, color: Colors.white38), SizedBox(height: 8),
                  Text('هنوز دارایی‌ای ثبت نشده است.', style: TextStyle(color: Colors.white60)),
                ])))
              else
                ..._assets.map((asset) => Card(child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0x2639C6A5),
                    child: Icon(asset.assetEnabled ? Icons.currency_exchange : Icons.pause_rounded,
                      color: asset.assetEnabled ? const Color(0xFF39C6A5) : Colors.white54),
                  ),
                  title: Text(asset.assetSymbol, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(asset.assetName, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) async {
                      if (value == 'toggle' && asset.assetId != null) {
                        await _assetRepo.setAssetEnabled(asset.assetId!, !asset.assetEnabled);
                        await _reload();
                      } else if (value == 'delete') { await _delete(asset); }
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(value: 'toggle', child: Text(asset.assetEnabled ? 'غیرفعال کردن' : 'فعال کردن')),
                      const PopupMenuItem(value: 'delete', child: Text('حذف')),
                    ],
                  ),
                ))),
            ],
          ),
        ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _addAsset, icon: const Icon(Icons.add_rounded), label: const Text('افزودن دارایی')),
  );

  Widget _sectionHeading(String title, String subtitle) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      const SizedBox(height: 3),
      Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 11)),
    ]),
  );

  Widget _dashboardAction({required IconData icon, required String title,
    required String subtitle, required VoidCallback onTap}) => Card(
    child: ListTile(
      onTap: onTap,
      leading: Container(width: 42, height: 42,
        decoration: BoxDecoration(color: const Color(0x2639C6A5), borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: const Color(0xFF39C6A5))),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
      subtitle: Padding(padding: const EdgeInsets.only(top: 4),
        child: Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 11))),
      trailing: const Icon(Icons.chevron_left_rounded, color: Colors.white54),
    ),
  );
}
