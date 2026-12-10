import 'package:flutter/material.dart';
import '../../../core/decimal_settings_store.dart';

class DecimalSettingsPage extends StatefulWidget {
  const DecimalSettingsPage({super.key});

  @override
  State<DecimalSettingsPage> createState() => _DecimalSettingsPageState();
}

class _DecimalSettingsPageState extends State<DecimalSettingsPage> {
  final _store = DecimalSettingsStore.instance;
  bool _loading = true;

  static const Map<String, Map<String, String>> _groups = {
    'قیمت‌ها': {
      'entry_price': 'قیمت ورود',
      'exit_price': 'قیمت خروج',
      'market_price': 'قیمت بازار',
      'stop_loss': 'حد ضرر',
      'take_profit': 'حد سود',
    },
    'مشخصات معامله': {
      'margin': 'مارجین / سرمایه درگیر',
      'leverage': 'اهرم',
      'volume': 'حجم معامله',
      'fee': 'کارمزد',
      'risk_reward': 'نسبت ریسک به بازده',
    },
    'سود، زیان و بازده': {
      'pnl': 'سود و زیان',
      'roi': 'درصد بازده',
    },
    'سرمایه و تارگت‌ها': {
      'initial_capital': 'سرمایه اولیه',
      'current_capital': 'سرمایه فعلی',
      'daily_target_percent': 'درصد تارگت روزانه',
      'weekly_target_percent': 'درصد تارگت هفتگی',
      'monthly_target_percent': 'درصد تارگت ماهانه',
      'target_amount': 'مبلغ تارگت',
      'target_progress': 'درصد تحقق تارگت',
    },
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await _store.loadPage('__global__');
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _change(String field, int value) async {
    await _store.setDecimals('__global__', field, value);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('تنظیمات نمایش اعداد'),
    ),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'دقت اعشار هر فیلد در تمام صفحات برنامه یکسان است. '
                'برای نمونه، تغییر دقت قیمت ورود در این بخش، نمایش قیمت ورود '
                'را در کارت معامله، جزئیات، داشبورد و سایر بخش‌ها هم‌زمان تغییر می‌دهد.',
              ),
              const SizedBox(height: 12),
              ..._groups.entries.map((group) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          group.key,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      ...group.value.entries.map((field) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          children: [
                            Expanded(child: Text(field.value)),
                            DropdownButton<int>(
                              value: _store.decimals('__global__', field.key),
                              items: List.generate(
                                6,
                                (index) => DropdownMenuItem(
                                  value: index,
                                  child: Text('$index رقم'),
                                ),
                              ),
                              onChanged: (value) {
                                if (value != null) {
                                  _change(field.key, value);
                                }
                              },
                            ),
                          ],
                        ),
                      )),
                    ],
                  ),
                ),
              )),
              const SizedBox(height: 8),
              const Divider(),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('نمایش اعداد با فونت فارسی'),
                subtitle: const Text('تبدیل رقم‌های 0 تا 9 به ۰ تا ۹ در نمایش اعداد'),
                value: _store.persianDigits,
                onChanged: (value) async {
                  await _store.setPersianDigits(value);
                  if (mounted) setState(() {});
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('جداکننده سه‌رقمی اعداد'),
                subtitle: const Text('نمایش جداکننده ویرگول برای گروه‌های سه‌رقمی؛ مانند 1,234,567'),
                value: _store.thousandsSeparator,
                onChanged: (value) async {
                  await _store.setThousandsSeparator(value);
                  if (mounted) setState(() {});
                },
              ),
            ],
          ),
  );
}
