import 'package:flutter/material.dart';
import '../core/decimal_settings_store.dart';

class DecimalSettingsButton extends StatelessWidget {
  final String pageKey;
  final Map<String, String> fields;
  final VoidCallback? onChanged;

  const DecimalSettingsButton({
    super.key,
    required this.pageKey,
    required this.fields,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'تنظیمات',
    icon: const Icon(Icons.settings_outlined),
    onPressed: () async {
      final store = DecimalSettingsStore.instance;
      await store.loadPage(pageKey);
      if (!context.mounted) return;
      final values = <String, int>{
        for (final key in fields.keys) key: store.decimals(pageKey, key),
      };
      final saved = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (dialogContext, setDialogState) => AlertDialog(
            title: const Text('تنظیمات صفحه'),
            content: SizedBox(
              width: 420,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: Text('تنظیم رقم اعشار'),
                      ),
                    ),
                    ...fields.entries.map((entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Expanded(child: Text(entry.value)),
                          const SizedBox(width: 12),
                          DropdownButton<int>(
                            value: values[entry.key],
                            items: List.generate(6, (i) => DropdownMenuItem(
                              value: i,
                              child: Text('$i رقم'),
                            )),
                            onChanged: (value) {
                              if (value != null) {
                                setDialogState(() => values[entry.key] = value);
                              }
                            },
                          ),
                        ],
                      ),
                    )),
                  ],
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
        ),
      );
      if (saved == true) {
        for (final entry in values.entries) {
          await store.setDecimals(pageKey, entry.key, entry.value);
        }
        onChanged?.call();
      }
    },
  );
}
