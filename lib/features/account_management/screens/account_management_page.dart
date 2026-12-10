import 'package:flutter/material.dart';

import '../models/asset.dart';
import '../repositories/account_repository.dart';
import '../repositories/asset_repository.dart';
import '../repositories/capital_management_repository.dart';

class AccountManagementPage extends StatefulWidget {
  const AccountManagementPage({super.key});

  @override
  State<AccountManagementPage> createState() => _AccountManagementPageState();
}

class _AccountManagementPageState extends State<AccountManagementPage> {
  final _accounts = AccountRepository();
  final _assetRepo = AssetRepository();
  final _capitalRepo = CapitalManagementRepository();

  Map<String, double> _settings = {};
  Map<String, double> _capital = {};
  List<Asset> _assets = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    if (mounted) setState(() => _loading = true);
    try {
      final settings = await _accounts.getAccountSummary();
      final assets = await _assetRepo.getAllAssets();
      final capital = await _capitalRepo.getCapitalSummary();
      if (!mounted) return;
      setState(() {
        _settings = settings;
        _assets = assets;
        _capital = capital;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      _message('بارگذاری ناموفق بود: $error', true);
    }
  }

  void _message(String value, [bool error = false]) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(value),
        backgroundColor: error ? Colors.red : null,
      ),
    );
  }

  String _money(Map<String, double> values, String key) {
    return '\u0024${(values[key] ?? 0).toStringAsFixed(2)}';
  }

  Future<void> _editSettings() async {
    const keys = [
      'سرمایه اولیه',
      'تارگت روزانه',
      'تارگت هفتگی',
      'تارگت ماهانه',
    ];
    const settingKeys = [
      'initial_balance',
      'daily_target_amount',
      'weekly_target_amount',
      'monthly_target_amount',
    ];
    final controllers = List.generate(
      settingKeys.length,
      (index) => TextEditingController(
        text: (_settings[settingKeys[index]] ?? 0).toString(),
      ),
    );

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تنظیمات سرمایه و تارگت‌ها'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              keys.length,
              (index) => TextField(
                controller: controllers[index],
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: keys[index]),
              ),
            ),
          ),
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
        final values = controllers
            .map((controller) => double.tryParse(
                  controller.text.trim().replaceAll(',', '.'),
                ))
            .toList();
        if (values.any(
          (value) => value == null || !value.isFinite || value < 0,
        )) {
          throw const FormatException(
            'همه مقادیر باید عدد معتبر و غیرمنفی باشند.',
          );
        }
        await _accounts.saveAccountSettings(
          initialBalance: values[0]!,
          dailyTargetAmount: values[1]!,
          weeklyTargetAmount: values[2]!,
          monthlyTargetAmount: values[3]!,
        );
        await _reload();
      } catch (error) {
        _message('ذخیره ناموفق بود: $error', true);
      }
    }

    for (final controller in controllers) {
      controller.dispose();
    }
  }

  Future<void> _addAsset() async {
    final symbolController = TextEditingController();
    final nameController = TextEditingController();
    var enabled = true;

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('افزودن دارایی'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: symbolController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(labelText: 'نماد دارایی'),
              ),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'نام دارایی'),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('فعال'),
                value: enabled,
                onChanged: (value) {
                  setDialogState(() => enabled = value);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('ثبت'),
            ),
          ],
        ),
      ),
    );

    if (result == true) {
      try {
        await _assetRepo.createAsset(
          Asset(
            assetSymbol: symbolController.text,
            assetName: nameController.text,
            assetEnabled: enabled,
            createdAt: DateTime.now(),
          ),
        );
        await _reload();
      } catch (error) {
        _message('ثبت دارایی ناموفق بود: $error', true);
      }
    }

    symbolController.dispose();
    nameController.dispose();
  }

  Future<void> _deleteAsset(Asset asset) async {
    final assetId = asset.assetId;
    if (assetId == null) return;
    try {
      await _assetRepo.deleteAsset(assetId);
      await _reload();
    } catch (error) {
      _message(error.toString(), true);
    }
  }

  Future<void> _handleAssetAction(String action, Asset asset) async {
    if (action == 'toggle' && asset.assetId != null) {
      try {
        await _assetRepo.setAssetEnabled(
          asset.assetId!,
          !asset.assetEnabled,
        );
        await _reload();
      } catch (error) {
        _message('تغییر وضعیت دارایی ناموفق بود: $error', true);
      }
    } else if (action == 'delete') {
      await _deleteAsset(asset);
    }
  }

  Widget _valueRow(String label, String value) {
    return Card(
      child: ListTile(
        title: Text(label),
        trailing: Text(value),
      ),
    );
  }

  Widget _capitalSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('وضعیت سرمایه', style: Theme.of(context).textTheme.titleLarge),
        _valueRow('سرمایه فعلی', _money(_capital, 'current_balance')),
        _valueRow(
          'سود و زیان تحقق‌یافته',
          _money(_capital, 'realized_pnl'),
        ),
        _valueRow('مجموع معاملات سودده', _money(_capital, 'total_profit')),
        _valueRow('مجموع معاملات ضررده', _money(_capital, 'total_loss')),
        _valueRow(
          'تعداد معاملات بسته‌شده',
          (_capital['closed_trade_count'] ?? 0).toStringAsFixed(0),
        ),
      ],
    );
  }

  Widget _assetsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'دارایی‌ها',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            IconButton(
              onPressed: _addAsset,
              icon: const Icon(Icons.add),
              tooltip: 'افزودن دارایی',
            ),
          ],
        ),
        if (_assets.isEmpty)
          const ListTile(title: Text('دارایی‌ای ثبت نشده است.')),
        ..._assets.map(
          (asset) => Card(
            child: ListTile(
              title: Text(asset.assetSymbol),
              subtitle: Text(asset.assetName),
              leading: Icon(
                asset.assetEnabled
                    ? Icons.check_circle_outline
                    : Icons.pause_circle_outline,
              ),
              trailing: PopupMenuButton<String>(
                onSelected: (action) => _handleAssetAction(action, asset),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'toggle',
                    child: Text(
                      asset.assetEnabled ? 'غیرفعال کردن' : 'فعال کردن',
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('حذف'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('مدیریت حساب')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _reload,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'سرمایه و اهداف',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        onPressed: _editSettings,
                        icon: const Icon(Icons.edit),
                        tooltip: 'ویرایش سرمایه و اهداف',
                      ),
                    ],
                  ),
                  _valueRow(
                    'سرمایه اولیه',
                    _money(_settings, 'initial_balance'),
                  ),
                  _valueRow(
                    'تارگت روزانه',
                    _money(_settings, 'daily_target_amount'),
                  ),
                  _valueRow(
                    'تارگت هفتگی',
                    _money(_settings, 'weekly_target_amount'),
                  ),
                  _valueRow(
                    'تارگت ماهانه',
                    _money(_settings, 'monthly_target_amount'),
                  ),
                  const SizedBox(height: 20),
                  _capitalSection(),
                  const SizedBox(height: 20),
                  _assetsSection(),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addAsset,
        icon: const Icon(Icons.add),
        label: const Text('افزودن دارایی'),
      ),
    );
  }
}
