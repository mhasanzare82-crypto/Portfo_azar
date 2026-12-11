import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/lbank_ticker.dart';

enum LBankConnectionState { idle, loading, connecting, live, reconnecting, error }

/// Fetches the complete USDT linear-futures ticker list using the same
/// authenticated-timestamp REST request used by signal_trade.
///
/// This intentionally uses one REST request for both symbols and prices.
/// The previous symbols -> batched tickers -> WebSocket pipeline is removed
/// to avoid mixing two different LBank protocols.
class LBankMarketService extends ChangeNotifier {
  LBankMarketService._();
  static final LBankMarketService instance = LBankMarketService._();

  static final Uri _endpoint =
      Uri.https('openapi.lbank.com', '/api/v3/market/tickers-full');

  final Map<String, LBankTicker> _tickers = {};
  List<String> _symbols = [];
  Timer? _refreshTimer;
  bool _disposed = false;
  bool _loading = false;
  String? _lastError;
  LBankConnectionState _state = LBankConnectionState.idle;

  Map<String, LBankTicker> get tickers => Map.unmodifiable(_tickers);
  List<String> get symbols => List.unmodifiable(_symbols);
  bool get isLoading => _loading;
  String? get lastError => _lastError;
  LBankConnectionState get connectionState => _state;

  /// A successful REST refresh means the feed is currently healthy.
  /// Periodic polling keeps prices current without relying on WebSocket.
  bool get isLive => _state == LBankConnectionState.live;

  LBankTicker? tickerFor(String symbol) =>
      _tickers[symbol.trim().toUpperCase()];

  Future<void> initialize({bool forceRefresh = false}) async {
    if (_disposed || _loading) return;
    if (!forceRefresh && _tickers.isNotEmpty) {
      _startRefreshTimer();
      return;
    }

    _loading = true;
    _state = LBankConnectionState.loading;
    _lastError = null;
    notifyListeners();

    try {
      await _fetchAllTickers();
      _lastError = null;
      _state = LBankConnectionState.live;
      _startRefreshTimer();
    } catch (error) {
      _lastError = error.toString();
      _state = LBankConnectionState.error;
    } finally {
      _loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> _fetchAllTickers() async {
    // LBank expects the ex-timestamp header in nanoseconds.
    final timestampNs = DateTime.now().microsecondsSinceEpoch * 1000;
    final response = await http
        .post(
          _endpoint,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'ex-timestamp': '$timestampNs',
          },
          body: jsonEncode({'category': 'linear'}),
        )
        .timeout(const Duration(seconds: 25));

    if (response.statusCode != 200) {
      throw Exception('LBank HTTP ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic> || decoded['code'] != 200) {
      throw const FormatException('پاسخ LBank معتبر نیست.');
    }

    final data = decoded['data'];
    final rows = data is Map<String, dynamic> ? data['list'] : null;
    if (rows is! List) {
      throw const FormatException('فهرست قراردادهای LBank موجود نیست.');
    }

    final receivedAt = DateTime.now();
    final updatedTickers = <String, LBankTicker>{};

    for (final row in rows.whereType<Map<String, dynamic>>()) {
      final rawSymbol = row['s'];
      if (rawSymbol is! String) continue;

      final symbol = rawSymbol.toUpperCase();
      if (!symbol.endsWith('USDT')) continue;

      final price = double.tryParse('${row['c']}');
      if (price == null || !price.isFinite || price <= 0) continue;

      final markPrice = double.tryParse('${row['m']}');
      final timestampMillis = int.tryParse('${row['t']}');

      updatedTickers[symbol] = LBankTicker(
        symbol: symbol,
        lastPrice: price,
        markPrice: markPrice != null && markPrice.isFinite ? markPrice : null,
        updatedAt: timestampMillis == null
            ? receivedAt
            : DateTime.fromMillisecondsSinceEpoch(
                timestampMillis,
                isUtc: true,
              ).toLocal(),
      );
    }

    if (updatedTickers.isEmpty) {
      throw const FormatException(
        'LBank پاسخ داد، اما هیچ قیمت معتبر USDT دریافت نشد.',
      );
    }

    _tickers
      ..clear()
      ..addAll(updatedTickers);
    _symbols = updatedTickers.keys.toList()..sort();
  }

  void _startRefreshTimer() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _refreshSilently(),
    );
  }

  Future<void> _refreshSilently() async {
    if (_disposed || _loading) return;
    _loading = true;
    try {
      await _fetchAllTickers();
      _lastError = null;
      _state = LBankConnectionState.live;
    } catch (error) {
      _lastError = error.toString();
      _state = LBankConnectionState.error;
    } finally {
      _loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> refresh() async {
    await initialize(forceRefresh: true);
  }

  @override
  void dispose() {
    _disposed = true;
    _refreshTimer?.cancel();
    super.dispose();
  }
}
