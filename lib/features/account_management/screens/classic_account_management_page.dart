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

class ClassicAccountManagementPage extends StatefulWidget {
  const ClassicAccountManagementPage({super.key});
  @override
  State<ClassicAccountManagementPage> createState() => _ClassicAccountManagementPageState();
}

class _ClassicAccountManagementPageState extends State<ClassicAccountManagementPage> {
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
              padding: const EdgeInsets.all(16),
              children: [
                Row(children: [
                  Expanded(
                    child: AppNumericText('سرمایه حساب',
                        style: Theme.of(context).textTheme.titleLarge),
                  ),
                  IconButton(
                    onPressed: _editSettings,
                    icon: const Icon(Icons.edit),
                    tooltip: 'ویرایش سرمایه اولیه',
                  ),
                ]),
                _row('سرمایه اولیه', _money('initial_balance')),
                Card(child: ListTile(leading: const Icon(Icons.account_balance_wallet_outlined), title: const Text('مدیریت سرمایه و سرمایه فعلی'), subtitle: const Text('مشاهده سود تحقق‌یافته و وضعیت سرمایه؛ بدون وابستگی به قیمت زنده'), trailing: const Icon(Icons.chevron_left), onTap: _openCapitalManagement)),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.analytics_outlined),
                    title: const Text('مدیریت سود و زیان'),
                    subtitle: const Text('گزارش سود و ضرر تحقق‌یافته روزانه، هفتگی، ماهانه و کل حساب'),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: _openProfitLoss,
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.swap_horiz),
                    title: const Text('مدیریت معاملات'),
                    subtitle: const Text('ثبت معامله، معاملات باز، بستن معاملات و تاریخچه'),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () async {
                      await Navigator.push(context, MaterialPageRoute(
                        builder: (_) => const TradeManagementPage(),
                      ));
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.show_chart),
                    title: const Text('بازارها'),
                    subtitle: const Text('قیمت لحظه‌ای تمام قراردادهای Futures در LBank'),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () async {
                      await Navigator.push(context, MaterialPageRoute(
                        builder: (_) => const LBankMarketsPage(),
                      ));
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.cloud_sync_outlined),
                    title: const Text('درگاه یکپارچه قیمت بازار'),
                    subtitle: const Text('دریافت مستقل قیمت از ۱۱ منبع و بررسی وضعیت اتصال هر منبع'),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () async {
                      await Navigator.push(context, MaterialPageRoute(
                        builder: (_) => const MarketDataGatewayPage(),
                      ));
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.flag_outlined),
                    title: const Text('مدیریت تارگت‌های سود'),
                    subtitle: const Text(
                      'تنظیم تارگت روزانه، هفتگی و ماهانه و مشاهده میزان تحقق',
                    ),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: _openProfitTargets,
                  ),
                ),
                const SizedBox(height: 20),
                Row(children: [
                  Expanded(
                    child: Text('دارایی‌ها',
                        style: Theme.of(context).textTheme.titleLarge),
                  ),
                  IconButton(
                    onPressed: _addAsset,
                    icon: const Icon(Icons.add),
                    tooltip: 'افزودن دارایی',
                  ),
                ]),
                if (_assets.isEmpty)
                  const ListTile(title: Text('دارایی‌ای ثبت نشده است.')),
                ..._assets.map((a) => Card(
                  child: ListTile(
                    title: Text(a.assetSymbol),
                    subtitle: Text(a.assetName),
                    leading: Icon(a.assetEnabled
                        ? Icons.check_circle_outline
                        : Icons.pause_circle_outline),
                    trailing: PopupMenuButton<String>(
                      onSelected: (v) async {
                        if (v == 'toggle' && a.assetId != null) {
                          await _assetRepo.setAssetEnabled(
                              a.assetId!, !a.assetEnabled);
                          await _reload();
                        } else if (v == 'delete') {
                          await _delete(a);
                        }
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'toggle',
                          child: Text(a.assetEnabled
                              ? 'غیرفعال کردن'
                              : 'فعال کردن'),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('حذف'),
                        ),
                      ],
                    ),
                  ),
                )),
              ],
            ),
          ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _addAsset,
      icon: const Icon(Icons.add),
      label: const Text('افزودن دارایی'),
    ),
  );

  Widget _row(String label, String value) => Card(
    child: ListTile(title: Text(label), trailing: AppNumericText(value)),
  );
}
