import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../../trade_management/repositories/market_symbols_repository.dart';
import '../../trade_management/services/lbank_futures_service.dart';

enum _CheckState { waiting, running, success, failed, skipped }

class _DiagnosticStep {
  _DiagnosticStep(this.title)
      : state = _CheckState.waiting,
        detail = '';

  final String title;
  _CheckState state;
  String detail;
}

class LBankDiagnosticsPage extends StatefulWidget {
  const LBankDiagnosticsPage({super.key});

  @override
  State<LBankDiagnosticsPage> createState() => _LBankDiagnosticsPageState();
}

class _LBankDiagnosticsPageState extends State<LBankDiagnosticsPage> {
  static const _endpoint = 'https://openapi.lbank.com/api/v3/market/tickers-full';
  final _repository = MarketSymbolsRepository();
  final _lbankService = LBankFuturesService();
  final List<_DiagnosticStep> _steps = [
    _DiagnosticStep('بررسی دسترسی شبکه به سرور LBank'),
    _DiagnosticStep('دریافت فهرست نمادها و قیمت‌ها از API'),
    _DiagnosticStep('بررسی معتبر بودن نمادها و قیمت‌ها'),
    _DiagnosticStep('ذخیره اطلاعات دریافتی در پایگاه داده'),
    _DiagnosticStep('خواندن مجدد اطلاعات از پایگاه داده'),
  ];

  bool _running = false;
  DateTime? _lastRun;
  int? _httpStatus;
  int _receivedCount = 0;
  String _report = 'هنوز آزمایشی اجرا نشده است.';

  Future<void> _runDiagnostics() async {
    if (_running) return;
    setState(() {
      _running = true;
      _lastRun = DateTime.now();
      _httpStatus = null;
      _receivedCount = 0;
      _report = '';
      for (final step in _steps) {
        step.state = _CheckState.waiting;
        step.detail = '';
      }
    });

    List<dynamic> symbols = [];

    Future<void> executeStep(
      int index,
      Future<String> Function() action,
    ) async {
      if (!mounted) return;
      setState(() {
        _steps[index].state = _CheckState.running;
        _steps[index].detail = 'در حال بررسی...';
      });
      try {
        final detail = await action();
        if (!mounted) return;
        setState(() {
          _steps[index].state = _CheckState.success;
          _steps[index].detail = detail;
        });
      } catch (error) {
        if (!mounted) return;
        setState(() {
          _steps[index].state = _CheckState.failed;
          _steps[index].detail = error.toString();
        });
        rethrow;
      }
    }

    try {
      try {
      await executeStep(0, () async {
        // Any HTTP response (including 403/404) proves DNS resolution and TLS
        // connection succeeded; the market endpoint itself is tested next.
        final response = await http
            .get(Uri.parse('https://openapi.lbank.com/'))
            .timeout(const Duration(seconds: 12));
        _httpStatus = response.statusCode;
        return 'اتصال HTTPS برقرار شد. پاسخ سرور: HTTP ${response.statusCode}. '
            'حتی پاسخ 403 یا 404 نیز در این مرحله به معنی برقراری اتصال است.';
      });
    } catch (_) {
      _skipFrom(1, 'به دلیل ناموفق بودن اتصال شبکه، این مرحله اجرا نشد.');
      rethrow;
    }

    try {
      await executeStep(1, () async {
        final result = await _lbankService.fetchAll()
            .timeout(const Duration(seconds: 25));
        symbols = result;
        _receivedCount = result.length;
        return 'پاسخ API دریافت شد؛ ${result.length} نماد برگشت داده شد.';
      });
    } catch (_) {
      _skipFrom(2, 'به دلیل ناموفق بودن دریافت API، این مرحله اجرا نشد.');
      _skipFrom(3, 'به دلیل نبود اطلاعات معتبر، ذخیره‌سازی انجام نشد.');
      _skipFrom(4, 'به دلیل انجام نشدن ذخیره‌سازی، خواندن مجدد ممکن نبود.');
      rethrow;
    }

    try {
      await executeStep(2, () async {
        if (symbols.isEmpty) {
          throw const FormatException('فهرست نمادها خالی است.');
        }
        final first = symbols.first;
        final symbol = first.symbol.toString();
        final price = (first.lastPrice as num).toDouble();
        if (symbol.isEmpty || !symbol.endsWith('USDT') ||
            !price.isFinite || price <= 0) {
          throw FormatException('نماد یا قیمت نامعتبر است: $symbol / $price');
        }
        return 'نمونه معتبر: $symbol با قیمت $price؛ تعداد کل: ${symbols.length}.';
      });
    } catch (_) {
      _skipFrom(3, 'به دلیل نامعتبر بودن داده‌ها، ذخیره‌سازی انجام نشد.');
      _skipFrom(4, 'به دلیل انجام نشدن ذخیره‌سازی، خواندن مجدد ممکن نبود.');
      rethrow;
    }

    try {
      await executeStep(3, () async {
        await _repository.saveSnapshot(
          symbols.cast(),
        );
        return 'ذخیره ${symbols.length} نماد در جدول محلی بازار انجام شد.';
      });
    } catch (_) {
      _skipFrom(4, 'ذخیره‌سازی ناموفق بود؛ خواندن مجدد انجام نشد.');
      rethrow;
    }

    await executeStep(4, () async {
      final first = symbols.first;
      final stored = await _repository.findSymbol(first.symbol.toString());
      if (stored == null) {
        throw StateError('نماد ${first.symbol} پس از ذخیره در پایگاه داده پیدا نشد.');
      }
      if (stored.lastPrice <= 0) {
        throw StateError('قیمت ذخیره‌شده برای ${first.symbol} معتبر نیست.');
      }
      return 'خواندن موفق: ${stored.symbol} = ${stored.lastPrice}.';
    });
      } catch (_) {
        // The failed step already contains the original exception; retain it in the report.
      }

    if (mounted) {
      setState(() {
        _running = false;
        _report = _buildReport();
      });
    }
  }

