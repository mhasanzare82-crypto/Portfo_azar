import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

enum _CheckState { waiting, running, success, failed }

class _DiagnosticStep {
  _DiagnosticStep(this.title, this.endpoint)
      : state = _CheckState.waiting,
        detail = '';

  final String title;
  final String endpoint;
  _CheckState state;
  String detail;
}

class LBankDiagnosticsPage extends StatefulWidget {
  const LBankDiagnosticsPage({super.key});

  @override
  State<LBankDiagnosticsPage> createState() => _LBankDiagnosticsPageState();
}

class _LBankDiagnosticsPageState extends State<LBankDiagnosticsPage> {
  static const _legacyGetEndpoint =
      'https://lbkperp.lbank.com/cfd/openApi/v1/pub/marketData';
  static const _v3TickerEndpoint =
      'https://openapi.lbank.com/api/v3/market/tickers';
  static const _fullTickerEndpoint =
      'https://openapi.lbank.com/api/v3/market/tickers-full';
  static const _testSymbols = <String>['BTCUSDT', 'ETHUSDT'];

  final List<_DiagnosticStep> _steps = [
    _DiagnosticStep('روش اول: GET قدیمی (SwapU)', _legacyGetEndpoint),
    _DiagnosticStep('روش دوم: POST نسخه ۳ با فهرست نمادها', _v3TickerEndpoint),
    _DiagnosticStep('روش سوم: POST نسخه ۳ با دریافت همه قراردادها', _fullTickerEndpoint),
  ];

  bool _running = false;
  DateTime? _lastRun;
  String _report = 'هنوز آزمایشی اجرا نشده است.';

  String _normalize(String value) {
    var symbol = value.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    if (symbol.endsWith('SWAP')) symbol = symbol.substring(0, symbol.length - 4);
    return symbol;
  }

  double? _readPrice(dynamic value) {
    final number = value is num
        ? value.toDouble()
        : double.tryParse(value?.toString().replaceAll(',', '').trim() ?? '');
    return number != null && number.isFinite && number > 0 ? number : null;
  }

  void _collectRows(dynamic node, Map<String, double> output, Set<String> wanted) {
    if (node is List) {
      for (final item in node) {
        _collectRows(item, output, wanted);
      }
      return;
    }
    if (node is! Map) return;
    final map = Map<String, dynamic>.from(node);
    final rawSymbol = map['symbol'] ?? map['s'] ?? map['instrument'] ??
        map['contract'] ?? map['contractCode'] ?? map['instrumentId'];
    if (rawSymbol != null) {
      final symbol = _normalize(rawSymbol.toString());
      if (wanted.contains(symbol)) {
        final price = _readPrice(map['lastPrice'] ?? map['c'] ?? map['last'] ??
            map['price'] ?? map['close']);
        if (price != null) output[symbol] = price;
      }
    }
    for (final value in map.values) {
      if (value is Map || value is List) _collectRows(value, output, wanted);
    }
  }

  Future<http.Response> _get(Uri uri) => http
      .get(uri, headers: const {'Accept': 'application/json'})
      .timeout(const Duration(seconds: 20));

