import 'package:flutter/material.dart';
import '../features/trade_management/models/market_symbol.dart';
import '../features/trade_management/repositories/market_symbols_repository.dart';
import '../features/trade_management/services/lbank_futures_service.dart';

class MarketSymbolAutocomplete extends StatefulWidget {
  const MarketSymbolAutocomplete({
    super.key,
    required this.controller,
    required this.onSelected,
  });

  final TextEditingController controller;
  final ValueChanged<MarketSymbol> onSelected;

  @override
  State<MarketSymbolAutocomplete> createState() => _MarketSymbolAutocompleteState();
}

class _MarketSymbolAutocompleteState extends State<MarketSymbolAutocomplete> {
  final _focusNode = FocusNode();
  final _repository = MarketSymbolsRepository();
  final _lbankService = LBankFuturesService();
  bool _attemptedInitialSync = false;

  @override
  void dispose() {
    _focusNode.dispose();
    _lbankService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawAutocomplete<MarketSymbol>(
    textEditingController: widget.controller,
    focusNode: _focusNode,
    displayStringForOption: (option) => option.symbol,
    optionsBuilder: (value) async {
      final query = value.text.trim();
      if (query.isEmpty) return const <MarketSymbol>[];
      var matches = await _repository.searchSymbols(query);
      // The trade form can open before the first page refresh completes.
      // Populate the persistent catalogue once on a cold cache, then retry the search.
      if (matches.isEmpty && !_attemptedInitialSync) {
        _attemptedInitialSync = true;
        try {
          final snapshot = await _lbankService.fetchAll();
          await _repository.saveSnapshot(snapshot);
          matches = await _repository.searchSymbols(query);
        } catch (_) {
          // Keep the input usable; the page-level refresh will report network errors.
        }
      }
      return matches;
    },
    onSelected: widget.onSelected,
    fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) =>
        TextField(
          controller: controller,
          focusNode: focusNode,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            labelText: 'نماد دارایی',
            helperText: 'نماد فیوچرز LBank را وارد کنید؛ مانند BTCUSDT یا btcusdt',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (_) => onFieldSubmitted(),
        ),
    optionsViewBuilder: (context, onSelected, options) => Align(
      alignment: Alignment.topRight,
      child: Material(
        elevation: 5,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 260, maxWidth: 420),
          child: ListView(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            children: options.map((option) => ListTile(
              dense: true,
              title: Text(option.symbol),
              trailing: Text(option.lastPrice.toString()),
              onTap: () => onSelected(option),
            )).toList(),
          ),
        ),
      ),
    ),
  );
}