  void _skipFrom(int start, String reason) {
    if (!mounted) return;
    setState(() {
      for (var i = start; i < _steps.length; i++) {
        if (_steps[i].state == _CheckState.waiting) {
          _steps[i].state = _CheckState.skipped;
          _steps[i].detail = reason;
        }
      }
    });
  }

  String _buildReport() {
    final buffer = StringBuffer()
      ..writeln('گزارش عیب‌یابی LBank')
      ..writeln('زمان: ${_lastRun?.toIso8601String() ?? '-'}')
      ..writeln('نشانی API: $_endpoint')
      ..writeln('تعداد نمادهای دریافت‌شده: $_receivedCount')
      ..writeln('وضعیت HTTP اتصال پایه: ${_httpStatus ?? '-'}')
      ..writeln('');
    for (final step in _steps) {
      buffer.writeln('${step.title}: ${_stateLabel(step.state)}');
      buffer.writeln(step.detail);
      buffer.writeln('');
    }
    return buffer.toString();
  }

  String _stateLabel(_CheckState state) {
    switch (state) {
      case _CheckState.waiting:
        return 'در انتظار';
      case _CheckState.running:
        return 'در حال اجرا';
      case _CheckState.success:
        return 'موفق';
      case _CheckState.failed:
        return 'ناموفق';
      case _CheckState.skipped:
        return 'اجرا نشد';
    }
  }

  Color _stateColor(_CheckState state, ColorScheme colors) {
    switch (state) {
      case _CheckState.success:
        return Colors.green;
      case _CheckState.failed:
        return colors.error;
      case _CheckState.running:
        return colors.primary;
      case _CheckState.skipped:
        return colors.outline;
      case _CheckState.waiting:
        return colors.outline;
    }
  }

  IconData _stateIcon(_CheckState state) {
    switch (state) {
      case _CheckState.success:
        return Icons.check_circle;
      case _CheckState.failed:
        return Icons.error;
      case _CheckState.running:
        return Icons.sync;
      case _CheckState.skipped:
        return Icons.remove_circle_outline;
      case _CheckState.waiting:
        return Icons.radio_button_unchecked;
    }
  }

  @override
  void dispose() {
    _lbankService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('عیب‌یابی اتصال LBank')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'با اجرای این آزمایش، اتصال اینترنت، دسترسی به سرور LBank، '
            'دریافت قیمت‌ها و ذخیره‌سازی محلی بررسی می‌شود. این آزمایش '
            'از همان سرویس دریافت قیمت برنامه استفاده می‌کند.',
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _running ? null : _runDiagnostics,
            icon: _running
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.play_arrow),
            label: Text(_running ? 'آزمایش در حال اجراست...' : 'شروع آزمایش اتصال LBank'),
          ),
          if (_lastRun != null) ...[
            const SizedBox(height: 8),
            Text('زمان شروع: ${_lastRun!.toLocal()}'),
          ],
          const SizedBox(height: 16),
          for (final step in _steps)
            Card(
              child: ListTile(
                leading: Icon(
                  _stateIcon(step.state),
                  color: _stateColor(step.state, colors),
                ),
                title: Text(step.title),
                subtitle: step.detail.isEmpty ? null : Text(step.detail),
                trailing: step.state == _CheckState.running
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : null,
              ),
            ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _lastRun == null
                ? null
                : () {
                    _report = _buildReport();
                    Clipboard.setData(ClipboardData(text: _report));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('گزارش آزمایش کپی شد.')),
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