  Future<http.Response> _post(String endpoint, Map<String, dynamic> body) {
    final timestamp = DateTime.now().microsecondsSinceEpoch * 1000;
    return http.post(
      Uri.parse(endpoint),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'ex-timestamp': timestamp.toString(),
      },
      body: jsonEncode(body),
    ).timeout(const Duration(seconds: 25));
  }

  void _validateHttp(http.Response response, String method) {
    if (response.statusCode != 200) {
      final excerpt = response.body.substring(
        0, response.body.length > 300 ? 300 : response.body.length);
      throw Exception(method + ': HTTP ' + response.statusCode.toString() +
          '; پاسخ: ' + excerpt);
    }
  }

  dynamic _decode(http.Response response) {
    final dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const FormatException('پاسخ سرور JSON معتبر نیست.');
    }
    if (decoded is! Map) throw const FormatException('ساختار پاسخ سرور معتبر نیست.');
    final code = int.tryParse(decoded['code']?.toString() ?? '');
    if (code != null && code != 200) {
      throw Exception('کد خطای LBank: ' + decoded['code'].toString() +
          '؛ ' + (decoded['message'] ?? decoded['msg'] ?? 'بدون توضیح').toString());
    }
    return decoded;
  }

  String _formatResult(http.Response response, Map<String, double> prices, String note) {
    final priceText = prices.isEmpty
        ? 'برای نمادهای آزمایشی قیمت قابل‌استفاده پیدا نشد.'
        : prices.entries.map((e) => e.key + '=' + e.value.toString()).join('، ');
    return 'HTTP ' + response.statusCode.toString() + '. ' + note +
        ' تعداد قیمت معتبر: ' + prices.length.toString() + '/' +
        _testSymbols.length.toString() + '. ' + priceText;
  }

  Future<String> _testLegacyGet() async {
    final uri = Uri.parse(_legacyGetEndpoint)
        .replace(queryParameters: const {'productGroup': 'SwapU'});
    final response = await _get(uri);
    _validateHttp(response, 'GET قدیمی');
    final decoded = _decode(response);
    final prices = <String, double>{};
    _collectRows(decoded, prices, _testSymbols.toSet());
    return _formatResult(response, prices,
        'GET با productGroup=SwapU؛ بررسی ساختار تو در توی پاسخ.');
  }

  Future<String> _testV3SelectedSymbols() async {
    final response = await _post(_v3TickerEndpoint, {
      'category': 'linear',
      'symbols': _testSymbols,
    });
    _validateHttp(response, 'POST تیکر نمادهای انتخابی');
    final decoded = _decode(response);
    final prices = <String, double>{};
    _collectRows(decoded, prices, _testSymbols.toSet());
    return _formatResult(response, prices,
        'POST با category=linear و نمادهای ' + _testSymbols.join(', ') + '.');
  }

  Future<String> _testV3FullTickers() async {
    final response = await _post(_fullTickerEndpoint, const {'category': 'linear'});
    _validateHttp(response, 'POST تیکر کامل');
    final decoded = _decode(response);
    final prices = <String, double>{};
    _collectRows(decoded, prices, _testSymbols.toSet());
    final data = decoded['data'];
    final rows = data is Map ? data['list'] : data;
    final count = rows is List ? rows.length : 0;
    return _formatResult(response, prices,
        'POST همه قراردادهای linear؛ تعداد ردیف‌های پاسخ: ' + count.toString() + '.');
  }

  Future<void> _runDiagnostics() async {
    if (_running) return;
    setState(() {
      _running = true;
      _lastRun = DateTime.now();
      _report = '';
      for (final step in _steps) {
        step..state = _CheckState.waiting..detail = '';
      }
    });

    final tests = <Future<String> Function()>[
      _testLegacyGet,
      _testV3SelectedSymbols,
      _testV3FullTickers,
    ];

    for (var i = 0; i < _steps.length; i++) {
      if (!mounted) return;
      setState(() {
        _steps[i]..state = _CheckState.running..detail = 'در حال ارسال درخواست مستقل...';
      });
      try {
        final detail = await tests[i]();
        if (!mounted) return;
        setState(() {
          _steps[i]..state = _CheckState.success..detail = detail;
        });
      } catch (error) {
        if (!mounted) return;
        setState(() {
          _steps[i]..state = _CheckState.failed..detail = error.toString();
        });
      }
    }

    if (!mounted) return;
    setState(() {
      _running = false;
      _report = _buildReport();
    });
  }

  String _stateLabel(_CheckState state) {
    switch (state) {
      case _CheckState.waiting: return 'در انتظار';
      case _CheckState.running: return 'در حال اجرا';
      case _CheckState.success: return 'پاسخ HTTP دریافت شد';
      case _CheckState.failed: return 'ناموفق';
    }
  }

  Color _stateColor(_CheckState state, ColorScheme colors) {
    switch (state) {
      case _CheckState.success: return Colors.green;
      case _CheckState.failed: return colors.error;
      case _CheckState.running: return colors.primary;
      case _CheckState.waiting: return colors.outline;
    }
  }

  IconData _stateIcon(_CheckState state) {
    switch (state) {
      case _CheckState.success: return Icons.check_circle;
      case _CheckState.failed: return Icons.error;
      case _CheckState.running: return Icons.sync;
      case _CheckState.waiting: return Icons.radio_button_unchecked;
    }
  }

  String _buildReport() {
    final buffer = StringBuffer()
      ..writeln('گزارش مقایسه سه روش دریافت قیمت LBank')
      ..writeln('زمان: ' + (_lastRun?.toIso8601String() ?? '-'))
      ..writeln('نمادهای آزمایشی: ' + _testSymbols.join(', '))
      ..writeln('توجه: هر سه درخواست مستقل اجرا شده‌اند.')
      ..writeln('');
    for (final step in _steps) {
      buffer
        ..writeln(step.title)
        ..writeln('نشانی: ' + step.endpoint)
        ..writeln('وضعیت: ' + _stateLabel(step.state))
        ..writeln(step.detail)
        ..writeln('');
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('آزمایش مقایسه‌ای LBank')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'سه روش دریافت قیمت نسخه‌های قبلی و فعلی جداگانه با دو نماد BTCUSDT '
            'و ETHUSDT آزمایش می‌شوند. شکست یک روش مانع اجرای دو روش دیگر نیست. '
            'این آزمایش تنظیمات و داده‌های معاملاتی را تغییر نمی‌دهد.',
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _running ? null : _runDiagnostics,
            icon: _running
                ? const SizedBox(width: 18, height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.play_arrow),
            label: Text(_running ? 'آزمایش در حال اجراست...' : 'اجرای هر سه آزمایش'),
          ),
          if (_lastRun != null) ...[
            const SizedBox(height: 8),
            Text('زمان شروع: ' + _lastRun!.toLocal().toString()),
          ],
          const SizedBox(height: 12),
          for (final step in _steps)
            Card(
              child: ListTile(
                isThreeLine: true,
                leading: Icon(_stateIcon(step.state),
                    color: _stateColor(step.state, colors)),
                title: Text(step.title),
                subtitle: Text(step.endpoint + '\n' + _stateLabel(step.state) +
                    '\n' + step.detail),
                trailing: step.state == _CheckState.running
                    ? const SizedBox(width: 18, height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : null,
              ),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _lastRun == null ? null : () async {
              _report = _buildReport();
              await Clipboard.setData(ClipboardData(text: _report));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('گزارش سه آزمایش کپی شد.')),
              );
            },
            icon: const Icon(Icons.copy),
            label: const Text('کپی گزارش کامل برای ارسال'),
          ),
        ],
      ),
    );
  }
}
